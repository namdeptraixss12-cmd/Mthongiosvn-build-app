import SwiftUI

/// Hệ thống thiết kế Liquid Glass Monochrome (Đen - Trắng - Bạc ánh kim) tối ưu hiệu suất GPU Metal trên iPhone & iPad
struct LiquidGlassBackground: View {
    var body: some View {
        ZStack {
            Color(red: 0.03, green: 0.03, blue: 0.04)
                .ignoresSafeArea()

            GeometryReader { proxy in
                let size = max(proxy.size.width, proxy.size.height)

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.white.opacity(0.11),
                                Color.white.opacity(0.03),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 10,
                            endRadius: size * 0.45
                        )
                    )
                    .frame(width: size * 0.85, height: size * 0.85)
                    .offset(x: -size * 0.22, y: -size * 0.18)

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(red: 0.75, green: 0.80, blue: 0.88).opacity(0.09),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 10,
                            endRadius: size * 0.42
                        )
                    )
                    .frame(width: size * 0.8, height: size * 0.8)
                    .offset(x: proxy.size.width * 0.35, y: proxy.size.height * 0.55)
            }
            .ignoresSafeArea()
        }
    }
}

struct LiquidGlassCard<Content: View>: View {
    var cornerRadius: CGFloat = 24
    var padding: CGFloat = 20
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(.ultraThinMaterial)

                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.10),
                                    Color.white.opacity(0.03),
                                    Color.black.opacity(0.25)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.32),
                                Color.white.opacity(0.10),
                                Color.white.opacity(0.04)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: Color.black.opacity(0.45), radius: 20, x: 0, y: 12)
    }
}

struct LiquidGlassButtonStyle: ButtonStyle {
    var isPrimary: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold, design: .rounded))
            .foregroundColor(isPrimary ? .black : .white)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                Group {
                    if isPrimary {
                        LinearGradient(
                            colors: [
                                Color.white,
                                Color(red: 0.86, green: 0.88, blue: 0.91)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    } else {
                        Color.white.opacity(0.09)
                    }
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Color.white.opacity(isPrimary ? 0.6 : 0.2), lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.975 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(.easeOut(duration: 0.16), value: configuration.isPressed)
    }
}
