import Foundation
import CoreLocation
import Observation
import SwiftData

@MainActor
@Observable
final class DiscoveryViewModel {
    var shops: [CoffeeShopModel] = []
    var isLoading = false
    var errorMessage: String?
    var filters = FilterPreferences()
    var selectedShop: CoffeeShopModel?
    var showFilters = false
    var searchText = ""
    var selectedState: String? = nil
    var selectedCity: String? = nil

    private let overpassService = OverpassService()
    let locationService = LocationService()

    // MARK: - Fetch

    func fetchShops() async {
        isLoading = true
        errorMessage = nil

        do {
            let location = try await locationService.fetchLocation()
            // Update this to fetch CoffeeShopModel from OverpassService
            // shops = try await overpassService.searchNearbyShops(location: location, filters: filters)
            // For now, use mock data for UI iteration
            loadMockData()
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    // MARK: - Mock Data (for UI iteration)
    func loadMockData() {
        let shop1 = CoffeeShopModel(shopID: "1", name: "Retro Beans", address: "123 Brew St", latitude: 0, longitude: 0)
        let shop2 = CoffeeShopModel(shopID: "2", name: "Cafe Modern", address: "456 Roast Ave", latitude: 0, longitude: 0)
        shops = [shop1, shop2]
    }

    // MARK: - Filtered + searched results

    var displayedShops: [CoffeeShopModel] {
        var base = shops
        // State filter
        if let state = selectedState, !state.isEmpty {
            base = base.filter { $0.state?.caseInsensitiveCompare(state) == .orderedSame }
        }
        // City filter
        if let city = selectedCity, !city.isEmpty {
            base = base.filter { $0.city?.caseInsensitiveCompare(city) == .orderedSame }
        }
        // Example filter: WiFi
        if filters.requiresWifi {
            base = base.filter { $0.hasWifi == true }
        }
        // Add more filter logic as needed
        // ...
        if searchText.isEmpty { return base }
        return base.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.address.localizedCaseInsensitiveContains(searchText) ||
            ($0.specialty?.localizedCaseInsensitiveContains(searchText) ?? false)
        }
    }

    // MARK: - Apply filters and re-fetch

    func applyFilters(_ newFilters: FilterPreferences) async {
        filters = newFilters
        await fetchShops()
    }

    func resetFilters() async {
        filters.reset()
        await fetchShops()
    }
}
