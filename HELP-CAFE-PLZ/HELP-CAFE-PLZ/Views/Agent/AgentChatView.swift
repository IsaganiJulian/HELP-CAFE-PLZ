import SwiftUI
import SwiftData

struct AgentChatView: View {
    @State private var vm = AgentViewModel()
    @State private var inputText = ""
    @State private var scrollProxy: ScrollViewProxy? = nil
    @Environment(\.modelContext) private var context
    @FocusState private var inputFocused: Bool

    // Suggested prompts for first-time users
    private let suggestions = [
        "Find me somewhere with a great chai drink",
        "I want a quiet spot with good WiFi",
        "Where should I go if I love matcha?",
        "Recommend somewhere I've loved before",
        "What's close to me right now?"
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.cream.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    headerView
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        .padding(.bottom, 12)

                    // Chat area
                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(spacing: 16) {
                                if vm.conversationManager.messages.isEmpty {
                                    welcomeView
                                        .padding(.top, 20)
                                } else {
                                    ForEach(vm.conversationManager.messages) { message in
                                        ChatBubbleView(message: message)
                                            .padding(.horizontal, 16)
                                            .id(message.id)
                                    }
                                }
                                // Scroll anchor
                                Color.clear.frame(height: 1).id("bottom")
                            }
                            .padding(.vertical, 8)
                        }
                        .onAppear { scrollProxy = proxy }
                        .onChange(of: vm.conversationManager.messages.count) { _, _ in
                            withAnimation { proxy.scrollTo("bottom", anchor: .bottom) }
                        }
                        .onChange(of: vm.conversationManager.messages.last?.content) { _, _ in
                            withAnimation { proxy.scrollTo("bottom", anchor: .bottom) }
                        }
                    }

                    // Error
                    if let error = vm.conversationManager.errorMessage {
                        Text(error)
                            .font(AppTheme.caption(12))
                            .foregroundStyle(AppTheme.dustyPink)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 4)
                    }

                    // Input bar
                    inputBar
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(
                            AppTheme.warmWhite
                                .shadow(color: AppTheme.darkBrown.opacity(0.06), radius: 8, x: 0, y: -4)
                        )
                }
            }
        }
        .onAppear {
            vm.setup(context: context)
        }
    }

    // MARK: - Header
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    AIAvatar()
                    Text("Ask AI")
                        .font(AppTheme.largeTitle(26))
                        .foregroundStyle(AppTheme.darkBrown)
                }
                Text("Your personal study spot guide")
                    .font(AppTheme.body(13))
                    .foregroundStyle(AppTheme.mediumBrown)
            }
            Spacer()

            if !vm.conversationManager.messages.isEmpty {
                Button {
                    withAnimation { vm.clear() }
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(AppTheme.mediumBrown)
                        .padding(10)
                        .background(AppTheme.warmWhite)
                        .clipShape(Circle())
                        .shadow(color: AppTheme.darkBrown.opacity(0.08), radius: 4)
                }
            }
        }
    }

    // MARK: - Welcome View
    private var welcomeView: some View {
        VStack(spacing: 24) {
            // Illustration area
            ZStack {
                Circle()
                    .fill(AppTheme.dustyPink.opacity(0.12))
                    .frame(width: 110, height: 110)
                    .overlay {
                        Circle()
                            .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [8, 5]))
                            .foregroundStyle(AppTheme.dustyPink.opacity(0.4))
                    }
                VStack(spacing: 4) {
                    DoodleDecoration(type: .sparkle, size: 32, color: AppTheme.lavender.opacity(0.8))
                    DoodleDecoration(type: .coffee, size: 28, color: AppTheme.coffeeBrown.opacity(0.5))
                }
            }

            VStack(spacing: 6) {
                Text("Hey there!")
                    .font(AppTheme.title(20))
                    .foregroundStyle(AppTheme.darkBrown)
                Text("Tell me what you're in the mood for and I'll find your perfect study spot — using your own notes and reviews.")
                    .font(AppTheme.body(14))
                    .foregroundStyle(AppTheme.mediumBrown)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
            }

            // Suggestions
            VStack(alignment: .leading, spacing: 8) {
                Text("Try asking:")
                    .font(AppTheme.caption(12))
                    .foregroundStyle(AppTheme.mediumBrown)
                    .padding(.horizontal, 4)

                ForEach(suggestions, id: \.self) { prompt in
                    Button {
                        sendMessage(prompt)
                    } label: {
                        HStack {
                            Image(systemName: "sparkles")
                                .font(.system(size: 12))
                                .foregroundStyle(AppTheme.lavender)
                            Text(prompt)
                                .font(AppTheme.body(14))
                                .foregroundStyle(AppTheme.darkBrown)
                                .multilineTextAlignment(.leading)
                            Spacer()
                            Image(systemName: "arrow.right")
                                .font(.system(size: 12))
                                .foregroundStyle(AppTheme.mediumBrown)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(AppTheme.warmWhite)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(style: StrokeStyle(lineWidth: 1.2, dash: [6, 3]))
                                .foregroundStyle(AppTheme.border)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.bottom, 20)
    }

    // MARK: - Input Bar
    private var inputBar: some View {
        HStack(spacing: 10) {
            HStack {
                TextField("What are you looking for?", text: $inputText, axis: .vertical)
                    .font(AppTheme.body())
                    .foregroundStyle(AppTheme.darkBrown)
                    .lineLimit(1...4)
                    .focused($inputFocused)
                    .onSubmit {
                        if !inputText.isEmpty { sendMessage(inputText) }
                    }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(AppTheme.cream)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [8, 4]))
                    .foregroundStyle(AppTheme.border)
            }

            // Send button
            Button {
                sendMessage(inputText)
            } label: {
                ZStack {
                    Circle()
                        .fill(canSend ? AppTheme.coffeeBrown : AppTheme.mediumBrown.opacity(0.3))
                        .frame(width: 42, height: 42)
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(AppTheme.warmWhite)
                        .rotationEffect(.degrees(0))
                }
            }
            .disabled(!canSend)
            .animation(.spring(response: 0.2), value: canSend)
        }
    }

    private var canSend: Bool {
        !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !vm.conversationManager.isThinking
    }

    private func sendMessage(_ text: String) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        inputText = ""
        inputFocused = false
        Task { await vm.send(text) }
    }
}
