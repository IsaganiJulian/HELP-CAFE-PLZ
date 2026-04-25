import SwiftUI

struct ChatBubbleView: View {
    let message: ChatMessage

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if message.role == .assistant {
                // AI avatar
                AIAvatar()
                bubble
                Spacer(minLength: 48)
            } else {
                Spacer(minLength: 48)
                bubble
            }
        }
    }

    @ViewBuilder
    private var bubble: some View {
        VStack(alignment: message.role == .user ? .trailing : .leading, spacing: 8) {
            // Tool call steps (only for assistant)
            if message.role == .assistant && !message.toolSteps.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(message.toolSteps) { step in
                        ToolStepView(step: step)
                    }
                }
            }

            // Message text
            if !message.content.isEmpty {
                Text(message.content)
                    .font(AppTheme.body(15))
                    .foregroundStyle(message.role == .user ? AppTheme.warmWhite : AppTheme.darkBrown)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background {
                        if message.role == .user {
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(AppTheme.coffeeBrown)
                        } else {
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(AppTheme.warmWhite)
                                .overlay {
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .strokeBorder(
                                            style: StrokeStyle(lineWidth: 1.5, dash: [8, 4])
                                        )
                                        .foregroundStyle(AppTheme.border)
                                }
                                .shadow(color: AppTheme.cardShadow.color, radius: AppTheme.cardShadow.radius, x: AppTheme.cardShadow.x, y: AppTheme.cardShadow.y)
                        }
                    }
            } else if message.role == .assistant && message.toolSteps.isEmpty {
                // Still loading
                HStack(spacing: 8) {
                    LoadingDots()
                    Text("Thinking...")
                        .font(AppTheme.body(13))
                        .foregroundStyle(AppTheme.mediumBrown)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(AppTheme.warmWhite)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [8, 4]))
                        .foregroundStyle(AppTheme.border)
                }
            }

            // Timestamp
            Text(message.timestamp, style: .time)
                .font(AppTheme.caption(10))
                .foregroundStyle(AppTheme.mediumBrown.opacity(0.6))
        }
    }
}

// MARK: - AI Avatar
struct AIAvatar: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [AppTheme.dustyPink.opacity(0.6), AppTheme.lavender.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 32, height: 32)
                .overlay {
                    Circle()
                        .strokeBorder(style: StrokeStyle(lineWidth: 1.2, dash: [5, 3]))
                        .foregroundStyle(AppTheme.dustyPink)
                }
            DoodleDecoration(type: .sparkle, size: 16, color: AppTheme.warmWhite.opacity(0.9))
        }
    }
}

// MARK: - Tool Step View
struct ToolStepView: View {
    let step: ToolStep

    var body: some View {
        HStack(spacing: 6) {
            if step.status == .running {
                LoadingDots()
            } else {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 11))
                    .foregroundStyle(AppTheme.sageGreen)
            }

            Text(step.status == .running ? step.displayName : step.doneLabel)
                .font(AppTheme.caption(12))
                .foregroundStyle(AppTheme.mediumBrown)
                .italic()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(AppTheme.cream)
        .clipShape(Capsule())
        .overlay {
            Capsule()
                .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                .foregroundStyle(AppTheme.border)
        }
    }
}
