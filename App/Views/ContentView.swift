import ScheduledTextsCore
import SwiftUI
import UIKit

/// The main screen: texts waiting to be sent, then texts scheduled for later.
struct ContentView: View {
    @EnvironmentObject private var store: MessageStore
    @EnvironmentObject private var router: Router
    @Environment(\.scenePhase) private var scenePhase

    @State private var notificationsAllowed = true
    @State private var unsendable: ScheduledMessage?
    /// The repeating text being asked about by Don't Send.
    @State private var askingDontSend: ScheduledMessage?
    /// What's typed in the search field, like Notes.
    @State private var searchText = ""
    @ObservedObject private var birthdays = BirthdayStore.shared

    @Environment(\.horizontalSizeClass) private var sizeClass
    /// Wider than tall. With a regular width, that's an iPhone Duo unfolded
    /// and held in landscape.
    @State private var isLandscape = false
    /// The strip on the right edge where iOS puts the clock on the iPhone
    /// Duo's inner screen.
    @State private var railWidth: CGFloat = 0

    /// The list with the open text beside it, like Mail on an iPad. Only on
    /// a wide screen held sideways: unfolded portrait keeps the phone layout,
    /// just wider (Mike, 2026-11-29).
    private var besideList: Bool { sizeClass == .regular && isLandscape }

    var body: some View {
        HStack(spacing: 0) {
            listColumn
                // The Birthdays page pushed here opens its texts beside it.
                .environment(\.opensBesideList, besideList)
                .frame(maxWidth: besideList ? 360 : .infinity)
            if besideList {
                // One hairline between the columns, like Mail.
                Divider()
                    .ignoresSafeArea()
                detailPane
            }
        }
        // Beside the list, both columns fade softly under their titles
        // instead of the list growing a hard frosted band with an edge line
        // that the panel doesn't have.
        .modifier(SoftScrollEdges(enabled: besideList))
        // Under the keyboard's area too, so a moment of keyboard inset
        // never shows a white strip below the side panel.
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        // A field in a screen that's gone (Discard, another text picked)
        // can keep the keyboard's bar up; let it go.
        .onChange(of: router.sheet?.id) {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
        // Any size change (rotation, fold, the keyboard) re-checks the
        // window's shape. The window, not this view: with the keyboard up,
        // unfolded portrait leaves a space wider than it is tall.
        .onGeometryChange(for: CGSize.self) { proxy in
            proxy.size
        } action: { size in
            isLandscape = Self.windowIsLandscape(fallback: size)
        }
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.safeAreaInsets.trailing
        } action: { inset in
            railWidth = inset
        }
        .overlay(alignment: .topTrailing) {
            if besideList {
                VStack(spacing: 12) {
                    RailSettingsButton(selected: router.sheet == .settings) {
                        if router.sheet == .settings {
                            // Already open: back to its first page, or closed
                            // from there.
                            router.settingsToRoot += 1
                        } else {
                            router.openAsking(.settings, besideList: true)
                        }
                    }
                    // Settings' Back lives on the rail too, under the gear,
                    // instead of in the panel's top corner (Mike, 2026-11-29).
                    if router.sheet == .settings && router.settingsCanGoBack {
                        RailButton(systemImage: "chevron.backward", label: "Back") {
                            router.settingsBack += 1
                        }
                        .transition(.opacity)
                    }
                }
                .animation(.snappy, value: router.settingsCanGoBack)
                // Centered in the rail iOS keeps on the right edge, under
                // the clock, where the toolbar buttons sat before the split.
                .frame(width: max(railWidth, 56))
                .padding(.top, 120)
                // The clock column sits a little left of the inset's middle
                // (measured on the Duo simulator).
                .offset(x: -6)
                .ignoresSafeArea(edges: .trailing)
            }
        }
        // An alert, not a confirmation dialog: on the wide screen a dialog
        // turns into a popover pointing at nothing, with no Keep Editing.
        .alert(
            router.unsavedEditIsNewText ? "Discard this text?" : "Discard your changes?",
            isPresented: Binding(get: { router.confirmingDiscard != nil }, set: { if !$0 { router.confirmingDiscard = nil } }),
            presenting: router.confirmingDiscard
        ) { route in
            Button("Discard", role: .destructive) { router.open(route) }
            Button("Keep Editing", role: .cancel) {}
        }
        .dontSendDialog(asking: $askingDontSend, store: store, onDone: { closeIfOpen($0) }, wide: besideList)
        .sheet(item: sheetBinding) { route in
            sheet(for: route)
        }
        .onOpenURL { url in
            // Taps on the widgets.
            switch DeepLink(url: url) {
            case .list: router.close()
            case .new: router.open(.new)
            case .text(let id):
                guard let message = store.message(id: id) else { router.close(); return }
                router.open(message.isDue(at: Date()) ? .review(id) : .edit(id))
            case nil: break
            }
        }
        .onReceive(router.$pendingSend.compactMap { $0 }) { id in
            router.pendingSend = nil
            send(id)
        }
        .task {
            await NotificationScheduler.requestAuthorization()
            notificationsAllowed = await NotificationScheduler.isAuthorized()
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            Task { notificationsAllowed = await NotificationScheduler.isAuthorized() }
        }
        .alert(
            "This iPhone can't send texts",
            isPresented: Binding(get: { unsendable != nil }, set: { if !$0 { unsendable = nil } }),
            presenting: unsendable
        ) { message in
            Button("Copy Message") { UIPasteboard.general.string = message.body }
            Button("OK", role: .cancel) {}
        } message: { message in
            Text("Messages isn't available here. You can copy the text and send it to \(message.displayRecipient) yourself.")
        }
    }

    /// Texts that show beside the list aren't also shown as a sheet.
    private var sheetBinding: Binding<Route?> {
        Binding(
            get: {
                guard let route = router.sheet else { return nil }
                return besideList && route.showsBesideList ? nil : route
            },
            set: { route in
                // Unfolding takes the sheet away to show its text beside the
                // list; that isn't the person closing it.
                if route == nil, besideList, router.sheet?.showsBesideList == true { return }
                // Unfolding takes the sheet down before this view knows the
                // screen is wide, but the window already does. That's the
                // phone unfolding, not the person closing Settings.
                if route == nil, router.sheet?.showsBesideList == true, Self.windowIsWide() { return }
                // Unfolding can tear the sheet down before the layout knows
                // it's wide. Swiping an editor with changes away is turned
                // off, so a nil here with unsaved edits is that, not the
                // person: keep the editor so it reappears beside the list.
                if route == nil, router.unsavedEdit != nil, router.sheet?.showsBesideList == true { return }
                router.sheet = route
            }
        )
    }

    /// The text picked in the list, shown beside it.
    @ViewBuilder
    private var detailPane: some View {
        Group {
            if let route = router.sheet, route.showsBesideList {
                sheet(for: route)
            } else {
                ContentUnavailableView {
                    Label("No Text Selected", systemImage: "text.bubble")
                } description: {
                    if !store.queue.isEmpty {
                        Text("Pick a text to send or change it.")
                    }
                }
                // Centered in the panel, not across the clock column the
                // panel now reaches under.
                .padding(.trailing, railWidth)
                // Gray like every other screen in the panel.
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(.systemGroupedBackground))
            }
        }
        .id(router.sheet.flatMap { $0.showsBesideList ? $0.id : nil } ?? "none")
        .environment(\.besideList, true)
        // The whole column, top to bottom, with no card around it (Mike,
        // 2026-11-29: "just make this whole section the other column").
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        // Out to the screen edge, under the clock column, like an iPad app
        // under its status bar: the panel's title bar runs the full width
        // instead of stopping halfway across the Wi-Fi icon. Its buttons
        // and content still keep clear of the column.
        .ignoresSafeArea(.container, edges: .trailing)
    }

    /// The window is an unfolded iPhone Duo held in landscape: regular
    /// width and wider than tall. Read from UIKit, which knows about a fold
    /// before SwiftUI's environment does.
    private static func windowIsWide() -> Bool {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        guard let window = scenes.first?.keyWindow ?? scenes.first?.windows.first else { return false }
        return window.traitCollection.horizontalSizeClass == .regular
            && window.bounds.width > window.bounds.height
    }

    /// Whether the app's window is wider than tall, keyboard or not.
    private static func windowIsLandscape(fallback size: CGSize) -> Bool {
        let scene = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive } ?? UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        guard let bounds = (scene?.keyWindow ?? scene?.windows.first)?.bounds else {
            return size.width > size.height
        }
        return bounds.width > bounds.height
    }

    /// A text taken off the list (Don't Send) leaves the side panel too,
    /// instead of turning into "Already Handled" there.
    private func closeIfOpen(_ id: UUID) {
        if selectedID == id { router.close() }
    }

    /// The text open beside the list, if any.
    private var selectedID: UUID? {
        guard besideList, let route = router.sheet, route.showsBesideList else { return nil }
        return route.messageID
    }

    private var listColumn: some View {
        NavigationStack {
            // Re-render every 15 seconds so texts move from Scheduled to
            // Ready to Send when their time comes.
            TimelineView(.periodic(from: .now, by: 15)) { context in
                list(now: context.date)
            }
            .navigationTitle("Scheduled Texts")
            .toolbar {
                // In the wide layout Settings sits on the right rail instead,
                // next to the side panel it opens in.
                if !besideList {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            router.open(.settings)
                        } label: {
                            Label("Settings", systemImage: "gearshape")
                        }
                    }
                }
            }
            // Search and compose share the bottom bar, like Notes. Nothing
            // to search in an empty list, so no search field there.
            .modifier(BottomBar(
                searchText: $searchText,
                searchable: !store.queue.isEmpty,
                compose: { router.openAsking(.new, besideList: besideList) }
            ))
            // Pinned to the screen, outside the scrolling list, so it shows
            // however long the list is or wherever it's scrolled. Inside the
            // navigation stack so it sits above the bottom toolbar.
            .overlay(alignment: .bottom) {
                if let change = store.lastChange {
                    UndoToast(summary: change.summary) {
                        withAnimation { store.undo() }
                    }
                    .id(change.id)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .task(id: change.id) {
                        // A cancelled task means the toast was rebuilt (the
                        // bottom bar changes when the list empties), not that
                        // its time ran out; the new one starts its own wait.
                        guard (try? await Task.sleep(for: .seconds(8))) != nil else { return }
                        if store.lastChange?.id == change.id {
                            withAnimation { store.dismissUndo() }
                        }
                    }
                }
            }
        }
        .animation(.snappy, value: store.lastChange)
    }

    @ViewBuilder
    private func list(now: Date) -> some View {
        let searching = !searchText.trimmingCharacters(in: .whitespaces).isEmpty
        let due = store.queue.due(at: now).filter { $0.matches(search: searchText) }
        let allUpcoming = store.queue.upcoming(at: now).filter { $0.matches(search: searchText) }
        // Birthday texts fold into one Birthdays row until they're ready,
        // so a year of birthdays doesn't fill the list. Search still finds them.
        let upcoming = searching ? allUpcoming : allUpcoming.filter { $0.birthdayContactID == nil }
        let birthdayTexts = searching ? [] : allUpcoming.filter { $0.birthdayContactID != nil }
        let prompt = searching ? nil : birthdays.prompt(queue: store.queue, now: now)

        List {
            if !notificationsAllowed {
                Section {
                    NotificationsOffNotice()
                }
            }

            if let prompt {
                Section {
                    BirthdayPromptCard(
                        contact: prompt.contact,
                        day: prompt.day,
                        schedule: {
                            if let text = BirthdayPlanner.handmadeText(for: prompt.contact, settings: birthdays.settings, now: Date()) {
                                router.openAsking(.draft(text), besideList: besideList)
                            }
                        },
                        turnOnForEveryone: {
                            router.turnOnBirthdaysWhenShown = true
                            router.openAsking(.settings, besideList: besideList)
                        },
                        dismiss: {
                            withAnimation { birthdays.dismissPrompt(prompt.contact, day: prompt.day) }
                        }
                    )
                }
            }

            if !due.isEmpty {
                Section("Ready to Send") {
                    ForEach(due) { message in
                        row(message, now: now, route: .review(message.id))
                    }
                }
            }

            if !upcoming.isEmpty || !birthdayTexts.isEmpty {
                Section("Scheduled") {
                    ForEach(upcoming) { message in
                        row(message, now: now, route: .edit(message.id))
                    }
                    if let next = birthdayTexts.first {
                        if besideList {
                            // Wide layout: Birthdays opens beside the list,
                            // as its own page like a text, so the same page
                            // never shows in both columns.
                            // Also while a person's text from there is open.
                            let selected = router.sheet == .birthdays
                                || (router.returnToBirthdays && router.birthdaysOnItsOwn)
                            Button {
                                router.openAsking(.birthdays, besideList: true)
                            } label: {
                                BirthdaysRow(count: birthdayTexts.count, next: next, now: now, selected: selected)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .listRowBackground(selected ? Color.accentColor : Color(.secondarySystemGroupedBackground))
                        } else {
                            NavigationLink {
                                BirthdaysView()
                            } label: {
                                BirthdaysRow(count: birthdayTexts.count, next: next, now: now)
                            }
                        }
                    }
                }
            }
        }
        // An empty list would otherwise drop to a plain white background.
        .scrollContentBackground(.hidden)
        .background(Color(.systemGroupedBackground))
        .overlay {
            if !store.queue.isEmpty && due.isEmpty && upcoming.isEmpty && birthdayTexts.isEmpty && prompt == nil {
                ContentUnavailableView.search(text: searchText)
            } else if store.queue.isEmpty && notificationsAllowed && prompt == nil {
                ContentUnavailableView {
                    Label("No Scheduled Texts", systemImage: "clock")
                } description: {
                    // The compose button in the corner is the one way in,
                    // like Notes and Mail.
                    Text("Tap \(Image(systemName: "square.and.pencil")) to write a text now and get a reminder to send it later.")
                }
            }
        }
    }

    private func row(_ message: ScheduledMessage, now: Date, route: Route) -> some View {
        let selected = selectedID == message.id
        return Button {
            router.openAsking(route, besideList: besideList)
        } label: {
            MessageRow(message: message, now: now, selected: selected)
        }
        .buttonStyle(.plain)
        .listRowBackground(selected ? Color.accentColor : Color(.secondarySystemGroupedBackground))
        .swipeActions(edge: .trailing) {
            // Not role: .destructive. A destructive swipe button makes the
            // list drop the row right away, before "This text repeats" is
            // answered, and deleting it again afterwards crashed the list.
            Button {
                if store.dontSendIfOneOff(message) {
                    closeIfOpen(message.id)
                } else {
                    askingDontSend = message
                }
            } label: {
                Label("Don't Send", systemImage: "xmark")
            }
            .tint(.red)
        }
        .swipeActions(edge: .leading) {
            Button {
                send(message.id)
            } label: {
                Label(message.isDue(at: now) ? "Send" : "Send Now", systemImage: "paperplane")
            }
            .tint(.blue)
        }
    }

    @ViewBuilder
    private func sheet(for route: Route) -> some View {
        switch route {
        case .new:
            MessageEditorView(existing: nil)
        case .draft(let template):
            MessageEditorView(existing: nil, template: template)
        case .settings:
            SettingsView()
        case .birthdays:
            BirthdaysPage()
        case .edit(let id):
            if let message = store.message(id: id) {
                MessageEditorView(existing: message)
            } else {
                MissingMessageView()
            }
        case .review(let id):
            if let message = store.message(id: id) {
                ReviewView(message: message)
            } else {
                MissingMessageView()
            }
        case .send:
            // Never shown as a sheet; see Router.open.
            EmptyView()
        }
    }

    /// Opens the compose sheet and removes the text once it's sent. If the
    /// person backs out, the text stays in the list.
    private func send(_ id: UUID) {
        guard let message = store.message(id: id) else { return }
        guard MessageSender.canSendText else {
            unsendable = message
            return
        }
        Task {
            if await MessageSender.shared.compose(message) == .sent {
                store.markSent(id: id)
            }
        }
    }
}

/// The list's search field, like Notes. Left off when there's nothing to search.
/// The bottom of the list: a search field with the compose button to its
/// right, like Notes on iOS 26. Older iOS puts search under the title and
/// compose alone in the bottom bar.
private struct BottomBar: ViewModifier {
    @Binding var searchText: String
    let searchable: Bool
    let compose: () -> Void

    func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            if searchable {
                content
                    .searchable(text: $searchText, prompt: "Search")
                    .toolbar {
                        DefaultToolbarItem(kind: .search, placement: .bottomBar)
                        ToolbarSpacer(.fixed, placement: .bottomBar)
                        ToolbarItem(placement: .bottomBar) { composeButton }
                    }
            } else {
                content.toolbar {
                    ToolbarSpacer(.flexible, placement: .bottomBar)
                    ToolbarItem(placement: .bottomBar) { composeButton }
                }
            }
        } else {
            let base = content.toolbar {
                ToolbarItemGroup(placement: .bottomBar) {
                    Spacer()
                    composeButton
                }
            }
            if searchable {
                base.searchable(text: $searchText, prompt: "Search texts and names")
            } else {
                base
            }
        }
    }

    private var composeButton: some View {
        Button(action: compose) {
            Label("New Text", systemImage: "square.and.pencil")
        }
    }
}

struct MessageRow: View {
    let message: ScheduledMessage
    let now: Date
    /// Open beside the list: white on the accent color.
    var selected = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            // Name and time on one line when they fit; at large text sizes
            // the time gets its own line instead of wrapping mid-phrase.
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) {
                    name
                    Spacer()
                    time.fixedSize()
                }
                VStack(alignment: .leading, spacing: 2) {
                    name
                    time
                }
            }
            Text(message.body)
                .font(.subheadline)
                .foregroundStyle(selected ? AnyShapeStyle(.white.opacity(0.85)) : AnyShapeStyle(.secondary))
                .lineLimit(2)
        }
        .padding(.vertical, 2)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    private var name: some View {
        Text(message.displayRecipient)
            .font(.headline)
            .foregroundStyle(selected ? Color.white : Color.primary)
            .lineLimit(1)
    }

    private var time: some View {
        HStack(spacing: 4) {
            if let summary = message.repeatSummary() {
                Image(systemName: "repeat")
                    .imageScale(.small)
                    .accessibilityLabel(summary)
            }
            Text(SendTimeFormat.string(for: message.sendAt, now: now))
        }
        .font(.subheadline)
        .foregroundStyle(selected ? Color.white : message.isDue(at: now) ? Color.orange : Color.secondary)
    }
}

/// A plain round button on the right rail, like the system's toolbar
/// buttons.
private struct RailButton: View {
    let systemImage: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(Color.primary)
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                .frame(width: 48, height: 48)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .modifier(RoundGlass())
        .accessibilityLabel(label)
    }
}

/// Settings on the right rail of the wide layout, a round button like the
/// system's own toolbar buttons.
private struct RailSettingsButton: View {
    /// Settings is open beside the list: filled, on the accent color.
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: selected ? "gearshape.fill" : "gearshape")
                .font(.title3)
                // The circle is a fixed size, so the icon stops growing
                // before it would spill out at the largest text sizes.
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                .foregroundStyle(selected ? Color.white : Color.primary)
                .frame(width: 48, height: 48)
                .background(selected ? Color.accentColor : Color.clear, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .modifier(RoundGlass())
        .accessibilityLabel("Settings")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

private struct SoftScrollEdges: ViewModifier {
    let enabled: Bool

    func body(content: Content) -> some View {
        if #available(iOS 26, *), enabled {
            content.scrollEdgeEffectStyle(.soft, for: .all)
        } else {
            content
        }
    }
}

private struct RoundGlass: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            content.glassEffect(.regular.interactive(), in: .circle)
        } else {
            content.background(.regularMaterial, in: Circle())
        }
    }
}

/// "Won't send to Kate Bell · Undo", for a few seconds after a change.
private struct UndoToast: View {
    let summary: String
    let undo: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text(summary)
                .font(.subheadline)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button("Undo", action: undo)
                .font(.subheadline.weight(.semibold))
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background(.regularMaterial, in: Capsule())
        .shadow(color: .black.opacity(0.15), radius: 12, y: 4)
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }
}

private struct NotificationsOffNotice: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Notifications are off", systemImage: "bell.slash")
                .font(.headline)
            Text("You won't be reminded when it's time to send. Texts still show up here.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Button("Turn On in Settings") {
                if let url = URL(string: UIApplication.openNotificationSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct MissingMessageView: View {
    @EnvironmentObject private var router: Router

    var body: some View {
        NavigationStack {
            ContentUnavailableView(
                "Already Handled",
                systemImage: "checkmark.circle",
                description: Text("This text was already sent or deleted.")
            )
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { router.close() }
                }
            }
        }
    }
}

/// The Birthdays row at the end of Scheduled: every birthday text in one.
private struct BirthdaysRow: View {
    let count: Int
    let next: ScheduledMessage
    let now: Date
    /// Open beside the list: white on the accent color, like a text's row.
    var selected = false

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "birthday.cake")
                .font(.title3)
                .foregroundStyle(selected ? Color.white : Color.pink)
            VStack(alignment: .leading, spacing: 2) {
                Text("Birthdays").font(.headline)
                    .foregroundStyle(selected ? Color.white : Color.primary)
                // First name only, so the date still fits beside a long name.
                Text("\(count) \(count == 1 ? "person" : "people") · \(nextFirstName) next, \(next.sendAt.formatted(.dateTime.month(.abbreviated).day()))")
                    .font(.subheadline)
                    .foregroundStyle(selected ? AnyShapeStyle(.white.opacity(0.85)) : AnyShapeStyle(.secondary))
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 2)
    }

    private var nextFirstName: String {
        let name = next.displayRecipient
        return name.split(separator: " ").first.map(String.init) ?? name
    }
}

/// Shown on the list while Birthday Texts is off, for the soonest birthday
/// in the next week that has no text. Never a notification.
private struct BirthdayPromptCard: View {
    let contact: BirthdayContact
    let day: Date
    let schedule: () -> Void
    let turnOnForEveryone: () -> Void
    let dismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "birthday.cake").foregroundStyle(.pink)
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(contact.name)'s birthday is \(dayText)")
                        .font(.subheadline.weight(.semibold))
                    Text("Want a reminder to send a text?")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                Button(action: dismiss) {
                    Image(systemName: "xmark")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.tertiary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Not Now")
            }
            // Side by side when both fit at full size, otherwise stacked, so
            // the two never end up in different text sizes.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) { buttons }
                VStack(spacing: 8) { buttons }
            }
            .font(.subheadline.weight(.semibold))
            .lineLimit(1)
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var buttons: some View {
        Button(action: schedule) {
            Text("Schedule for \(firstName)").fixedSize().frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        Button(action: turnOnForEveryone) {
            Text("Turn On for Everyone").fixedSize().frame(maxWidth: .infinity)
        }
        .buttonStyle(.bordered)
    }

    private var firstName: String {
        contact.name.split(separator: " ").first.map(String.init) ?? contact.name
    }

    /// "today", "tomorrow", or "Thu, Dec 3".
    private var dayText: String {
        let calendar = Calendar.current
        if calendar.isDateInToday(day) { return "today" }
        if calendar.isDateInTomorrow(day) { return "tomorrow" }
        return day.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
    }
}

/// The Birthdays page on its own, from the Birthdays row beside the list.
/// Turned into a sheet (rotated to portrait), it gets a Done button.
private struct BirthdaysPage: View {
    @EnvironmentObject private var router: Router
    @Environment(\.besideList) private var besideList

    var body: some View {
        NavigationStack {
            BirthdaysView()
                .toolbar {
                    if !besideList {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Done") { router.close() }
                        }
                    }
                }
        }
    }
}
