import ScheduledTextsCore
import SwiftUI

/// Don't Send, everywhere it appears. A one-off text is deleted right away.
/// A repeating text asks first whether to skip only this time or stop the
/// repeat, like deleting a repeating event in Calendar.
struct DontSendDialog: ViewModifier {
    /// The repeating text being asked about.
    @Binding var asking: ScheduledMessage?
    let store: MessageStore
    /// Runs after the text is skipped or deleted, with its id, for example
    /// to close a sheet.
    var onDone: (UUID) -> Void = { _ in }
    /// Ask with an alert even outside the side panel (the list's swipe in
    /// the wide layout).
    var wide = false

    @Environment(\.besideList) private var besideList
    @Environment(\.opensBesideList) private var opensBesideList

    private var asAlert: Bool { wide || besideList || opensBesideList }

    private func isPresented(asAlert: Bool) -> Binding<Bool> {
        Binding(
            get: { asking != nil && self.asAlert == asAlert },
            set: { if !$0 { asking = nil } }
        )
    }

    // An action sheet on the phone, like Calendar. On the iPhone Duo's wide
    // layout that becomes a popover pointing at nothing, so it's an alert
    // there. Both are always attached, so folding never rebuilds the screen.
    func body(content: Content) -> some View {
        content
            .confirmationDialog(
                title(asking),
                isPresented: isPresented(asAlert: false),
                titleVisibility: .visible,
                presenting: asking
            ) { message in
                buttons(message)
            } message: { message in
                question(message)
            }
            .alert(title(asking), isPresented: isPresented(asAlert: true), presenting: asking) { message in
                buttons(message)
            } message: { message in
                question(message)
            }
    }

    @ViewBuilder
    private func buttons(_ message: ScheduledMessage) -> some View {
        Button("Skip This One") {
            store.skip(id: message.id)
            onDone(message.id)
        }
        Button("Stop Repeating", role: .destructive) {
            store.delete(id: message.id)
            onDone(message.id)
        }
        Button("Cancel", role: .cancel) {}
    }

    /// Names whose text it is: swiped on the list, the text open beside it
    /// may be a different one.
    private func title(_ message: ScheduledMessage?) -> Text {
        guard let message else { return Text("This text repeats") }
        return Text("\(message.displayRecipient)'s text repeats")
    }

    private func question(_ message: ScheduledMessage) -> Text {
        Text("Repeat: \(message.repeatSummary() ?? "")\nSkip just this one, or stop repeating it?")
    }
}

extension View {
    func dontSendDialog(
        asking: Binding<ScheduledMessage?>,
        store: MessageStore,
        onDone: @escaping (UUID) -> Void = { _ in },
        wide: Bool = false
    ) -> some View {
        modifier(DontSendDialog(asking: asking, store: store, onDone: onDone, wide: wide))
    }
}

extension MessageStore {
    /// Don't Send: deletes a one-off text and returns true. For a repeating
    /// text it does nothing and returns false, so the caller asks first.
    func dontSendIfOneOff(_ message: ScheduledMessage) -> Bool {
        guard message.repetition == nil else { return false }
        delete(id: message.id)
        return true
    }
}
