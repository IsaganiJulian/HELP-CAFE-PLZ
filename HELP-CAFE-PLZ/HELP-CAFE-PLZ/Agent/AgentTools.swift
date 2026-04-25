import Foundation

/// Defines the 4 tools the AI agent can call.
enum AgentTools {

    static var all: [GeminiTool] {
        [GeminiTool(functionDeclarations: [
            searchUserNotes,
            getNearbySpotsDeclaration,
            getPreferencesSummary,
            getSpotNotes
        ])]
    }

    // MARK: - search_user_notes
    static let searchUserNotes = GeminiFunctionDeclaration(
        name: "search_user_notes",
        description: "Search the user's personal notes and ratings from places they have visited. Use this to find spots where they rated drinks or ambiance highly, or to find specific drinks they mentioned enjoying.",
        parameters: GeminiParameters(
            type: "object",
            properties: [
                "query": GeminiProperty(
                    type: "string",
                    description: "Keyword to search for in notes, e.g. 'chai', 'quiet', 'great wifi'"
                ),
                "min_drink_rating": GeminiProperty(
                    type: "integer",
                    description: "Minimum drink rating (1–10) to filter by"
                ),
                "min_ambiance_rating": GeminiProperty(
                    type: "integer",
                    description: "Minimum ambiance/study vibe rating (1–10) to filter by"
                ),
                "tags": GeminiProperty(
                    type: "array",
                    description: "Filter by specific tags like 'strawberry chai', 'matcha', 'cold foam'",
                    items: GeminiPropertyItems(type: "string")
                ),
                "limit": GeminiProperty(
                    type: "integer",
                    description: "Max number of results to return (default 5)"
                )
            ],
            required: []
        )
    )

    // MARK: - get_nearby_spots
    static let getNearbySpotsDeclaration = GeminiFunctionDeclaration(
        name: "get_nearby_spots",
        description: "Fetch cafes and study spots near the user's current location from OpenStreetMap. Use this to find places the user hasn't visited yet or to confirm a known spot is nearby.",
        parameters: GeminiParameters(
            type: "object",
            properties: [
                "radius_meters": GeminiProperty(
                    type: "integer",
                    description: "Search radius in meters (default 1000)"
                ),
                "requires_wifi": GeminiProperty(
                    type: "boolean",
                    description: "Only return places with WiFi if true"
                ),
                "requires_parking": GeminiProperty(
                    type: "boolean",
                    description: "Only return places with parking if true"
                ),
                "limit": GeminiProperty(
                    type: "integer",
                    description: "Max results (default 8)"
                )
            ],
            required: []
        )
    )

    // MARK: - get_preferences_summary
    static let getPreferencesSummary = GeminiFunctionDeclaration(
        name: "get_preferences_summary",
        description: "Get a summary of what the user tends to like based on all their notes and ratings — their top spots, favorite drinks, and average ratings. Call this first when starting a recommendation.",
        parameters: GeminiParameters(
            type: "object",
            properties: [:],
            required: []
        )
    )

    // MARK: - get_spot_notes
    static let getSpotNotes = GeminiFunctionDeclaration(
        name: "get_spot_notes",
        description: "Get all personal notes the user has written about a specific spot by name.",
        parameters: GeminiParameters(
            type: "object",
            properties: [
                "spot_name": GeminiProperty(
                    type: "string",
                    description: "The name of the study spot or cafe"
                )
            ],
            required: ["spot_name"]
        )
    )
}
