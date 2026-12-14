import SwiftUI

/// Shared visual language for YatzPad's midnight look.
enum Theme {
    /// Per-player accent colors, assigned by seating order. Bright so they pop
    /// against the dark surface.
    static let palette: [Color] = [
        Color(red: 0.36, green: 0.62, blue: 1.00),   // blue
        Color(red: 1.00, green: 0.64, blue: 0.28),   // orange
        Color(red: 0.28, green: 0.84, blue: 0.55),   // green
        Color(red: 0.72, green: 0.52, blue: 1.00),   // purple
        Color(red: 1.00, green: 0.45, blue: 0.66),   // pink
        Color(red: 0.30, green: 0.82, blue: 0.86),   // teal
    ]

    static func accent(_ index: Int) -> Color { palette[index % palette.count] }

    /// The scorecard / panel surface.
    static let surface = Color(red: 0.11, green: 0.13, blue: 0.17)
    static let surfaceRaised = Color(red: 0.15, green: 0.17, blue: 0.22)

    /// Gold used for the leader crown / winner accents.
    static let gold = Color(red: 1.0, green: 0.82, blue: 0.35)

    static func rounded(_ size: CGFloat, _ weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}

/// Midnight background: layered gradients plus a faint noise grain.
struct AppBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.10, green: 0.12, blue: 0.18),
                         Color(red: 0.03, green: 0.04, blue: 0.07)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            RadialGradient(
                colors: [Color(red: 0.17, green: 0.22, blue: 0.36).opacity(0.7), .clear],
                center: .top, startRadius: 0, endRadius: 520
            )
            RadialGradient(
                colors: [Color(red: 0.29, green: 0.55, blue: 0.98).opacity(0.14), .clear],
                center: UnitPoint(x: 0.88, y: 0.12), startRadius: 0, endRadius: 380
            )
            Image("Noise")
                .resizable(resizingMode: .tile)
                .opacity(0.035)
                .blendMode(.overlay)
        }
        .ignoresSafeArea()
    }
}
