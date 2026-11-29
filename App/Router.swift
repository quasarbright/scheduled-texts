import Foundation
import ScheduledTextsCore

/// Where the app should go next: a sheet, or the system compose screen.
enum Route: Identifiable, Equatable {
    case new
    /// New Text, filled in ("Schedule for Kate").
    case draft(ScheduledMessage)
    case settings
    /// "Send this text?" with Send, Edit and Don't Send.
    case review(UUID)
    case edit(UUID)
    /// The prefilled system compose sheet.
    case send(UUID)

    /// Texts opened from the list. On a wide screen (iPhone Duo unfolded,
    /// landscape) these show beside the list instead of as a sheet.
    var showsBesideList: Bool {
        switch self {
        case .review, .edit: return true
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

    func open(_ route: Route) {
        unsavedEdit = nil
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
        returnAfterEdit = id
        sheet = .edit(id)
    }

    /// Closes the editor. Goes back to "Send this text?" if that's where it
    /// was opened from and the text is still due.
    func closeEditor(stillDue: Bool) {
        unsavedEdit = nil
        let back = returnAfterEdit
        returnAfterEdit = nil
        if let back, stillDue {
            sheet = .review(back)
        } else {
            sheet = nil
        }
    }

    /// Set by "Turn On for Everyone": Settings opens and flips the switch
    /// on where you can see it.
    @Published var turnOnBirthdaysWhenShown = false

    func close() {
        unsavedEdit = nil
        returnAfterEdit = nil
        sheet = nil
    }
}
