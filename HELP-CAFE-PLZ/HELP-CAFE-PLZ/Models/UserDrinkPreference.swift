import Foundation
import SwiftData

@Model
final class UserDrinkPreference {
    @Attribute(.unique) var id: String
    var userID: String
    var menuItem: MenuItem?
    var shop: CoffeeShopModel?      // Optional reference to the shop
    var rating: Int?                // 1–5 stars
    var notes: String?
    var tags: [String] = []         // e.g., "iced", "sweet", "signature"
    var photoURL: String?           // Optional photo of the drink
    var dateRated: Date = Date()

    init(id: String, userID: String, menuItem: MenuItem?, shop: CoffeeShopModel? = nil, rating: Int? = nil, notes: String? = nil, tags: [String] = [], photoURL: String? = nil) {
        self.id = id
        self.userID = userID
        self.menuItem = menuItem
        self.shop = shop
        self.rating = rating
        self.notes = notes
        self.tags = tags
        self.photoURL = photoURL
    }
}
