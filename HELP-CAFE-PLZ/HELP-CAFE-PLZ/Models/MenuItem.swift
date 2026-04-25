import Foundation
import SwiftData

@Model
final class MenuItem {
    @Attribute(.unique) var id: String
    var name: String
    var description: String?
    var price: Double?
    var type: MenuItemType // e.g. coffee, tea, pastry
    var rating: Double?    // average user rating
    var images: [String] = [] // URLs or local paths to images
    var tags: [String] = []   // e.g., "iced", "vegan", "signature"
    var shop: CoffeeShopModel?

    // Relationship to user notes/ratings for this menu item
    @Relationship(deleteRule: .cascade)
    var userNotes: [UserDrinkPreference] = []

    init(id: String, name: String, type: MenuItemType, price: Double? = nil, description: String? = nil, images: [String] = [], tags: [String] = []) {
        self.id = id
        self.name = name
        self.type = type
        self.price = price
        self.description = description
        self.images = images
        self.tags = tags
    }
}

enum MenuItemType: String, CaseIterable, Codable {
    case coffee
    case tea
    case pastry
    case food
    case other
}
