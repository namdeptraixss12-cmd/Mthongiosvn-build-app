import SwiftUI

struct MainDashboardView: View {
    @EnvironmentObject private var authViewModel: AuthViewModel
    @State private var selectedModule: UtilityModule?
    @State private var showAdminSheet: Bool = false
    @State private var showLogoutConfirm: Bool = false

    private let modules = UtilityModule.defaultModules
    private let compatibility = SystemCompatibilityChecker.evaluate()

    var body: some View {
        GeometryReader { geometry in
            let isPad = geometry.size.width > 680
            let columns = [
                GridItem(.adaptive(minimum: isPad ? 310 : 280), spacing: 16)
            ]

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {
                    headerSection(isPad: isPad)
                    licenseStatusCard

                    if authViewModel.currentRecord?.role == .admin {
                        adminAccessBanner
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("CHỨC NĂNG HỆ THỐNG")
                            .font(.system(size: 12, weight: .bold))
                            .tracking(1.2)
                            .foregroundColor(.white.opacity(0.55))
                            .padding(.horizontal, 4)

                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(modules) { module in
                                ModuleCardView(module: module)
                                    .onTapGesture {
                                        HapticFeedback.impact()
                                        selectedModule = module
                                    }
                            }
                        }
                    }

                    footerActionsSection
                }
                .padding(.horizontal, isPad ? 32 : 18)
                .padding(.vertical, 20)
                .frame(maxWidth: 1040)
                .frame(maxWidth: .infinity)
            }
        }
        .sheet(item: $selectedModule) { module in
            ModuleDetailSheet(module: module, compatibility: compatibility)
        }
        .sheet(isPresented: $showAdminSheet) {
            AdminKeyManagerView()
                .environmentObject(authViewModel)
        }
        .alert("Đăng Xuất Phiên Làm Việc?", isPresented: $showLogoutConfirm) {
            Button("Hủy", role: .cancel) {}
            Button("Đăng Xuất & Nhập Key Khác", role: .destructive) {
                authViewModel.logout()
            }
        } message: {
            Text("Phiên đăng nhập hiện tại sẽ bị xóa khỏi Keychain và bạn sẽ quay về màn hình nhập Key.")
        }
    }

    private func headerSection(isPad: Bool) -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 48, height: 48)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.25), lineWidth: 1)
                    )

                Image(systemName: "app.badge.checkmark.fill")
                    .font(.system(size: 22))
                    .foregroundColor(.white)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("Mthongiosvn IPA")
                    .font(.system(size: isPad ? 24 : 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)

                Text("Native iOS Application • v1.0.0")
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
            }

            Spacer()

            Button {
                showLogoutConfirm = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                    Text("Thoát")
                }
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 14)
                .frame(height: 38)
                .background(Color.white.opacity(0.1))
                .clipShape(Capsule())
                .overlay(
                    Capsule().strokeBorder(Color.white.opacity(0.22), lineWidth: 1)
                )
            }
        }
    }

    private var licenseStatusCard: some View {
        LiquidGlassCard(cornerRadius: 24, padding: 20) {
            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("TRẠNG THÁI XÁC THỰC")
                            .font(.system(size: 11, weight: .bold))
                            .tracking(1.1)
                            .foregroundColor(.white.opacity(0.55))

                        Text(authViewModel.currentRecord?.label ?? "Đã Kích Hoạt")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }

                    Spacer()

                    Text(authViewModel.currentRecord?.role.badgeTitle ?? "VIP PRO")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.black)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.white)
                        .clipShape(Capsule())
                }

                Divider()
                    .background(Color.white.opacity(0.14))

                HStack(spacing: 16) {
                    infoPill(
                        icon: "key.fill",
                        title: "Mã định danh",
                        value: authViewModel.currentRecord?.maskedHint ?? "••••••••"
                    )

                    infoPill(
                        icon: "iphone",
                        title: "Hệ điều hành",
                        value: "\(compatibility.deviceModelName) \(compatibility.osVersionString)"
                    )
                }
            }
        }
    }

    private func infoPill(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.75))
                .frame(width: 30, height: 30)
                .background(Color.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.55))
                Text(value)
                    .font(.system(size: 13, weight: .semibold, design: .monospaced))
                    .foregroundColor(.white)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(10)
        .background(Color.black.opacity(0.28))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var adminAccessBanner: some View {
        Button {
            HapticFeedback.impact()
            showAdminSheet = true
        } label: {
            LiquidGlassCard(cornerRadius: 20, padding: 16) {
                HStack(spacing: 14) {
                    Image(systemName: "person.badge.key.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.white)
                        .frame(width: 44, height: 44)
                        .background(Color.white.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                    VStack(alignment: .leading, spacing: 3) {
                        Text("Bảng Điều Khiển Quản Trị Key")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        Text("Tạo mới, khóa tạm thời hoặc thu hồi Key hệ thống (\(authViewModel.managedKeys.count) Key)")
                            .font(.system(size: 12.5))
                            .foregroundColor(.white.opacity(0.68))
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white.opacity(0.6))
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var footerActionsSection: some View {
        VStack(spacing: 12) {
            Button {
                showLogoutConfirm = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.triangle.2.circlepath")
                    Text("Đăng Xuất & Nhập Lại Key")
                }
            }
            .buttonStyle(LiquidGlassButtonStyle(isPrimary: false))
        }
        .padding(.top, 8)
    }
}

struct ModuleCardView: View {
    let module: UtilityModule

    var body: some View {
        LiquidGlassCard(cornerRadius: 22, padding: 18) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Image(systemName: module.iconName)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 42, height: 42)
                        .background(Color.white.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                    Spacer()

                    Text(module.statusText)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.white.opacity(0.85))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.white.opacity(0.1))
                        .clipShape(Capsule())
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(module.title)
                        .font(.system(size: 16.5, weight: .bold, design: .rounded))
                        .foregroundColor(.white)

                    Text(module.subtitle)
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.65))
                        .lineLimit(2)
                }

                HStack {
                    Text(module.category.uppercased())
                        .font(.system(size: 10.5, weight: .bold))
                        .tracking(0.8)
                        .foregroundColor(.white.opacity(0.45))

                    Spacer()

                    Text(module.metricValue)
                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                        .foregroundColor(.white.opacity(0.9))
                }
            }
        }
    }
}

struct ModuleDetailSheet: View {
    let module: UtilityModule
    let compatibility: SystemCompatibilityStatus
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            LiquidGlassBackground()

            VStack(spacing: 22) {
                HStack {
                    Text(module.category.uppercased())
                        .font(.system(size: 12, weight: .bold))
                        .tracking(1.1)
                        .foregroundColor(.white.opacity(0.55))
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.white.opacity(0.65))
                    }
                }

                LiquidGlassCard {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(spacing: 14) {
                            Image(systemName: module.iconName)
                                .font(.system(size: 26))
                                .foregroundColor(.white)
                                .frame(width: 54, height: 54)
                                .background(Color.white.opacity(0.12))
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                            VStack(alignment: .leading, spacing: 4) {
                                Text(module.title)
                                    .font(.system(size: 20, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                                Text(module.metricValue)
                                    .font(.system(size: 13, weight: .semibold, design: .monospaced))
                                    .foregroundColor(.white.opacity(0.7))
                            }
                        }

                        Divider().background(Color.white.opacity(0.15))

                        Text(module.detailDescription)
                            .font(.system(size: 15))
                            .foregroundColor(.white.opacity(0.82))
                            .lineSpacing(4)

                        VStack(spacing: 10) {
                            detailRow(label: "Kiến trúc thực thi", value: "Native Swift / SwiftUI")
                            detailRow(label: "Thiết bị hiện tại", value: "\(compatibility.deviceModelName) \(compatibility.osVersionString)")
                            detailRow(label: "Trạng thái mô-đun", value: module.statusText)
                        }
                        .padding(14)
                        .background(Color.black.opacity(0.3))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                }

                Spacer()

                Button("Đóng Cửa Sổ") {
                    dismiss()
                }
                .buttonStyle(LiquidGlassButtonStyle(isPrimary: true))
            }
            .padding(22)
        }
        .dynamicTypeSize(.medium)
        .preferredColorScheme(.dark)
    }

    private func detailRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.6))
            Spacer()
            Text(value)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white)
        }
    }
}
