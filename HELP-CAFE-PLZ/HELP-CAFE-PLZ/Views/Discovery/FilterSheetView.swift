import SwiftUI

struct FilterSheetView: View {
    @Binding var filters: FilterPreferences
    var onApply: () async -> Void
    var onReset: () async -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var draft: FilterPreferences

    init(filters: Binding<FilterPreferences>, onApply: @escaping () async -> Void, onReset: @escaping () async -> Void) {
        self._filters = filters
        self.onApply = onApply
        self.onReset = onReset
        self._draft = State(initialValue: filters.wrappedValue)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.cream.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 22) {

                        // Header doodle art
                        HStack {
                            DoodleDecoration(type: .coffee, size: 28, color: AppTheme.mediumBrown.opacity(0.5))
                            DoodleDecoration(type: .sparkle, size: 20, color: AppTheme.warmYellow.opacity(0.7))
                            Spacer()
                            DoodleDecoration(type: .star, size: 18, color: AppTheme.dustyPink.opacity(0.6))
                            DoodleDecoration(type: .heart, size: 20, color: AppTheme.dustyPink.opacity(0.5))
                        }
                        .padding(.horizontal)

                        // Transport mode
                        FilterSection(title: "How are you getting there?", icon: "figure.walk") {
                            HStack(spacing: 10) {
                                ForEach(TransportMode.allCases) { mode in
                                    ModeButton(
                                        mode: mode,
                                        isSelected: draft.transportMode == mode,
                                        action: {
                                            draft.transportMode = mode
                                            draft.radiusMeters = mode.defaultRadius
                                        }
                                    )
                                }
                            }
                        }

                        // Distance slider
                        FilterSection(title: "Search radius", icon: "circle.dashed") {
                            VStack(spacing: 8) {
                                HStack {
                                    Text("Within")
                                        .font(AppTheme.body())
                                        .foregroundStyle(AppTheme.mediumBrown)
                                    Spacer()
                                    Text(formatRadius(draft.radiusMeters))
                                        .font(AppTheme.headline())
                                        .foregroundStyle(AppTheme.coffeeBrown)
                                }
                                Slider(
                                    value: $draft.radiusMeters,
                                    in: 200...8000,
                                    step: 200
                                )
                                .tint(AppTheme.coffeeBrown)
                            }
                        }

                        // Drink types
                        FilterSection(title: "Drink vibe", icon: "cup.and.saucer.fill") {
                            FlowLayout(spacing: 8) {
                                ForEach(DrinkType.allCases) { drink in
                                    DrinkTypeChip(
                                        drink: drink,
                                        isSelected: draft.selectedDrinkTypes.contains(drink),
                                        action: {
                                            if draft.selectedDrinkTypes.contains(drink) {
                                                draft.selectedDrinkTypes.remove(drink)
                                            } else {
                                                draft.selectedDrinkTypes.insert(drink)
                                            }
                                        }
                                    )
                                }
                            }
                        }

                        // Amenities
                        FilterSection(title: "Must have", icon: "checklist") {
                            VStack(spacing: 0) {
                                ToggleRow(label: "WiFi", icon: "wifi", color: AppTheme.skyBlue, isOn: $draft.requiresWifi)
                                ToggleRow(label: "Parking", icon: "car.fill", color: AppTheme.lavender, isOn: $draft.requiresParking)
                                ToggleRow(label: "Outdoor seating", icon: "sun.max.fill", color: AppTheme.warmYellow, isOn: $draft.requiresOutdoorSeating)
                                ToggleRow(label: "Wheelchair accessible", icon: "figure.roll", color: AppTheme.sageGreen, isOn: $draft.requiresWheelchairAccess)
                                ToggleRow(label: "Food available", icon: "fork.knife", color: AppTheme.peach, isOn: $draft.requiresFood)
                            }
                        }

                        // Sort
                        FilterSection(title: "Sort by", icon: "arrow.up.arrow.down") {
                            VStack(spacing: 6) {
                                ForEach(SortOrder.allCases) { order in
                                    SortOptionRow(
                                        order: order,
                                        isSelected: draft.sortOrder == order,
                                        action: { draft.sortOrder = order }
                                    )
                                }
                            }
                        }

                        // Buttons
                        VStack(spacing: 10) {
                            Button("Show spots") {
                                filters = draft
                                dismiss()
                                Task { await onApply() }
                            }
                            .buttonStyle(DoodleButtonStyle(isFullWidth: true))

                            Button("Reset filters") {
                                draft.reset()
                                filters = draft
                                dismiss()
                                Task { await onReset() }
                            }
                            .buttonStyle(DoodleOutlineButtonStyle(color: AppTheme.mediumBrown, isFullWidth: true))
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 16)
                    }
                    .padding(.top, 16)
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .font(AppTheme.body())
                        .foregroundStyle(AppTheme.coffeeBrown)
                }
            }
        }
        .presentationDetents([.large])
        .presentationCornerRadius(AppTheme.sheetRadius)
        .presentationBackground(AppTheme.cream)
    }

    private func formatRadius(_ meters: Double) -> String {
        meters < 1000 ? "\(Int(meters))m" : String(format: "%.1fkm", meters / 1000)
    }
}

// MARK: - Filter Section
private struct FilterSection<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: icon)
                .font(AppTheme.headline())
                .foregroundStyle(AppTheme.darkBrown)

            content
        }
        .padding(16)
        .doodleCard(padding: 0)
        .padding(.horizontal)
    }
}

// MARK: - Mode Button
private struct ModeButton: View {
    let mode: TransportMode
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 5) {
                Image(systemName: mode.icon)
                    .font(.system(size: 18))
                Text(mode.rawValue)
                    .font(AppTheme.caption(11))
            }
            .foregroundStyle(isSelected ? AppTheme.warmWhite : AppTheme.mediumBrown)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(isSelected ? AppTheme.coffeeBrown : AppTheme.cream)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(
                        style: StrokeStyle(lineWidth: 1.5, dash: [6, 3])
                    )
                    .foregroundStyle(isSelected ? AppTheme.coffeeBrown : AppTheme.border)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Drink Type Chip
private struct DrinkTypeChip: View {
    let drink: DrinkType
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: drink.icon)
                    .font(.system(size: 12))
                Text(drink.rawValue)
                    .font(AppTheme.caption(13))
            }
            .foregroundStyle(isSelected ? AppTheme.warmWhite : AppTheme.darkBrown)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(isSelected ? AppTheme.coffeeBrown : AppTheme.cream)
            .clipShape(Capsule())
            .overlay {
                Capsule()
                    .strokeBorder(
                        style: StrokeStyle(lineWidth: 1.2, dash: [5, 3])
                    )
                    .foregroundStyle(AppTheme.mediumBrown.opacity(0.4))
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Toggle Row
private struct ToggleRow: View {
    let label: String
    let icon: String
    let color: Color
    @Binding var isOn: Bool

    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundStyle(color)
                .frame(width: 22)
            Text(label)
                .font(AppTheme.body())
                .foregroundStyle(AppTheme.darkBrown)
            Spacer()
            Toggle("", isOn: $isOn)
                .tint(AppTheme.coffeeBrown)
                .labelsHidden()
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 4)
        Divider().overlay(AppTheme.border.opacity(0.5))
    }
}

// MARK: - Sort Option Row
private struct SortOptionRow: View {
    let order: SortOrder
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(order.rawValue)
                    .font(AppTheme.body())
                    .foregroundStyle(AppTheme.darkBrown)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(AppTheme.coffeeBrown)
                } else {
                    Image(systemName: "circle")
                        .foregroundStyle(AppTheme.border)
                }
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 4)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Simple Flow Layout
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                y += rowHeight + spacing
                x = 0
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        y += rowHeight
        return CGSize(width: maxWidth, height: y)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX && x > bounds.minX {
                y += rowHeight + spacing
                x = bounds.minX
                rowHeight = 0
            }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
