import SwiftUI
import SwiftData

struct NoteEditorView: View {
    let spot: PlaceResult
    let context: ModelContext
    var onSave: (() -> Void)? = nil

    @State private var vm = NoteEditorViewModel()
    @Environment(\.dismiss) private var dismiss
    @FocusState private var focusedField: Field?

    enum Field { case noteText, drinkOrdered, tagInput }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.cream.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {

                        // Spot header card
                        spotHeaderCard

                        // Main note text
                        noteTextSection

                        // Drink ordered
                        drinkOrderedSection

                        // Drink rating
                        ratingSection(
                            title: "Drink rating",
                            icon: "cup.and.saucer.fill",
                            isEnabled: $vm.isDrinkRatingEnabled,
                            rating: $vm.drinkRating,
                            color: AppTheme.warmYellow,
                            enableLabel: "Rate the drink"
                        )

                        // Ambiance rating
                        ratingSection(
                            title: "Study vibe",
                            icon: "speaker.wave.2.fill",
                            isEnabled: $vm.isAmbianceRatingEnabled,
                            rating: $vm.ambianceRating,
                            color: AppTheme.sageGreen,
                            enableLabel: "Rate the vibe"
                        )

                        // Tags
                        tagsSection

                        // Date visited
                        dateSection

                        Spacer(minLength: 80)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("New Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .font(AppTheme.body())
                        .foregroundStyle(AppTheme.mediumBrown)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveNote() }
                        .font(AppTheme.headline())
                        .foregroundStyle(vm.isValid ? AppTheme.coffeeBrown : AppTheme.mediumBrown)
                        .disabled(!vm.isValid)
                }
            }
        }
        .presentationDetents([.large])
        .presentationCornerRadius(AppTheme.sheetRadius)
    }

    // MARK: - Spot Header
    private var spotHeaderCard: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(AppTheme.dustyPink.opacity(0.2))
                    .frame(width: 44, height: 44)
                Image(systemName: "mappin.circle.fill")
                    .font(.system(size: 22))
                    .foregroundStyle(AppTheme.dustyPink)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(spot.name)
                    .font(AppTheme.headline())
                    .foregroundStyle(AppTheme.darkBrown)
                Text(spot.address)
                    .font(AppTheme.caption(12))
                    .foregroundStyle(AppTheme.mediumBrown)
                    .lineLimit(1)
            }
            Spacer()
        }
        .doodleCard()
    }

    // MARK: - Note Text
    private var noteTextSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Your note", systemImage: "pencil.line")
                .font(AppTheme.headline())
                .foregroundStyle(AppTheme.darkBrown)

            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: AppTheme.cardRadius, style: .continuous)
                    .fill(AppTheme.warmWhite)
                    .overlay {
                        RoundedRectangle(cornerRadius: AppTheme.cardRadius, style: .continuous)
                            .strokeBorder(
                                style: StrokeStyle(lineWidth: AppTheme.doodleLineWidth, dash: AppTheme.doodleDash)
                            )
                            .foregroundStyle(AppTheme.border)
                    }
                    .shadow(color: AppTheme.cardShadow.color, radius: AppTheme.cardShadow.radius, x: AppTheme.cardShadow.x, y: AppTheme.cardShadow.y)

                TextEditor(text: $vm.noteText)
                    .font(AppTheme.body())
                    .foregroundStyle(AppTheme.darkBrown)
                    .frame(minHeight: 120)
                    .padding(14)
                    .focused($focusedField, equals: .noteText)
                    .scrollContentBackground(.hidden)
                    .background(Color.clear)

                if vm.noteText.isEmpty {
                    Text("e.g. The strawberry chai cold foam was a 10/10...")
                        .font(AppTheme.body())
                        .foregroundStyle(AppTheme.mediumBrown.opacity(0.5))
                        .padding(.horizontal, 18)
                        .padding(.vertical, 22)
                        .allowsHitTesting(false)
                }
            }
        }
        .doodleCard()
    }

    // MARK: - Drink Ordered
    private var drinkOrderedSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("What did you order?", systemImage: "cup.and.saucer.fill")
                .font(AppTheme.headline())
                .foregroundStyle(AppTheme.darkBrown)

            DoodleTextField(
                placeholder: "e.g. Strawberry Chai Cold Foam",
                text: $vm.specificDrinkOrdered,
                icon: "sparkles"
            )
            .focused($focusedField, equals: .drinkOrdered)

            Text("This helps the AI recommend spots based on your drink preferences")
                .font(AppTheme.caption(11))
                .foregroundStyle(AppTheme.mediumBrown)
        }
        .doodleCard()
    }

    // MARK: - Rating Section
    private func ratingSection(
        title: String,
        icon: String,
        isEnabled: Binding<Bool>,
        rating: Binding<Int>,
        color: Color,
        enableLabel: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label(title, systemImage: icon)
                    .font(AppTheme.headline())
                    .foregroundStyle(AppTheme.darkBrown)
                Spacer()
                Toggle("", isOn: isEnabled)
                    .tint(color)
                    .labelsHidden()
            }

            if isEnabled.wrappedValue {
                DoodleRatingSlider(
                    label: "",
                    icon: "star.fill",
                    value: rating,
                    color: color
                )
                .transition(.opacity.combined(with: .move(edge: .top)))
            } else {
                Text("Tap to add a \(enableLabel.lowercased())")
                    .font(AppTheme.body(13))
                    .foregroundStyle(AppTheme.mediumBrown.opacity(0.6))
            }
        }
        .animation(.spring(response: 0.3), value: isEnabled.wrappedValue)
        .doodleCard()
    }

    // MARK: - Tags
    private var tagsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Tags", systemImage: "tag.fill")
                .font(AppTheme.headline())
                .foregroundStyle(AppTheme.darkBrown)

            // Tag input
            HStack(spacing: 8) {
                DoodleTextField(placeholder: "Add a tag...", text: $vm.tagInput)
                    .focused($focusedField, equals: .tagInput)
                    .onSubmit { vm.addTag() }

                Button(action: { vm.addTag() }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(AppTheme.coffeeBrown)
                }
            }

            // Tag chips
            if !vm.tags.isEmpty {
                FlowLayout(spacing: 8) {
                    ForEach(vm.tags, id: \.self) { tag in
                        TagChip(text: tag, onRemove: { vm.removeTag(tag) })
                    }
                }
            }

            Text("e.g. \"matcha\", \"cold foam\", \"quiet spot\"")
                .font(AppTheme.caption(11))
                .foregroundStyle(AppTheme.mediumBrown)
        }
        .doodleCard()
    }

    // MARK: - Date
    private var dateSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("When did you visit?", systemImage: "calendar")
                .font(AppTheme.headline())
                .foregroundStyle(AppTheme.darkBrown)

            DatePicker("", selection: $vm.dateVisited, in: ...Date(), displayedComponents: .date)
                .datePickerStyle(.compact)
                .tint(AppTheme.coffeeBrown)
                .labelsHidden()
        }
        .doodleCard()
    }

    // MARK: - Save
    private func saveNote() {
        let note = vm.buildNote()
        let repo = NotesRepository(context: context)
        let spotModel = repo.fetchOrCreate(from: spot)
        repo.addNote(note, to: spotModel)
        onSave?()
        dismiss()
    }
}
