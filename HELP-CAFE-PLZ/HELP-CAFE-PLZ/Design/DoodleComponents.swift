import SwiftUI

// MARK: - Doodle Button Style
struct DoodleButtonStyle: ButtonStyle {
    var color: Color = AppTheme.coffeeBrown
    var textColor: Color = AppTheme.warmWhite
    var isFullWidth: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppTheme.headline())
            .foregroundStyle(textColor)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .frame(maxWidth: isFullWidth ? .infinity : nil)
            .background(color)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.buttonRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: AppTheme.buttonRadius, style: .continuous)
                    .strokeBorder(
                        style: StrokeStyle(lineWidth: 1.8, dash: [7, 4])
                    )
                    .foregroundStyle(AppTheme.darkBrown.opacity(0.25))
            }
            .shadow(color: AppTheme.darkBrown.opacity(0.15), radius: 3, x: 2, y: 3)
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// MARK: - Outline Button Style
struct DoodleOutlineButtonStyle: ButtonStyle {
    var color: Color = AppTheme.coffeeBrown
    var isFullWidth: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppTheme.headline())
            .foregroundStyle(color)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .frame(maxWidth: isFullWidth ? .infinity : nil)
            .background(AppTheme.warmWhite)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.buttonRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: AppTheme.buttonRadius, style: .continuous)
                    .strokeBorder(
                        style: StrokeStyle(lineWidth: 2, dash: [7, 4])
                    )
                    .foregroundStyle(color.opacity(0.7))
            }
            .shadow(color: color.opacity(0.12), radius: 3, x: 1, y: 2)
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// MARK: - Tag Chip
struct TagChip: View {
    let text: String
    var color: Color?
    var onRemove: (() -> Void)? = nil

    private var chipColor: Color {
        color ?? AppTheme.tagColor(for: text)
    }

    var body: some View {
        HStack(spacing: 4) {
            Text(text)
                .font(AppTheme.caption(12))
                .foregroundStyle(AppTheme.darkBrown)

            if let onRemove {
                Button(action: onRemove) {
                    Image(systemName: "xmark")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(AppTheme.darkBrown.opacity(0.6))
                }
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(chipColor.opacity(0.28))
        .clipShape(Capsule())
        .overlay {
            Capsule()
                .strokeBorder(
                    style: StrokeStyle(lineWidth: 1.2, dash: [5, 3])
                )
                .foregroundStyle(chipColor.opacity(0.6))
        }
    }
}

// MARK: - Doodle Rating Pill
struct RatingPill: View {
    let rating: Int
    let label: String
    var color: Color = AppTheme.warmYellow

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "star.fill")
                .font(.system(size: 11))
                .foregroundStyle(color)
            Text("\(rating)/10")
                .font(AppTheme.caption(12))
                .foregroundStyle(AppTheme.darkBrown)
            Text(label)
                .font(AppTheme.caption(11))
                .foregroundStyle(AppTheme.mediumBrown)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(color.opacity(0.18))
        .clipShape(Capsule())
        .overlay {
            Capsule()
                .strokeBorder(color.opacity(0.4), lineWidth: 1)
        }
    }
}

// MARK: - Rating Slider
struct DoodleRatingSlider: View {
    let label: String
    let icon: String
    @Binding var value: Int
    var color: Color = AppTheme.warmYellow

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundStyle(color)
                Text(label)
                    .font(AppTheme.headline(15))
                    .foregroundStyle(AppTheme.darkBrown)
                Spacer()
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(color.opacity(0.2))
                        .frame(width: 52, height: 30)
                    Text("\(value)/10")
                        .font(AppTheme.headline(14))
                        .foregroundStyle(AppTheme.darkBrown)
                }
            }

            HStack(spacing: 4) {
                ForEach(1...10, id: \.self) { i in
                    Circle()
                        .fill(i <= value ? color : AppTheme.border)
                        .frame(height: 8)
                        .frame(maxWidth: .infinity)
                        .onTapGesture {
                            withAnimation(.spring(response: 0.2)) { value = i }
                        }
                }
            }
            .padding(.horizontal, 2)
        }
    }
}

// MARK: - Section Header
struct DoodleSectionHeader: View {
    let title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(AppTheme.title(20))
                .foregroundStyle(AppTheme.darkBrown)
            if let subtitle {
                Text(subtitle)
                    .font(AppTheme.body(13))
                    .foregroundStyle(AppTheme.mediumBrown)
            }
        }
    }
}

// MARK: - Empty State
struct DoodleEmptyState: View {
    let icon: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(AppTheme.peach.opacity(0.3))
                    .frame(width: 80, height: 80)
                    .overlay {
                        Circle()
                            .strokeBorder(
                                style: StrokeStyle(lineWidth: 1.5, dash: [8, 4])
                            )
                            .foregroundStyle(AppTheme.peach)
                    }
                Image(systemName: icon)
                    .font(.system(size: 32))
                    .foregroundStyle(AppTheme.mediumBrown)
            }

            VStack(spacing: 6) {
                Text(title)
                    .font(AppTheme.title(18))
                    .foregroundStyle(AppTheme.darkBrown)
                Text(message)
                    .font(AppTheme.body(14))
                    .foregroundStyle(AppTheme.mediumBrown)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(32)
    }
}

// MARK: - Doodle Text Field
struct DoodleTextField: View {
    let placeholder: String
    @Binding var text: String
    var icon: String? = nil

    var body: some View {
        HStack(spacing: 10) {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 15))
                    .foregroundStyle(AppTheme.mediumBrown)
            }
            TextField(placeholder, text: $text)
                .font(AppTheme.body())
                .foregroundStyle(AppTheme.darkBrown)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(AppTheme.warmWhite)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(
                    style: StrokeStyle(lineWidth: 1.5, dash: [8, 4])
                )
                .foregroundStyle(AppTheme.border)
        }
    }
}

// MARK: - Loading Dots
struct LoadingDots: View {
    @State private var phase = 0

    let timer = Timer.publish(every: 0.35, on: .main, in: .common).autoconnect()

    var body: some View {
        HStack(spacing: 5) {
            ForEach(0..<3, id: \.self) { i in
                Circle()
                    .fill(AppTheme.mediumBrown.opacity(phase == i ? 1.0 : 0.3))
                    .frame(width: 7, height: 7)
                    .scaleEffect(phase == i ? 1.2 : 0.9)
                    .animation(.spring(response: 0.3), value: phase)
            }
        }
        .onReceive(timer) { _ in
            phase = (phase + 1) % 3
        }
    }
}

// MARK: - Doodle Decoration (small drawn accent)
struct DoodleDecoration: View {
    let type: DecorationType
    var size: CGFloat = 20
    var color: Color = AppTheme.mediumBrown.opacity(0.4)

    enum DecorationType {
        case star, heart, sparkle, coffee
    }

    var body: some View {
        Canvas { context, canvasSize in
            let s = canvasSize.width
            switch type {
            case .star:
                drawStar(context: context, size: s, color: color)
            case .heart:
                drawHeart(context: context, size: s, color: color)
            case .sparkle:
                drawSparkle(context: context, size: s, color: color)
            case .coffee:
                drawCoffee(context: context, size: s, color: color)
            }
        }
        .frame(width: size, height: size)
    }

    private func drawStar(context: GraphicsContext, size: CGFloat, color: Color) {
        let center = CGPoint(x: size / 2, y: size / 2)
        let r = size * 0.45
        var path = Path()
        for i in 0..<5 {
            let angle = CGFloat(i) * .pi * 2 / 5 - .pi / 2
            let innerAngle = angle + .pi / 5
            let outer = CGPoint(x: center.x + cos(angle) * r, y: center.y + sin(angle) * r)
            let inner = CGPoint(x: center.x + cos(innerAngle) * r * 0.4, y: center.y + sin(innerAngle) * r * 0.4)
            if i == 0 { path.move(to: outer) } else { path.addLine(to: outer) }
            path.addLine(to: inner)
        }
        path.closeSubpath()
        context.fill(path, with: .color(color))
    }

    private func drawHeart(context: GraphicsContext, size: CGFloat, color: Color) {
        var path = Path()
        let w = size * 0.8
        let h = size * 0.75
        let x = (size - w) / 2
        let y = size * 0.15
        path.move(to: CGPoint(x: x + w / 2, y: y + h))
        path.addCurve(to: CGPoint(x: x, y: y + h * 0.35),
                      control1: CGPoint(x: x + w * 0.1, y: y + h * 0.8),
                      control2: CGPoint(x: x, y: y + h * 0.6))
        path.addArc(center: CGPoint(x: x + w * 0.25, y: y + h * 0.25),
                    radius: w * 0.25, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        path.addArc(center: CGPoint(x: x + w * 0.75, y: y + h * 0.25),
                    radius: w * 0.25, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        path.addCurve(to: CGPoint(x: x + w / 2, y: y + h),
                      control1: CGPoint(x: x + w, y: y + h * 0.6),
                      control2: CGPoint(x: x + w * 0.9, y: y + h * 0.8))
        context.fill(path, with: .color(color))
    }

    private func drawSparkle(context: GraphicsContext, size: CGFloat, color: Color) {
        let c = CGPoint(x: size / 2, y: size / 2)
        for angle in stride(from: 0.0, to: 360.0, by: 45.0) {
            let rad = angle * .pi / 180
            var path = Path()
            path.move(to: c)
            path.addLine(to: CGPoint(x: c.x + cos(rad) * size * 0.45, y: c.y + sin(rad) * size * 0.45))
            context.stroke(path, with: .color(color), lineWidth: 1.2)
        }
        context.fill(Path(ellipseIn: CGRect(x: c.x - 3, y: c.y - 3, width: 6, height: 6)), with: .color(color))
    }

    private func drawCoffee(context: GraphicsContext, size: CGFloat, color: Color) {
        // Simple cup silhouette
        var cup = Path()
        cup.move(to: CGPoint(x: size * 0.2, y: size * 0.35))
        cup.addLine(to: CGPoint(x: size * 0.3, y: size * 0.8))
        cup.addQuadCurve(to: CGPoint(x: size * 0.7, y: size * 0.8), control: CGPoint(x: size * 0.5, y: size * 0.92))
        cup.addLine(to: CGPoint(x: size * 0.8, y: size * 0.35))
        cup.closeSubpath()
        context.stroke(cup, with: .color(color), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))

        // Handle
        var handle = Path()
        handle.addArc(center: CGPoint(x: size * 0.78, y: size * 0.575),
                      radius: size * 0.12, startAngle: .degrees(-90), endAngle: .degrees(90), clockwise: false)
        context.stroke(handle, with: .color(color), style: StrokeStyle(lineWidth: 1.2, lineCap: .round))

        // Steam
        for (i, xOffset) in [CGFloat(0.35), 0.5, 0.65].enumerated() {
            var steam = Path()
            let baseY = size * 0.32
            steam.move(to: CGPoint(x: size * xOffset, y: baseY))
            steam.addCurve(
                to: CGPoint(x: size * xOffset, y: baseY - size * 0.18),
                control1: CGPoint(x: size * (xOffset + (i % 2 == 0 ? 0.08 : -0.08)), y: baseY - size * 0.06),
                control2: CGPoint(x: size * (xOffset - (i % 2 == 0 ? 0.08 : -0.08)), y: baseY - size * 0.12)
            )
            context.stroke(steam, with: .color(color.opacity(0.6)), style: StrokeStyle(lineWidth: 1, lineCap: .round))
        }
    }
}

// MARK: - Paper Texture Background
struct PaperBackground: View {
    var body: some View {
        ZStack {
            AppTheme.cream
            Canvas { context, size in
                for _ in 0..<120 {
                    let x = CGFloat.random(in: 0...size.width)
                    let y = CGFloat.random(in: 0...size.height)
                    let w = CGFloat.random(in: 1...18)
                    let h = CGFloat.random(in: 0.3...1.2)
                    let opacity = Double.random(in: 0.01...0.04)
                    let path = Path(CGRect(x: x, y: y, width: w, height: h))
                    context.fill(path, with: .color(AppTheme.mediumBrown.opacity(opacity)))
                }
            }
        }
    }
}
