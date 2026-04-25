import SwiftUI
import MapKit
import SwiftData

struct SpotDetailView: View {
    let spot: PlaceResult
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var showNoteEditor = false
    @State private var spotModel: StudySpotModel?

    @Query private var allSpots: [StudySpotModel]

    var body: some View {
        ZStack {
            AppTheme.cream.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 0) {
                    // Map snapshot header
                    MapSnapshotHeader(coordinate: spot.coordinate, name: spot.name)

                    VStack(alignment: .leading, spacing: 20) {

                        // Title + favorite
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(spot.name)
                                    .font(AppTheme.largeTitle(24))
                                    .foregroundStyle(AppTheme.darkBrown)
                                Text(spot.address)
                                    .font(AppTheme.body(14))
                                    .foregroundStyle(AppTheme.mediumBrown)
                            }
                            Spacer()
                            FavoriteButton(spotModel: spotModel, spot: spot, context: context, onToggle: { loadSpotModel() })
                        }

                        // Amenity pills row
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                if let dist = spot.distanceMeters {
                                    AmenityPill(icon: "mappin.circle.fill", text: formatDistance(dist), color: AppTheme.sageGreen)
                                }
                                if spot.hasWifi == true { AmenityPill(icon: "wifi", text: "WiFi", color: AppTheme.skyBlue) }
                                if spot.hasParking == true { AmenityPill(icon: "car.fill", text: "Parking", color: AppTheme.lavender) }
                                if spot.hasOutdoorSeating == true { AmenityPill(icon: "sun.max.fill", text: "Outdoor", color: AppTheme.warmYellow) }
                                if spot.wheelchairAccessible == true { AmenityPill(icon: "figure.roll", text: "Accessible", color: AppTheme.sageGreen) }
                                if spot.servesFood == true { AmenityPill(icon: "fork.knife", text: "Food", color: AppTheme.peach) }
                            }
                        }

                        // Hours / contact
                        if let hours = spot.openingHours {
                            InfoRow(icon: "clock.fill", text: hours, color: AppTheme.warmYellow)
                        }
                        if let phone = spot.phone {
                            InfoRow(icon: "phone.fill", text: phone, color: AppTheme.sageGreen)
                        }
                        if let website = spot.website {
                            InfoRow(icon: "globe", text: website, color: AppTheme.skyBlue)
                        }

                        // Personal notes section
                        if let model = spotModel, !model.notes.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    DoodleSectionHeader(title: "My Notes")
                                    Spacer()
                                    // Overall ratings
                                    if let avgDrink = model.averageDrinkRating {
                                        RatingPill(rating: Int(avgDrink.rounded()), label: "drink avg", color: AppTheme.warmYellow)
                                    }
                                }

                                ForEach(model.notes.sorted { $0.dateVisited > $1.dateVisited }) { note in
                                    NoteCardView(note: note, context: context)
                                }
                            }
                        } else {
                            // Prompt to add first note
                            VStack(spacing: 8) {
                                DoodleDecoration(type: .coffee, size: 36, color: AppTheme.mediumBrown.opacity(0.3))
                                Text("No notes yet")
                                    .font(AppTheme.headline(15))
                                    .foregroundStyle(AppTheme.mediumBrown)
                                Text("Write about your experience here!")
                                    .font(AppTheme.body(13))
                                    .foregroundStyle(AppTheme.mediumBrown.opacity(0.7))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(24)
                            .doodleCard()
                        }

                        // Add note button
                        Button {
                            showNoteEditor = true
                        } label: {
                            Label("Write a note", systemImage: "plus.circle.fill")
                        }
                        .buttonStyle(DoodleButtonStyle(color: AppTheme.sageGreen, isFullWidth: true))

                        Spacer(minLength: 80)
                    }
                    .padding(20)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { loadSpotModel() }
        .sheet(isPresented: $showNoteEditor) {
            NoteEditorView(spot: spot, context: context) {
                loadSpotModel()
            }
        }
    }

    private func loadSpotModel() {
        spotModel = allSpots.first { $0.placeID == spot.id }
    }

    private func formatDistance(_ meters: Double) -> String {
        meters < 1000 ? "\(Int(meters))m" : String(format: "%.1fkm", meters / 1000)
    }
}

// MARK: - Map Snapshot Header
private struct MapSnapshotHeader: View {
    let coordinate: CLLocationCoordinate2D
    let name: String

    var body: some View {
        Map(initialPosition: .region(MKCoordinateRegion(
            center: coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.007, longitudeDelta: 0.007)
        ))) {
            Annotation(name, coordinate: coordinate) {
                ZStack {
                    Circle()
                        .fill(AppTheme.coffeeBrown)
                        .frame(width: 32, height: 32)
                    Image(systemName: "cup.and.saucer.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(AppTheme.warmWhite)
                }
            }
        }
        .frame(height: 200)
        .disabled(true)
    }
}

// MARK: - Favorite Button
private struct FavoriteButton: View {
    let spotModel: StudySpotModel?
    let spot: PlaceResult
    let context: ModelContext
    let onToggle: () -> Void

    private var isFav: Bool { spotModel?.isFavorited ?? false }

    var body: some View {
        Button {
            let repo = NotesRepository(context: context)
            let model = repo.fetchOrCreate(from: spot)
            repo.toggleFavorite(model)
            onToggle()
        } label: {
            Image(systemName: isFav ? "bookmark.fill" : "bookmark")
                .font(.system(size: 22))
                .foregroundStyle(isFav ? AppTheme.dustyPink : AppTheme.mediumBrown)
                .padding(10)
                .background(AppTheme.warmWhite)
                .clipShape(Circle())
                .shadow(color: AppTheme.darkBrown.opacity(0.1), radius: 4, x: 0, y: 2)
        }
    }
}

// MARK: - Info Row
private struct InfoRow: View {
    let icon: String
    let text: String
    let color: Color

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundStyle(color)
                .frame(width: 20)
            Text(text)
                .font(AppTheme.body(14))
                .foregroundStyle(AppTheme.darkBrown)
                .lineLimit(2)
        }
    }
}

// MARK: - Note Card
private struct NoteCardView: View {
    let note: PersonalNote
    let context: ModelContext

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Date + drink ordered
            HStack {
                Text(note.dateVisited, style: .date)
                    .font(AppTheme.caption(11))
                    .foregroundStyle(AppTheme.mediumBrown)
                Spacer()
                if let drink = note.specificDrinkOrdered {
                    TagChip(text: drink, color: AppTheme.dustyPink)
                }
            }

            // Note text
            Text(note.noteText)
                .font(AppTheme.body(14))
                .foregroundStyle(AppTheme.darkBrown)

            // Ratings
            HStack(spacing: 8) {
                if let dr = note.drinkRating {
                    RatingPill(rating: dr, label: "drink", color: AppTheme.warmYellow)
                }
                if let ar = note.ambianceRating {
                    RatingPill(rating: ar, label: "vibe", color: AppTheme.sageGreen)
                }
            }

            // Tags
            if !note.tags.isEmpty {
                FlowLayout(spacing: 6) {
                    ForEach(note.tags, id: \.self) { tag in
                        TagChip(text: tag)
                    }
                }
            }
        }
        .doodleCard()
    }
}
