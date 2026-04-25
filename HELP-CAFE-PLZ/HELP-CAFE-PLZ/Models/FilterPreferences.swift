import Foundation

struct FilterPreferences {
    var transportMode: TransportMode = .walking
    var radiusMeters: Double = 1000
    var requiresWifi: Bool = false
    var requiresParking: Bool = false
    var requiresOutdoorSeating: Bool = false
    var requiresWheelchairAccess: Bool = false
    var requiresFood: Bool = false
    var selectedDrinkTypes: Set<DrinkType> = []
    var selectedSpecialties: Set<String> = [] // e.g. "3rd wave", "roastery"
    var sortOrder: SortOrder = .distance

    var isFiltered: Bool {
        requiresWifi || requiresParking || requiresOutdoorSeating ||
        requiresWheelchairAccess || requiresFood || !selectedDrinkTypes.isEmpty || !selectedSpecialties.isEmpty
    }

    mutating func reset() {
        transportMode = .walking
        radiusMeters = 1000
        requiresWifi = false
        requiresParking = false
        requiresOutdoorSeating = false
        requiresWheelchairAccess = false
        requiresFood = false
        selectedDrinkTypes = []
        selectedSpecialties = []
        sortOrder = .distance
    }
}

enum TransportMode: String, CaseIterable, Identifiable {
    case walking = "Walking"
    case biking  = "Biking"
    case driving = "Driving"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .walking: return "figure.walk"
        case .biking:  return "bicycle"
        case .driving: return "car.fill"
        }
    }

    /// Default radius in metres for each mode
    var defaultRadius: Double {
        switch self {
        case .walking: return 800
        case .biking:  return 2500
        case .driving: return 6000
        }
    }
}

enum DrinkType: String, CaseIterable, Identifiable {
    case coffee  = "Coffee"
    case tea     = "Tea"
    case matcha  = "Matcha"
    case chai    = "Chai"
    case juice   = "Juice"
    case smoothie = "Smoothie"

    var id: String { rawValue }
    var icon: String {
        switch self {
        case .coffee:   return "cup.and.saucer.fill"
        case .tea:      return "leaf.fill"
        case .matcha:   return "leaf"
        case .chai:     return "flame.fill"
        case .juice:    return "drop.fill"
        case .smoothie: return "bubbles.and.sparkles.fill"
        }
    }
}

enum SortOrder: String, CaseIterable, Identifiable {
    case distance   = "Nearest first"
    case rating     = "Highest rated"
    case mostNoted  = "Most visited by me"

    var id: String { rawValue }
}
