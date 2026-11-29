import Foundation
import ScheduledTextsCore

/// Where the app should go next: a sheet, or the system compose screen.
enum Route: Identifiable, Equatable {
    case new
    /// New Text, filled in ("Schedule for Kate").
    case draft(ScheduledMessage)
    case settings
    /// The Birthdays page on its own, opened from the Birthdays row beside
    /// the list (not pushed inside Settings).
    case birthdays
    /// "Send this text?" with Send, Edit and Don't Send.
    case review(UUID)
    case edit(UUID)
    /// The prefilled system compose sheet.
    case send(UUID)

    /// Texts opened from the list, and new ones. On a wide screen (iPhone Duo unfolded,
    /// landscape) these show beside the list instead of as a sheet.
    var showsBesideList: Bool {
        switch self {
        case .review, .edit, .new, .draft, .settings, .birthdays: return true
        default: return false
        }
    }

    /// New Text or the editor, the screens with edits to lose.
    var isEditor: Bool {
        switch self {
        case .new, .draft, .edit: return true
        default: return false
        }
    }

    /// The text this route is about, if any.
    var messageID: UUID? {
        switch self {
        case .review(let id), .edit(let id), .send(let id): return id
        case .draft(let message): return message.id
        default: return nil
        }
    }

    var id: String {
        switch self {
        case .new: return "new"
        case .draft(let message): return "draft-\(message.id)"
        case .settings: return "settings"
        case .birthdays: return "birthdays"
        case .review(let id): return "review-\(id)"
        case .edit(let id): return "edit-\(id)"
        case .send(let id): return "send-\(id)"
        }
    }
}

/// Notifications can arrive before any view exists (a tap that launches the
/// app), so they go through this shared object and the views pick it up.
@MainActor
final class Router: ObservableObject {
    static let shared = Router()

    /// The sheet over the main list.
    @Published var sheet: Route?
    /// A message waiting to be opened in the compose sheet. The compose
    /// sheet is UIKit, so the main view presents it instead of `sheet`.
    @Published var pendingSend: UUID?

    /// An existing text's edits that aren't saved yet. Folding or unfolding
    /// an iPhone Duo moves the editor between a sheet and the side of the
    /// list, which builds a new editor; it starts from these so nothing
    /// typed is lost.
    var unsavedEdit: ScheduledMessage?
    /// The unsaved edits are a brand-new text (New Text), not one already
    /// in the list.
    var unsavedEditIsNewText = false
    /// The editor field that had the keyboard, so the rebuilt editor gets
    /// it back after a fold or unfold.
    var editorFocus: EditorField?

    /// A text waiting to open beside the list once the person says the
    /// editor's unsaved changes can go.
    @Published var confirmingDiscard: Route?

    /// Opens a route that may take over the side of the list. If the editor
    /// there has unsaved changes, asks first instead.
    func openAsking(_ route: Route, besideList: Bool) {
        // Only an editor that's showing has edits to lose: a leftover
        // unsavedEdit under "Send this text?" or Settings never asks.
        guard unsavedEdit != nil, let current = sheet, current.isEditor, current.id != route.id else {
            open(route)
            return
        }
        if besideList, route.showsBesideList {
            confirmingDiscard = route
        }
        // As a sheet, the editor covers the list; a tap that lands while
        // it's still sliding up doesn't throw its edits away.
    }

    func open(_ route: Route) {
        settingsOnBirthdays = false
        unsavedEdit = nil
        editorFocus = nil
        returnToBirthdays = false
        switch route {
        case .send(let id):
            returnAfterEdit = nil
            sheet = nil
            pendingSend = id
        default:
            sheet = route
        }
    }

    /// Where to go when the editor closes, when it was opened from
    /// "Send this text?" (so you land back there, not on the list).
    private var returnAfterEdit: UUID?

    /// Opens the editor from "Send this text?".
    func editFromReview(_ id: UUID) {
        unsavedEdit = nil
        editorFocus = nil
        returnAfterEdit = id
        sheet = .edit(id)
    }

    /// Closes the editor. Goes back to "Send this text?" if that's where it
    /// was opened from and the text is still due.
    func closeEditor(stillDue: Bool) {
        unsavedEdit = nil
        editorFocus = nil
        if returnToBirthdays {
            returnToBirthdays = false
            if birthdaysOnItsOwn {
                sheet = .birthdays
            } else {
                openBirthdaysWhenShown = true
                sheet = .settings
            }
            return
        }
        let back = returnAfterEdit
        returnAfterEdit = nil
        if let back, stillDue {
            sheet = .review(back)
        } else {
            sheet = nil
        }
    }

    /// Bumped to build the editor beside the list again from the saved text.
    @Published var editorGeneration = 0

    /// Saved beside the list: the text stays open in a fresh editor, with
    /// nothing unsaved. Where Cancel goes back to is kept.
    func reopenAfterSave(_ id: UUID) {
        unsavedEdit = nil
        editorFocus = nil
        editorGeneration += 1
        sheet = .edit(id)
    }

    /// A birthday text opened from the Birthdays page in Settings beside the
    /// list: closing its editor goes back to that page.
    var returnToBirthdays = false
    /// That Birthdays page was the one opened from the list's Birthdays
    /// row, not the one inside Settings.
    var birthdaysOnItsOwn = false
    /// Settings opens straight on its Birthdays page.
    var openBirthdaysWhenShown = false
    /// Bumped to send open Settings back to its first page.
    @Published var settingsToRoot = 0
    /// Settings beside the list is past its first page, so the rail shows
    /// a Back button.
    @Published var settingsCanGoBack = false
    /// Settings is on its Birthdays page. Rotating or folding moves
    /// Settings between the side panel and a sheet, which builds it again;
    /// it reopens on Birthdays from this.
    var settingsOnBirthdays = false
    /// Bumped by the rail's Back button: Settings goes back one page.
    @Published var settingsBack = 0

    /// Set by "Turn On for Everyone": Settings opens and flips the switch
    /// on where you can see it.
    @Published var turnOnBirthdaysWhenShown = false

    func close() {
        settingsOnBirthdays = false
        unsavedEdit = nil
        editorFocus = nil
        returnToBirthdays = false
        returnAfterEdit = nil
        sheet = nil
    }
}
