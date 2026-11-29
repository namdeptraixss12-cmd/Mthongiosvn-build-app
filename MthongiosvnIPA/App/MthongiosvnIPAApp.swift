import SwiftUI

@main
struct MthongiosvnIPAApp: App {
    @StateObject private var authViewModel = AuthViewModel()
    @State private var systemCompatibility = SystemCompatibilityChecker.evaluate()

    var body: some Scene {
        WindowGroup {
            RootContainerView(compatibility: systemCompatibility)
                .environmentObject(authViewModel)
                // Khóa kích thước chữ động (Dynamic Type) để giữ bố cục cố định, không phóng to/thu nhỏ vỡ giao diện
                .dynamicTypeSize(.medium)
                .preferredColorScheme(.dark)
        }
    }
}
