import Foundation
import CoreLocation
import SwiftData

/// Routes Gemini function calls to real data sources and returns JSON results.
@MainActor
struct ToolExecutor {
    let notesRepo: NotesRepository
    let overpassService: OverpassService
    var userLocation: CLLocation?

    func execute(functionCall: GeminiFunctionCall) async -> JSONValue {
        let args = functionCall.args.objectValue ?? [:]

        do {
            switch functionCall.name {
            case "search_user_notes":
                return try await searchUserNotes(args: args)
            case "get_nearby_spots":
                return try await getNearbySpots(args: args)
            case "get_preferences_summary":
                return try await getPreferencesSummary()
            case "get_spot_notes":
                return try await getSpotNotes(args: args)
            default:
                return .object(["error": .string("Unknown tool: \(functionCall.name)")])
            }
        } catch {
            return .object(["error": .string(error.localizedDescription)])
        }
    }

    // MARK: - Tool Implementations

    private func searchUserNotes(args: [String: JSONValue]) throws -> JSONValue {
        let query = args["query"]?.stringValue
        let minDrink = args["min_drink_rating"]?.intValue
        let minAmbiance = args["min_ambiance_rating"]?.intValue
        let tags = args["tags"]?.arrayValue?.compactMap { $0.stringValue }
        let limit = args["limit"]?.intValue ?? 5

        let results = try notesRepo.searchNotes(
            query: query,
            minDrinkRating: minDrink,
            minAmbianceRating: minAmbiance,
            tags: tags,
            limit: limit
        )

        if results.isEmpty {
            return .object(["message": .string("No notes found matching your criteria. The user may not have visited any matching spots yet.")])
        }

        let encoded = try JSONEncoder().encode(results)
        let decoded = try JSONDecoder().decode(JSONValue.self, from: encoded)
        return decoded
    }

    private func getNearbySpots(args: [String: JSONValue]) async throws -> JSONValue {
        guard let location = userLocation else {
            return .object(["error": .string("User location not available.")])
        }

        var filters = FilterPreferences()
        if let r = args["radius_meters"]?.intValue { filters.radiusMeters = Double(r) }
        if let w = args["requires_wifi"]?.boolValue { filters.requiresWifi = w }
        if let p = args["requires_parking"]?.boolValue { filters.requiresParking = p }
        let limit = args["limit"]?.intValue ?? 8

        let spots = try await overpassService.searchNearby(location: location, filters: filters)
        let limited = Array(spots.prefix(limit))

        let summaries = limited.map { spot -> [String: JSONValue] in
            var dict: [String: JSONValue] = [
                "name": .string(spot.name),
                "address": .string(spot.address),
                "distance_meters": .number(spot.distanceMeters ?? 0)
            ]
            if let hours = spot.openingHours { dict["opening_hours"] = .string(hours) }
            if let wifi = spot.hasWifi { dict["has_wifi"] = .bool(wifi) }
            if let parking = spot.hasParking { dict["has_parking"] = .bool(parking) }
            if let outdoor = spot.hasOutdoorSeating { dict["outdoor_seating"] = .bool(outdoor) }
            return dict
        }

        return .object([
            "count": .number(Double(summaries.count)),
            "spots": .array(summaries.map { .object($0) })
        ])
    }

    private func getPreferencesSummary() throws -> JSONValue {
        let summary = try notesRepo.preferencesSummary()
        let encoded = try JSONEncoder().encode(summary)
        let decoded = try JSONDecoder().decode(JSONValue.self, from: encoded)
        return decoded
    }

    private func getSpotNotes(args: [String: JSONValue]) throws -> JSONValue {
        guard let spotName = args["spot_name"]?.stringValue else {
            return .object(["error": .string("spot_name is required")])
        }

        let results = try notesRepo.searchNotes(query: spotName, limit: 10)
        let spotResults = results.filter {
            $0.spotName.lowercased().contains(spotName.lowercased())
        }

        if spotResults.isEmpty {
            return .object(["message": .string("No notes found for '\(spotName)'.")])
        }

        let encoded = try JSONEncoder().encode(spotResults)
        let decoded = try JSONDecoder().decode(JSONValue.self, from: encoded)
        return decoded
    }
}
