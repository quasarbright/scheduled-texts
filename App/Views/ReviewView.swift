import ScheduledTextsCore
import SwiftUI

/// "Send this text?" Shown when the person taps a notification or a text
/// that's ready to send.
struct ReviewView: View {
    let message: ScheduledMessage

    @EnvironmentObject private var store: MessageStore
    @EnvironmentObject private var router: Router

    @State private var askingDontSend: ScheduledMessage?
    @Environment(\.besideList) private var besideList
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    var body: some View {
        NavigationStack {
            Group {
                if typeSize.isAccessibilitySize || verticalSizeClass == .compact {
                    // At the largest text sizes, or on a phone turned
                    // sideways, the buttons alone fill the screen, so they
                    // scroll with the message instead of squeezing it to a
                    // sliver.
                    ScrollView {
                        VStack(spacing: 24) {
                            details
                            buttons
                        }
                    }
                } else {
                    VStack(spacing: 16) {
                        // The part you're deciding on scrolls, so a long
                        // message is never cut off. The buttons stay put.
                        ScrollView { details }
                            .scrollBounceBehavior(.basedOnSize)
                        buttons
                    }
                }
            }
            .padding()
            // Beside the list, gray like the editor and Settings in the same
            // panel.
            .background(besideList ? Color(.systemGroupedBackground) : Color(.systemBackground))
            .dontSendDialog(asking: $askingDontSend, store: store) { _ in
                router.close()
            }
            .navigationTitle("Send this text?")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // Beside the list there's nothing to close: tapping another
                // text moves on.
                if !besideList {
                    ToolbarItem(placement: .cancellationAction) {
                        // Leaves the text in Ready to Send. Remind Me Later is the
                        // way to be asked again.
                        Button("Close") { router.close() }
                    }
                }
            }
        }
        // Full height: with four buttons, half the screen leaves too little
        // room for the message you're deciding on.
        .presentationDetents([.large])
    }

    /// Who it's to, the message and when.
    private var details: some View {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("To \(message.displayRecipient)")
                        .font(.headline)
                    if message.recipientName != nil {
                        Text(message.recipientAddress)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }

                Text(message.body)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .foregroundStyle(.white)
                    .background(Color.blue, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .containerRelativeFrame(.horizontal, alignment: .trailing) { width, _ in width * 0.8 }
                    .frame(maxWidth: .infinity, alignment: .trailing)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Scheduled for \(SendTimeFormat.string(for: message.sendAt))")
                    if let summary = message.repeatSummary() {
                        Label(summary, systemImage: "repeat")
                    }
                }
                .font(.footnote)
                .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var buttons: some View {
        VStack(spacing: 12) {
            Button {
                router.open(.send(message.id))
            } label: {
                Label("Send", systemImage: "paperplane.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)

            Menu {
                ForEach(RemindLater.options(at: Date())) { option in
                    Button(option.title) {
                        store.remindLater(id: message.id, option)
                        router.close()
                    }
                }
            } label: {
                Label("Remind Me Later", systemImage: "clock")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            // Soonest first, top to bottom, even though the menu
            // opens upward from a button low on the screen.
            .menuOrder(.fixed)

            Button {
                router.editFromReview(message.id)
            } label: {
                Label("Edit", systemImage: "pencil")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)

            Button(role: .destructive) {
                if store.dontSendIfOneOff(message) {
                    router.close()
                } else {
                    askingDontSend = message
                }
            } label: {
                Label("Don't Send", systemImage: "xmark")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
        .controlSize(.large)
        // Phone-width buttons on a wide sheet (unfolded portrait).
        // Beside the list the panel is phone-width already, and the
        // buttons line up with the text above them.
        .frame(maxWidth: besideList ? .infinity : 400)
    }
}

extension EnvironmentValues {
    /// Shown beside the list on a wide screen instead of as a sheet.
    @Entry var besideList = false
    /// This screen sits in the list column of the wide layout, so the texts
    /// it opens go beside it, not in a sheet.
    @Entry var opensBesideList = false
}
