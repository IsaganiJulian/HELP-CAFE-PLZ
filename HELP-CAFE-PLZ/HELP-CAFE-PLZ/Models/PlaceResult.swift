import Foundation
import CoreLocation

/// Transient model — returned from Overpass API, never persisted directly.
/// Only saved to SwiftData when user favorites or writes a note.
struct CoffeeShopResult: Identifiable, Hashable {
    let id: String              // OSM node/way id as string
    let name: String
    let address: String
    let coordinate: CLLocationCoordinate2D
    let phone: String?
    let website: String?
    let openingHours: String?
    let hasWifi: Bool?
    let hasOutdoorSeating: Bool?
    let hasParking: Bool?
    let wheelchairAccessible: Bool?
    let servesFood: Bool?
    let specialty: String?      // e.g. "3rd wave", "roastery", etc.
    var distanceMeters: Double? // computed client-side after fetch

    var isOpenIndicator: String {
        guard let hours = openingHours else { return "Hours unknown" }
        return hours
    }

    static func == (lhs: CoffeeShopResult, rhs: CoffeeShopResult) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }

    // Convert to a SwiftData model for persistence
    func toCoffeeShopModel() -> CoffeeShopModel {
        let model = CoffeeShopModel(
            shopID: id,
            name: name,
            address: address,
            latitude: coordinate.latitude,
            longitude: coordinate.longitude
        )
        model.hasWifi = hasWifi
        model.hasOutdoorSeating = hasOutdoorSeating
        model.hasParking = hasParking
        model.wheelchairAccessible = wheelchairAccessible
        model.servesFood = servesFood
        model.openingHours = openingHours
        model.phone = phone
        model.website = website
        model.specialty = specialty
        return model
    }
}

extension CLLocationCoordinate2D: @retroactive Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(latitude)
        hasher.combine(longitude)
    }
    public static func == (lhs: CLLocationCoordinate2D, rhs: CLLocationCoordinate2D) -> Bool {
        lhs.latitude == rhs.latitude && lhs.longitude == rhs.longitude
    }
}
