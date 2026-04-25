import SwiftUI

struct SpotCardView: View {
    let shop: CoffeeShopResult
    var userNoteCount: Int = 0
    var avgDrinkRating: Double? = nil
    var isFavorited: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Placeholder image or icon (replace with real image in future)
            HStack {
                Spacer()
                Image(systemName: "cup.and.saucer.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 48, height: 48)
                    .foregroundStyle(AppTheme.coffeeBrown.opacity(0.7))
                    .accessibilityHidden(true)
                Spacer()
            }
            .padding(.top, 8)

            // Header row
            HStack(alignment: .top, spacing: 0) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(shop.name)
                        .font(AppTheme.headline())
                        .foregroundStyle(AppTheme.primaryText)
                        .lineLimit(2)
                        .accessibilityLabel("Shop name: \(shop.name)")

                    if !shop.address.isEmpty {
                        Text(shop.address)
                            .font(AppTheme.caption(12))
                            .foregroundStyle(AppTheme.secondaryText)
                            .lineLimit(1)
                            .accessibilityLabel("Address: \(shop.address)")
                    }
                }

                Spacer()

                // Favorite indicator
                if isFavorited {
                    Image(systemName: "bookmark.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(AppTheme.dustyPink)
                        .accessibilityLabel("Favorited")
                }
            }

            // Distance + amenity pills
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    if let dist = shop.distanceMeters {
                        AmenityPill(
                            icon: "mappin.circle.fill",
                            text: formatDistance(dist),
                            color: AppTheme.sageGreen
                        )
                    }

                    if shop.hasWifi == true {
                        AmenityPill(icon: "wifi", text: "WiFi", color: AppTheme.skyBlue)
                    }
                    if shop.hasParking == true {
                        AmenityPill(icon: "car.fill", text: "Parking", color: AppTheme.lavender)
                    }
                    if shop.hasOutdoorSeating == true {
                        AmenityPill(icon: "sun.max.fill", text: "Outdoor", color: AppTheme.warmYellow)
                    }
                    if shop.servesFood == true {
                        AmenityPill(icon: "fork.knife", text: "Food", color: AppTheme.peach)
                    }
                    if let specialty = shop.specialty, !specialty.isEmpty {
                        AmenityPill(icon: "cup.and.saucer.fill", text: specialty, color: AppTheme.coffeeBrown)
                    }
                }
                .padding(.horizontal, 2)
            }

            // Personal note stats (if user has visited)
            if userNoteCount > 0 {
                Divider()
                    .overlay(AppTheme.border)

                HStack(spacing: 12) {
                    Label("\(userNoteCount) note\(userNoteCount == 1 ? "" : "s")", systemImage: "note.text")
                        .font(AppTheme.caption(12))
                        .foregroundStyle(AppTheme.accent)
                        .accessibilityLabel("\(userNoteCount) notes")

                    if let rating = avgDrinkRating {
                        Label(String(format: "%.1f/10 drink", rating), systemImage: "star.fill")
                            .font(AppTheme.caption(12))
                            .foregroundStyle(AppTheme.warmYellow)
                            .accessibilityLabel("Average drink rating: \(rating) out of 10")
                    }
                }
            }

            // MARK: - Figma customization area
            // When ready, replace the above layout with your Figma-inspired design here.
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 8)
        .doodleCard()
    }

    private func formatDistance(_ meters: Double) -> String {
        if meters < 1000 {
            return "\(Int(meters))m"
        } else {
            return String(format: "%.1fkm", meters / 1000)
        }
    }
}

// MARK: - Amenity Pill
struct AmenityPill: View {
    let icon: String
    let text: String
    var color: Color = AppTheme.sageGreen

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 10, weight: .semibold))
            Text(text)
                .font(AppTheme.caption(11))
        }
        .foregroundStyle(AppTheme.darkBrown)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.opacity(0.22))
        .clipShape(Capsule())
        .overlay {
            Capsule()
                .strokeBorder(color.opacity(0.5), lineWidth: 0.8)
        }
    }
}
