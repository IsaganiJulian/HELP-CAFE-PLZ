import Foundation
import Observation

@Observable
final class NoteEditorViewModel {
    var noteText: String = ""
    var drinkRating: Int = 5
    var ambianceRating: Int = 5
    var specificDrinkOrdered: String = ""
    var tagInput: String = ""
    var tags: [String] = []
    var dateVisited: Date = Date()
    var isDrinkRatingEnabled: Bool = false
    var isAmbianceRatingEnabled: Bool = false

    func addTag() {
        let trimmed = tagInput.trimmingCharacters(in: .whitespaces).lowercased()
        guard !trimmed.isEmpty, !tags.contains(trimmed) else {
            tagInput = ""
            return
        }
        tags.append(trimmed)
        tagInput = ""
    }

    func removeTag(_ tag: String) {
        tags.removeAll { $0 == tag }
    }

    var isValid: Bool {
        !noteText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func buildNote() -> PersonalNote {
        PersonalNote(
            noteText: noteText,
            drinkRating: isDrinkRatingEnabled ? drinkRating : nil,
            ambianceRating: isAmbianceRatingEnabled ? ambianceRating : nil,
            specificDrinkOrdered: specificDrinkOrdered.isEmpty ? nil : specificDrinkOrdered,
            tags: tags,
            dateVisited: dateVisited
        )
    }

    /// Pre-populate for editing an existing note
    func load(from note: PersonalNote) {
        noteText = note.noteText
        if let dr = note.drinkRating { drinkRating = dr; isDrinkRatingEnabled = true }
        if let ar = note.ambianceRating { ambianceRating = ar; isAmbianceRatingEnabled = true }
        specificDrinkOrdered = note.specificDrinkOrdered ?? ""
        tags = note.tags
        dateVisited = note.dateVisited
    }
}
