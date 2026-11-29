import SwiftUI

struct RootContainerView: View {
    let compatibility: SystemCompatibilityStatus
    @EnvironmentObject private var authViewModel: AuthViewModel

    var body: some View {
        ZStack {
            LiquidGlassBackground()

            if !compatibility.isSupported {
                IncompatibleOSView(status: compatibility)
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            } else {
                Group {
                    if authViewModel.isAuthenticated {
                        MainDashboardView()
                            .transition(.asymmetric(
                                insertion: .opacity.combined(with: .move(edge: .trailing)),
                                removal: .opacity.combined(with: .scale(scale: 0.95))
                            ))
                    } else {
                        KeyLoginView()
                            .transition(.asymmetric(
                                insertion: .opacity.combined(with: .scale(scale: 0.96)),
                                removal: .opacity.combined(with: .move(edge: .leading))
                            ))
                    }
                }
                .animation(.spring(response: 0.45, dampingFraction: 0.86), value: authViewModel.isAuthenticated)
            }
        }
        .contentShape(Rectangle())
    }
}
