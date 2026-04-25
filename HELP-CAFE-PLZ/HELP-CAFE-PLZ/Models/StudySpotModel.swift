import Foundation
import SwiftData

@Model
final class CoffeeShopModel {
    @Attribute(.unique) var shopID: String
    var name: String
    var address: String
    var city: String?               // US city
    var state: String?              // US state (e.g., "CA", "NY")
    var latitude: Double
    var longitude: Double
    var overallRating: Double?       // from OSM / community rating
    var isFavorited: Bool = false
    var isPinned: Bool = false      // user can pin for priority
    var userRating: Double?         // user's own rating for the place
    var userComment: String?        // user's comment about the place
    var userImages: [String] = []   // URLs or local paths to user-uploaded images
    var dateFirstSaved: Date = Date()

    // Coffee shop/cafe specific amenities
    var hasWifi: Bool?
    var hasOutdoorSeating: Bool?
    var hasParking: Bool?
    var servesFood: Bool?
    var wheelchairAccessible: Bool?
    var openingHours: String?
    var phone: String?
    var website: String?
    var specialty: String?           // e.g. "3rd wave", "roastery", etc.

    @Relationship(deleteRule: .cascade, inverse: \PersonalNote.shop)
    var notes: [PersonalNote] = []

    // Relationship to menu items (to be created)
    @Relationship(deleteRule: .cascade)
    var menu: [MenuItem] = []

    init(
        shopID: String,
        name: String,
        address: String,
        city: String? = nil,
        state: String? = nil,
        latitude: Double,
        longitude: Double
    ) {
        self.shopID = shopID
        self.name = name
        self.address = address
        self.city = city
        self.state = state
        self.latitude = latitude
        self.longitude = longitude
    }

    /// Average drink rating from all personal notes
    var averageDrinkRating: Double? {
        let ratings = notes.compactMap { $0.drinkRating }
        guard !ratings.isEmpty else { return nil }
        return Double(ratings.reduce(0, +)) / Double(ratings.count)
    }

    /// Average ambiance rating from all personal notes
    var averageAmbianceRating: Double? {
        let ratings = notes.compactMap { $0.ambianceRating }
        guard !ratings.isEmpty else { return nil }
        return Double(ratings.reduce(0, +)) / Double(ratings.count)
    }

    /// All unique tags across all notes for this spot
    var allTags: [String] {
        Array(Set(notes.flatMap { $0.tags })).sorted()
    }
}
