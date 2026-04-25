import Foundation
import SwiftData

/// High-level interface for reading/writing personal notes and study spots.
/// Used by the ToolExecutor so the AI agent can query user data.
@MainActor
struct NotesRepository {
    let context: ModelContext

    // MARK: - Spots

    func fetchOrCreate(from result: PlaceResult) -> StudySpotModel {
        let pid = result.id
        let descriptor = FetchDescriptor<StudySpotModel>(
            predicate: #Predicate { $0.placeID == pid }
        )
        if let existing = (try? context.fetch(descriptor))?.first {
            return existing
        }
        let model = result.toStudySpotModel()
        context.insert(model)
        return model
    }

    func allSpots() throws -> [StudySpotModel] {
        try context.fetch(FetchDescriptor<StudySpotModel>())
    }

    func favoriteSpots() throws -> [StudySpotModel] {
        try context.fetch(FetchDescriptor<StudySpotModel>(
            predicate: #Predicate { $0.isFavorited }
        ))
    }

    func toggleFavorite(_ spot: StudySpotModel) {
        spot.isFavorited.toggle()
        try? context.save()
    }

    // MARK: - Notes

    func addNote(_ note: PersonalNote, to spot: StudySpotModel) {
        note.spot = spot
        context.insert(note)
        try? context.save()
    }

    func deleteNote(_ note: PersonalNote) {
        context.delete(note)
        try? context.save()
    }

    func allNotes() throws -> [PersonalNote] {
        try context.fetch(FetchDescriptor<PersonalNote>(
            sortBy: [SortDescriptor(\.dateVisited, order: .reverse)]
        ))
    }

    // MARK: - AI-Friendly Search (used by ToolExecutor)

    /// Search notes by keyword, min drink rating, min ambiance rating, or tags.
    func searchNotes(
        query: String? = nil,
        minDrinkRating: Int? = nil,
        minAmbianceRating: Int? = nil,
        tags: [String]? = nil,
        limit: Int = 5
    ) throws -> [NoteSearchResult] {
        let allNotes = try allNotes()
        var filtered = allNotes

        if let q = query?.lowercased(), !q.isEmpty {
            filtered = filtered.filter {
                $0.noteText.lowercased().contains(q) ||
                ($0.specificDrinkOrdered?.lowercased().contains(q) ?? false) ||
                $0.tags.contains(where: { $0.lowercased().contains(q) }) ||
                ($0.spot?.name.lowercased().contains(q) ?? false)
            }
        }
        if let min = minDrinkRating {
            filtered = filtered.filter { ($0.drinkRating ?? 0) >= min }
        }
        if let min = minAmbianceRating {
            filtered = filtered.filter { ($0.ambianceRating ?? 0) >= min }
        }
        if let tags, !tags.isEmpty {
            filtered = filtered.filter { note in
                tags.contains(where: { tag in
                    note.tags.contains(where: { $0.lowercased().contains(tag.lowercased()) }) ||
                    (note.specificDrinkOrdered?.lowercased().contains(tag.lowercased()) ?? false)
                })
            }
        }

        return Array(filtered.prefix(limit)).map { NoteSearchResult(from: $0) }
    }

    /// Returns a summary of the user's preferences based on their note history.
    func preferencesSummary() throws -> PreferencesSummary {
        let notes = try allNotes()
        guard !notes.isEmpty else {
            return PreferencesSummary(totalNotes: 0, topSpots: [], favoriteDrinks: [], averageDrinkRating: nil, averageAmbianceRating: nil)
        }

        let drinkRatings = notes.compactMap { $0.drinkRating }
        let ambianceRatings = notes.compactMap { $0.ambianceRating }
        let avgDrink = drinkRatings.isEmpty ? nil : Double(drinkRatings.reduce(0, +)) / Double(drinkRatings.count)
        let avgAmbiance = ambianceRatings.isEmpty ? nil : Double(ambianceRatings.reduce(0, +)) / Double(ambianceRatings.count)

        // Count drink mentions
        var drinkCounts: [String: Int] = [:]
        for note in notes {
            if let drink = note.specificDrinkOrdered { drinkCounts[drink, default: 0] += 1 }
            for tag in note.tags { drinkCounts[tag, default: 0] += 1 }
        }
        let topDrinks = drinkCounts.sorted { $0.value > $1.value }.prefix(5).map { $0.key }

        // Top spots by avg drink rating
        let spots = try allSpots()
        let topSpots = spots
            .filter { !$0.notes.isEmpty }
            .sorted { ($0.averageDrinkRating ?? 0) > ($1.averageDrinkRating ?? 0) }
            .prefix(3)
            .map { SpotSummary(name: $0.name, avgDrinkRating: $0.averageDrinkRating, noteCount: $0.notes.count) }

        return PreferencesSummary(
            totalNotes: notes.count,
            topSpots: Array(topSpots),
            favoriteDrinks: Array(topDrinks),
            averageDrinkRating: avgDrink,
            averageAmbianceRating: avgAmbiance
        )
    }
}

// MARK: - Result Types for AI

struct NoteSearchResult: Encodable {
    let spotName: String
    let noteText: String
    let drinkRating: Int?
    let ambianceRating: Int?
    let drinkOrdered: String?
    let tags: [String]
    let dateVisited: String

    init(from note: PersonalNote) {
        self.spotName = note.spot?.name ?? "Unknown spot"
        self.noteText = note.noteText
        self.drinkRating = note.drinkRating
        self.ambianceRating = note.ambianceRating
        self.drinkOrdered = note.specificDrinkOrdered
        self.tags = note.tags
        self.dateVisited = ISO8601DateFormatter().string(from: note.dateVisited)
    }
}

struct PreferencesSummary: Encodable {
    let totalNotes: Int
    let topSpots: [SpotSummary]
    let favoriteDrinks: [String]
    let averageDrinkRating: Double?
    let averageAmbianceRating: Double?
}

struct SpotSummary: Encodable {
    let name: String
    let avgDrinkRating: Double?
    let noteCount: Int
}
