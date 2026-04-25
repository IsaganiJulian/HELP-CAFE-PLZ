import SwiftUI

// MARK: - App Theme
enum AppTheme {

    // MARK: Colors
    static let cream       = Color(hex: "FAF3E8")
    static let warmWhite   = Color(hex: "FFFDF5")
    static let coffeeBrown = Color(hex: "5C3D2E")
    static let darkBrown   = Color(hex: "2D1B0E")
    static let mediumBrown = Color(hex: "A0785A")
    static let sageGreen   = Color(hex: "8FBB8C")
    static let dustyPink   = Color(hex: "F0A8A0")
    static let warmYellow  = Color(hex: "F5D06B")
    static let lavender    = Color(hex: "B8A9CC")
    static let peach       = Color(hex: "F7C9A3")
    static let skyBlue     = Color(hex: "A8C8E8")

    // MARK: Semantic Colors
    static let background  = cream
    static let cardBg      = warmWhite
    static let primaryText = darkBrown
    static let secondaryText = mediumBrown
    static let border      = mediumBrown.opacity(0.3)
    static let accent      = coffeeBrown

    // Tag colors cycling list
    static let tagColors: [Color] = [sageGreen, dustyPink, warmYellow, lavender, peach, skyBlue]

    static func tagColor(for index: Int) -> Color {
        tagColors[index % tagColors.count]
    }

    static func tagColor(for string: String) -> Color {
        let index = abs(string.hashValue) % tagColors.count
        return tagColors[index]
    }

    // MARK: Typography
    static func largeTitle(_ size: CGFloat = 28) -> Font {
        .system(size: size, weight: .heavy, design: .rounded)
    }

    static func title(_ size: CGFloat = 22) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }

    static func headline(_ size: CGFloat = 17) -> Font {
        .system(size: size, weight: .semibold, design: .rounded)
    }

    static func body(_ size: CGFloat = 15) -> Font {
        .system(size: size, weight: .regular, design: .rounded)
    }

    static func caption(_ size: CGFloat = 12) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }

    static func mono(_ size: CGFloat = 14) -> Font {
        .system(size: size, weight: .medium, design: .monospaced)
    }

    // MARK: Shadows
    static let cardShadow = Shadow(
        color: darkBrown.opacity(0.09),
        radius: 6,
        x: 2,
        y: 4
    )

    // MARK: Corner Radii
    static let cardRadius: CGFloat   = 20
    static let buttonRadius: CGFloat = 14
    static let chipRadius: CGFloat   = 100
    static let sheetRadius: CGFloat  = 28

    // MARK: Doodle Border Style
    static let doodleDash: [CGFloat] = [8, 5]
    static let doodleLineWidth: CGFloat = 1.8
}

struct Shadow {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat
}

// MARK: - Color Hex Init
extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex)
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        let r = Double((rgb >> 16) & 0xFF) / 255
        let g = Double((rgb >> 8)  & 0xFF) / 255
        let b = Double(rgb & 0xFF)          / 255
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - View Extensions
extension View {
    func doodleCard(padding: CGFloat = 16) -> some View {
        self
            .padding(padding)
            .background(AppTheme.cardBg)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: AppTheme.cardRadius, style: .continuous)
                    .strokeBorder(
                        style: StrokeStyle(lineWidth: AppTheme.doodleLineWidth, dash: AppTheme.doodleDash)
                    )
                    .foregroundStyle(AppTheme.border)
            }
            .shadow(
                color: AppTheme.cardShadow.color,
                radius: AppTheme.cardShadow.radius,
                x: AppTheme.cardShadow.x,
                y: AppTheme.cardShadow.y
            )
    }

    func doodleBackground() -> some View {
        self.background(AppTheme.cream)
    }
}
