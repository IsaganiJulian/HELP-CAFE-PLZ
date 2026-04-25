import SwiftUI

struct ContentView: View {
    @State private var selectedTab: Tab = .discover

    enum Tab {
        case discover, notes, ask, saved
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                DiscoveryView()
                    .tag(Tab.discover)

                NotesListView()
                    .tag(Tab.notes)

                AgentChatView()
                    .tag(Tab.ask)

                SavedSpotsView()
                    .tag(Tab.saved)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            DoodleTabBar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(.keyboard)
    }
}

// MARK: - Doodle Tab Bar
struct DoodleTabBar: View {
    @Binding var selectedTab: ContentView.Tab

    var body: some View {
        HStack(spacing: 0) {
            TabBarItem(icon: "map.fill", label: "Discover", tab: .discover, selectedTab: $selectedTab)
            TabBarItem(icon: "note.text", label: "My Notes", tab: .notes, selectedTab: $selectedTab)
            TabBarItem(icon: "sparkles", label: "Ask AI", tab: .ask, selectedTab: $selectedTab)
            TabBarItem(icon: "bookmark.fill", label: "Saved", tab: .saved, selectedTab: $selectedTab)
        }
        .padding(.horizontal, 12)
        .padding(.top, 12)
        .padding(.bottom, 24)
        .background {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(AppTheme.warmWhite)
                .shadow(color: AppTheme.darkBrown.opacity(0.12), radius: 16, x: 0, y: -4)
                .overlay {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .strokeBorder(
                            style: StrokeStyle(lineWidth: 1.5, dash: [10, 5])
                        )
                        .foregroundStyle(AppTheme.mediumBrown.opacity(0.25))
                }
        }
        .padding(.horizontal, 16)
    }
}

struct TabBarItem: View {
    let icon: String
    let label: String
    let tab: ContentView.Tab
    @Binding var selectedTab: ContentView.Tab

    private var isSelected: Bool { selectedTab == tab }

    var body: some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedTab = tab
            }
        } label: {
            VStack(spacing: 4) {
                ZStack {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(AppTheme.coffeeBrown)
                            .frame(width: 48, height: 32)
                            .transition(.scale.combined(with: .opacity))
                    }
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(isSelected ? AppTheme.warmWhite : AppTheme.mediumBrown)
                }
                Text(label)
                    .font(AppTheme.caption(10))
                    .foregroundStyle(isSelected ? AppTheme.coffeeBrown : AppTheme.mediumBrown)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}
