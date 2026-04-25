import SwiftUI
import SwiftData

struct SavedSpotsView: View {
    @Query(filter: #Predicate<StudySpotModel> { $0.isFavorited })
    private var savedSpots: [StudySpotModel]

    @Environment(\.modelContext) private var context

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.cream.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 8) {
                            DoodleDecoration(type: .star, size: 22, color: AppTheme.warmYellow.opacity(0.8))
                            Text("Saved")
                                .font(AppTheme.largeTitle(26))
                                .foregroundStyle(AppTheme.darkBrown)
                        }
                        Text("Your favorite spots")
                            .font(AppTheme.body(13))
                            .foregroundStyle(AppTheme.mediumBrown)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 16)

                    if savedSpots.isEmpty {
                        emptyState
                    } else {
                        spotsList
                    }
                }
            }
        }
    }

    // MARK: - Spots List
    private var spotsList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                HStack {
                    Text("\(savedSpots.count) saved spot\(savedSpots.count == 1 ? "" : "s")")
                        .font(AppTheme.caption(12))
                        .foregroundStyle(AppTheme.mediumBrown)
                    Spacer()
                    DoodleDecoration(type: .heart, size: 16, color: AppTheme.dustyPink.opacity(0.6))
                }
                .padding(.horizontal, 20)

                ForEach(savedSpots) { spot in
                    SavedSpotCard(spot: spot, context: context)
                        .padding(.horizontal, 20)
                }

                Spacer(minLength: 100)
            }
            .padding(.top, 4)
        }
    }

    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: 20) {
            DoodleEmptyState(
                icon: "bookmark",
                title: "Nothing saved yet",
                message: "Tap the bookmark on any spot\nto save it here for later"
            )
            .padding(.top, 40)

            HStack(spacing: 24) {
                DoodleDecoration(type: .star, size: 28, color: AppTheme.warmYellow.opacity(0.35))
                DoodleDecoration(type: .coffee, size: 32, color: AppTheme.mediumBrown.opacity(0.25))
                DoodleDecoration(type: .sparkle, size: 24, color: AppTheme.lavender.opacity(0.4))
            }
        }
    }
}

// MARK: - Saved Spot Card
private struct SavedSpotCard: View {
    let spot: StudySpotModel
    let context: ModelContext

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(spot.name)
                        .font(AppTheme.headline())
                        .foregroundStyle(AppTheme.darkBrown)
                    Text(spot.address)
                        .font(AppTheme.caption(12))
                        .foregroundStyle(AppTheme.mediumBrown)
                        .lineLimit(1)
                }
                Spacer()

                // Unsave button
                Button {
                    withAnimation {
                        let repo = NotesRepository(context: context)
                        repo.toggleFavorite(spot)
                    }
                } label: {
                    Image(systemName: "bookmark.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(AppTheme.dustyPink)
                }
            }

            // Amenity pills
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    if spot.hasWifi == true { AmenityPill(icon: "wifi", text: "WiFi", color: AppTheme.skyBlue) }
                    if spot.hasParking == true { AmenityPill(icon: "car.fill", text: "Parking", color: AppTheme.lavender) }
                    if spot.hasOutdoorSeating == true { AmenityPill(icon: "sun.max.fill", text: "Outdoor", color: AppTheme.warmYellow) }
                    if spot.wheelchairAccessible == true { AmenityPill(icon: "figure.roll", text: "Accessible", color: AppTheme.sageGreen) }
                }
            }

            // Notes summary
            if !spot.notes.isEmpty {
                Divider().overlay(AppTheme.border.opacity(0.5))

                HStack(spacing: 12) {
                    Label("\(spot.notes.count) note\(spot.notes.count == 1 ? "" : "s")", systemImage: "note.text")
                        .font(AppTheme.caption(12))
                        .foregroundStyle(AppTheme.coffeeBrown)

                    if let rating = spot.averageDrinkRating {
                        Label(String(format: "%.1f/10 drink", rating), systemImage: "star.fill")
                            .font(AppTheme.caption(12))
                            .foregroundStyle(AppTheme.warmYellow)
                    }
                }

                // All tags across notes
                if !spot.allTags.isEmpty {
                    FlowLayout(spacing: 6) {
                        ForEach(spot.allTags.prefix(4), id: \.self) { tag in
                            TagChip(text: tag)
                        }
                    }
                }
            }

            // Saved date
            HStack {
                Spacer()
                Text("Saved \(spot.dateFirstSaved, style: .date)")
                    .font(AppTheme.caption(10))
                    .foregroundStyle(AppTheme.mediumBrown.opacity(0.6))
            }
        }
        .doodleCard()
    }
}
