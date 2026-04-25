import SwiftUI
import MapKit
import SwiftData

struct DiscoveryView: View {
    @State private var viewModel = DiscoveryViewModel()
    @State private var showMap = false
    @Environment(\.modelContext) private var context
    @Query private var savedShops: [CoffeeShopModel]

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    headerView
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        .padding(.bottom, 12)

                    // Search + filter bar
                    searchFilterBar
                        .padding(.horizontal, 20)
                        .padding(.bottom, 12)

                    // Map / List toggle
                    if showMap {
                        MapView(spots: viewModel.displayedShops, savedSpots: savedShops)
                    } else {
                        listView
                    }
                }
            }
            .task { await viewModel.fetchShops() }
            .sheet(isPresented: $viewModel.showFilters) {
                FilterSheetView(
                    filters: $viewModel.filters,
                    onApply: { await viewModel.applyFilters(viewModel.filters) },
                    onReset: { await viewModel.resetFilters() }
                )
            }
        }
    }

    // MARK: - Header
    private var headerView: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    DoodleDecoration(type: .coffee, size: 22, color: AppTheme.coffeeBrown.opacity(0.6))
                    Text("Coffee Finder")
                        .font(AppTheme.largeTitle(26))
                        .foregroundStyle(AppTheme.primaryText)
                }
                Text("Discover the best cafes and coffee shops")
                    .font(AppTheme.body(13))
                    .foregroundStyle(AppTheme.secondaryText)
            }
            Spacer()

            // Map/List toggle
            Button {
                withAnimation(.spring(response: 0.3)) { showMap.toggle() }
            } label: {
                Image(systemName: showMap ? "list.bullet" : "map.fill")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(AppTheme.accent)
                    .padding(10)
                    .background(AppTheme.cardBg)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6, 3]))
                            .foregroundStyle(AppTheme.border)
                    }
                    .shadow(color: AppTheme.primaryText.opacity(0.08), radius: 4, x: 1, y: 2)
            }
        }
    }

    // MARK: - Search + Filter
    private var searchFilterBar: some View {
        HStack(spacing: 10) {
            DoodleTextField(placeholder: "Search coffee shops, cafes...", text: $viewModel.searchText, icon: "magnifyingglass")
                .frame(maxWidth: .infinity)

            Button {
                viewModel.showFilters = true
            } label: {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(AppTheme.accent)
                        .padding(13)
                        .background(viewModel.filters.isFiltered ? AppTheme.accent.opacity(0.12) : AppTheme.cardBg)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6, 3]))
                                .foregroundStyle(viewModel.filters.isFiltered ? AppTheme.accent : AppTheme.border)
                        }

                    if viewModel.filters.isFiltered {
                        Circle()
                            .fill(AppTheme.dustyPink)
                            .frame(width: 9, height: 9)
                            .offset(x: 2, y: -2)
                    }
                }
            }
        }
    }

    // MARK: - List View
    private var listView: some View {
        Group {
            if viewModel.isLoading {
                // MARK: - List View
                private var listView: some View {
                    Group {
                        if viewModel.isLoading {
                            loadingView
                        } else if let error = viewModel.errorMessage {
                            errorView(error)
                        } else if viewModel.displayedShops.isEmpty {
                            DoodleEmptyState(
                                icon: "cup.and.saucer.fill",
                                title: "No coffee shops found",
                                message: "Try expanding your search radius or adjusting filters"
                            )
                            .padding(.top, 40)
                        } else {
                            ScrollView {
                                LazyVStack(spacing: 12) {
                                    // Results count
                                    HStack {
                                        Text("\(viewModel.displayedShops.count) shops nearby")
                                            .font(AppTheme.caption(12))
                                            .foregroundStyle(AppTheme.secondaryText)
                                        Spacer()
                                        DoodleDecoration(type: .sparkle, size: 16, color: AppTheme.warmYellow.opacity(0.7))
                                    }
                                    .padding(.horizontal, 20)

                                    ForEach(viewModel.displayedShops) { shop in
                                        NavigationLink {
                                            SpotDetailView(spot: shop)
                                        } label: {
                                            let saved = savedShops.first { $0.shopID == shop.shopID }
                                            SpotCardView(
                                                shop: shop,
                                                userNoteCount: saved?.notes.count ?? 0,
                                                isFavorited: saved != nil
                                            )
                                        }
                                    }
                                }
                                .padding(.top, 8)
                            }
                        }
                    }
                }
    }

    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: 20) {
            DoodleDecoration(type: .coffee, size: 48, color: AppTheme.mediumBrown.opacity(0.4))
                .padding(.top, 60)
            Text("Finding your spots...")
                .font(AppTheme.headline())
                .foregroundStyle(AppTheme.mediumBrown)
            LoadingDots()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Error View
    private func errorView(_ message: String) -> some View {
        VStack(spacing: 16) {
            DoodleEmptyState(
                icon: "wifi.slash",
                title: "Couldn't load spots",
                message: message
            )
            Button("Try again") {
                Task { await viewModel.fetchSpots() }
            }
            .buttonStyle(DoodleButtonStyle())
        }
        .padding(.top, 40)
    }
}

// MARK: - Map View
private struct MapView: View {
    let spots: [PlaceResult]
    let savedSpots: [StudySpotModel]

    @State private var selectedSpot: PlaceResult?
    @State private var cameraPosition: MapCameraPosition = .automatic

    var body: some View {
        Map(position: $cameraPosition) {
            ForEach(spots) { spot in
                Annotation(spot.name, coordinate: spot.coordinate) {
                    let isSaved = savedSpots.contains { $0.placeID == spot.id }
                    MapPin(isSaved: isSaved) {
                        selectedSpot = spot
                    }
                }
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .overlay(alignment: .bottom) {
            if let selected = selectedSpot {
                NavigationLink {
                    SpotDetailView(spot: selected)
                } label: {
                    let saved = savedSpots.first { $0.placeID == selected.id }
                    SpotCardView(
                        spot: selected,
                        userNoteCount: saved?.notes.count ?? 0,
                        avgDrinkRating: saved?.averageDrinkRating,
                        isFavorited: saved?.isFavorited ?? false
                    )
                    .padding(.horizontal, 20)
                    .padding(.bottom, 90)
                }
                .buttonStyle(.plain)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.3), value: selectedSpot?.id)
    }
}

private struct MapPin: View {
    let isSaved: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            ZStack {
                Circle()
                    .fill(isSaved ? AppTheme.dustyPink : AppTheme.coffeeBrown)
                    .frame(width: 36, height: 36)
                    .shadow(color: AppTheme.darkBrown.opacity(0.3), radius: 4, x: 0, y: 2)
                Image(systemName: "cup.and.saucer.fill")
                    .font(.system(size: 15))
                    .foregroundStyle(AppTheme.warmWhite)
            }
        }
        .buttonStyle(.plain)
    }
}
