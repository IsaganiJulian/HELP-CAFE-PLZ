import Foundation
import CoreLocation

/// Fetches cafes/study spots from OpenStreetMap via the Overpass API.
/// 100% free — no API key required.
struct OverpassService {

    private static let endpoint = "https://overpass-api.de/api/interpreter"

    // MARK: - Search Nearby
    func searchNearby(
        location: CLLocation,
        filters: FilterPreferences
    ) async throws -> [PlaceResult] {
        let lat = location.coordinate.latitude
        let lon = location.coordinate.longitude
        let radius = filters.radiusMeters

        let query = buildQuery(lat: lat, lon: lon, radius: radius)

        var request = URLRequest(url: URL(string: Self.endpoint)!)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = "data=\(query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")".data(using: .utf8)
        request.timeoutInterval = 20

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw OverpassError.serverError
        }

        let decoded = try JSONDecoder().decode(OverpassResponse.self, from: data)
        var results = decoded.elements.compactMap { element -> PlaceResult? in
            PlaceResult(from: element, userLocation: location)
        }

        // Client-side filter by selected amenities
        results = applyFilters(results, filters: filters)

        // Sort
        results = sort(results, by: filters.sortOrder)

        return results
    }

    // MARK: - Overpass Query Builder
    private func buildQuery(lat: Double, lon: Double, radius: Double) -> String {
        """
        [out:json][timeout:20];
        (
          node["amenity"="cafe"](around:\(Int(radius)),\(lat),\(lon));
          node["amenity"="coffee_shop"](around:\(Int(radius)),\(lat),\(lon));
          node["shop"="coffee"](around:\(Int(radius)),\(lat),\(lon));
          node["amenity"="library"](around:\(Int(radius)),\(lat),\(lon));
          way["amenity"="cafe"](around:\(Int(radius)),\(lat),\(lon));
          way["amenity"="library"](around:\(Int(radius)),\(lat),\(lon));
        );
        out center tags;
        """
    }

    // MARK: - Filtering
    private func applyFilters(_ results: [PlaceResult], filters: FilterPreferences) -> [PlaceResult] {
        results.filter { spot in
            if filters.requiresWifi, spot.hasWifi != true { return false }
            if filters.requiresParking, spot.hasParking != true { return false }
            if filters.requiresOutdoorSeating, spot.hasOutdoorSeating != true { return false }
            if filters.requiresWheelchairAccess, spot.wheelchairAccessible != true { return false }
            if filters.requiresFood, spot.servesFood != true { return false }
            return true
        }
    }

    // MARK: - Sorting
    private func sort(_ results: [PlaceResult], by order: SortOrder) -> [PlaceResult] {
        switch order {
        case .distance:
            return results.sorted { ($0.distanceMeters ?? .infinity) < ($1.distanceMeters ?? .infinity) }
        case .rating, .mostNoted:
            return results.sorted { ($0.distanceMeters ?? .infinity) < ($1.distanceMeters ?? .infinity) }
        }
    }
}

// MARK: - Overpass Response Models
private struct OverpassResponse: Decodable {
    let elements: [OverpassElement]
}

private struct OverpassElement: Decodable {
    let type: String
    let id: Int
    let lat: Double?
    let lon: Double?
    let center: OverpassCenter?
    let tags: [String: String]?

    struct OverpassCenter: Decodable {
        let lat: Double
        let lon: Double
    }

    var coordinate: CLLocationCoordinate2D? {
        if let lat, let lon {
            return CLLocationCoordinate2D(latitude: lat, longitude: lon)
        }
        if let c = center {
            return CLLocationCoordinate2D(latitude: c.lat, longitude: c.lon)
        }
        return nil
    }
}

private extension PlaceResult {
    init?(from element: OverpassElement, userLocation: CLLocation) {
        guard let coord = element.coordinate else { return nil }
        let tags = element.tags ?? [:]

        guard let name = tags["name"], !name.isEmpty else { return nil }

        self.id = "\(element.type)_\(element.id)"
        self.name = name
        self.coordinate = coord

        // Build address from available tags
        var addressParts: [String] = []
        if let housenumber = tags["addr:housenumber"], let street = tags["addr:street"] {
            addressParts.append("\(housenumber) \(street)")
        } else if let street = tags["addr:street"] {
            addressParts.append(street)
        }
        if let city = tags["addr:city"] { addressParts.append(city) }
        self.address = addressParts.isEmpty ? "Address unavailable" : addressParts.joined(separator: ", ")

        self.phone = tags["phone"] ?? tags["contact:phone"]
        self.website = tags["website"] ?? tags["contact:website"]
        self.openingHours = tags["opening_hours"]
        self.cuisine = tags["cuisine"] ?? tags["amenity"]
        self.hasWifi = tags["internet_access"].map { $0 == "wlan" || $0 == "yes" }
        self.hasOutdoorSeating = tags["outdoor_seating"].map { $0 == "yes" }
        self.hasParking = tags["parking"].map { $0 != "no" } ?? (tags["amenity:parking"] != nil)
        self.wheelchairAccessible = tags["wheelchair"].map { $0 == "yes" || $0 == "limited" }
        self.servesFood = tags["food"].map { $0 == "yes" } ?? (tags["cuisine"] != nil)

        let spotLocation = CLLocation(latitude: coord.latitude, longitude: coord.longitude)
        self.distanceMeters = userLocation.distance(from: spotLocation)
    }
}

enum OverpassError: LocalizedError {
    case serverError
    var errorDescription: String? { "Could not reach OpenStreetMap. Check your connection." }
}
