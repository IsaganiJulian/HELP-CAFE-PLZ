import SwiftUI
import SwiftData

struct NotesListView: View {
    @Query(sort: \PersonalNote.dateVisited, order: .reverse) private var notes: [PersonalNote]
    @Environment(\.modelContext) private var context
    @State private var searchText = ""

    private var filtered: [PersonalNote] {
        guard !searchText.isEmpty else { return notes }
        return notes.filter {
            $0.noteText.localizedCaseInsensitiveContains(searchText) ||
            ($0.specificDrinkOrdered?.localizedCaseInsensitiveContains(searchText) ?? false) ||
            $0.tags.contains(where: { $0.localizedCaseInsensitiveContains(searchText) }) ||
            ($0.spot?.name.localizedCaseInsensitiveContains(searchText) ?? false)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.cream.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 8) {
                            DoodleDecoration(type: .heart, size: 22, color: AppTheme.dustyPink.opacity(0.7))
                            Text("My Notes")
                                .font(AppTheme.largeTitle(26))
                                .foregroundStyle(AppTheme.darkBrown)
                        }
                        Text("Your spot diary")
                            .font(AppTheme.body(13))
                            .foregroundStyle(AppTheme.mediumBrown)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 12)

                    // Search bar
                    DoodleTextField(placeholder: "Search notes, drinks, tags...", text: $searchText, icon: "magnifyingglass")
                        .padding(.horizontal, 20)
                        .padding(.bottom, 16)

                    if notes.isEmpty {
                        emptyState
                    } else if filtered.isEmpty {
                        DoodleEmptyState(
                            icon: "magnifyingglass",
                            title: "No matches",
                            message: "Try different keywords"
                        )
                        .padding(.top, 40)
                    } else {
                        notesList
                    }
                }
            }
        }
    }

    // MARK: - Notes List
    private var notesList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                HStack {
                    Text("\(filtered.count) note\(filtered.count == 1 ? "" : "s")")
                        .font(AppTheme.caption(12))
                        .foregroundStyle(AppTheme.mediumBrown)
                    Spacer()
                }
                .padding(.horizontal, 20)

                ForEach(filtered) { note in
                    NoteRowView(note: note, onDelete: { deleteNote(note) })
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
                icon: "note.text",
                title: "No notes yet",
                message: "Visit a spot and write about your experience!\nThe AI uses your notes to make recommendations."
            )
            .padding(.top, 40)

            // Decorative doodles
            HStack(spacing: 24) {
                DoodleDecoration(type: .coffee, size: 32, color: AppTheme.mediumBrown.opacity(0.25))
                DoodleDecoration(type: .sparkle, size: 24, color: AppTheme.warmYellow.opacity(0.4))
                DoodleDecoration(type: .heart, size: 28, color: AppTheme.dustyPink.opacity(0.35))
                DoodleDecoration(type: .star, size: 22, color: AppTheme.lavender.opacity(0.4))
            }
        }
    }

    private func deleteNote(_ note: PersonalNote) {
        let repo = NotesRepository(context: context)
        repo.deleteNote(note)
    }
}

// MARK: - Note Row
struct NoteRowView: View {
    let note: PersonalNote
    var onDelete: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Spot name + date
            HStack {
                if let spotName = note.spot?.name {
                    HStack(spacing: 4) {
                        Image(systemName: "mappin.circle.fill")
                            .font(.system(size: 11))
                            .foregroundStyle(AppTheme.dustyPink)
                        Text(spotName)
                            .font(AppTheme.caption(12))
                            .foregroundStyle(AppTheme.coffeeBrown)
                            .lineLimit(1)
                    }
                }
                Spacer()
                Text(note.dateVisited, style: .date)
                    .font(AppTheme.caption(11))
                    .foregroundStyle(AppTheme.mediumBrown)
            }

            // Drink ordered badge
            if let drink = note.specificDrinkOrdered {
                HStack(spacing: 6) {
                    Image(systemName: "cup.and.saucer.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(AppTheme.dustyPink)
                    Text(drink)
                        .font(AppTheme.caption(12))
                        .foregroundStyle(AppTheme.darkBrown)
                        .fontWeight(.semibold)
                }
            }

            // Note text preview
            Text(note.noteText)
                .font(AppTheme.body(14))
                .foregroundStyle(AppTheme.darkBrown)
                .lineLimit(3)

            // Ratings + tags
            HStack(spacing: 8) {
                if let dr = note.drinkRating {
                    RatingPill(rating: dr, label: "drink", color: AppTheme.warmYellow)
                }
                if let ar = note.ambianceRating {
                    RatingPill(rating: ar, label: "vibe", color: AppTheme.sageGreen)
                }
                Spacer()
                if !note.tags.isEmpty {
                    Text(note.tags.prefix(2).joined(separator: " · "))
                        .font(AppTheme.caption(11))
                        .foregroundStyle(AppTheme.mediumBrown)
                        .lineLimit(1)
                }
            }
        }
        .doodleCard()
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            if let onDelete {
                Button(role: .destructive, action: onDelete) {
                    Label("Delete", systemImage: "trash")
                }
            }
        }
    }
}
