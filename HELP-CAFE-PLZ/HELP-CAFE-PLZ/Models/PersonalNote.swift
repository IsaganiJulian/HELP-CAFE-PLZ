import Foundation
import SwiftData

@Model
final class PersonalNote {
    var id: UUID = UUID()
    var noteText: String
    var drinkRating: Int?           // 1–5 stars
    var ambianceRating: Int?        // 1–5 stars
    var tags: [String] = []        // Selectable tags
    var dateVisited: Date
    var dateCreated: Date = Date()

    // Relationships
    var shop: CoffeeShopModel?     // The coffee shop this note is for
    var menuItem: MenuItem?        // The specific drink/food ordered (optional)

    var photoURL: String?          // Optional photo attachment (URL or local path)

    init(
        noteText: String,
        drinkRating: Int? = nil,
        ambianceRating: Int? = nil,
        tags: [String] = [],
        dateVisited: Date = Date(),
        shop: CoffeeShopModel? = nil,
        menuItem: MenuItem? = nil,
        photoURL: String? = nil
    ) {
        self.noteText = noteText
        self.drinkRating = drinkRating
        self.ambianceRating = ambianceRating
        self.tags = tags
        self.dateVisited = dateVisited
        self.shop = shop
        self.menuItem = menuItem
        self.photoURL = photoURL
    }

    /// Summary line for list display
    var summaryLine: String {
        var parts: [String] = []
        if let menu = menuItem { parts.append(menu.name) }
        if let dr = drinkRating { parts.append("Drink \(dr)/5") }
        if let ar = ambianceRating { parts.append("Vibe \(ar)/5") }
        return parts.isEmpty ? noteText : parts.joined(separator: " · ")
    }
}
