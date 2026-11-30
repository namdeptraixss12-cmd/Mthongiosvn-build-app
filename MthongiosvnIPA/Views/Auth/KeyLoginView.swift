import SwiftUI

struct KeyLoginView: View {
    @EnvironmentObject private var authViewModel: AuthViewModel
    @State private var isKeyVisible: Bool = false
    @FocusState private var isInputFocused: Bool

    var body: some View {
        GeometryReader { geometry in
            let isPad = geometry.size.width > 600
            let cardMaxWidth: CGFloat = isPad ? 480 : .infinity

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 28) {
                    Spacer(minLength: isPad ? 80 : 40)

                    // Logo & Brand Header
                    VStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 26, style: .continuous)
                                .fill(.ultraThinMaterial)
                                .frame(width: 84, height: 84)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                                        .strokeBorder(
                                            LinearGradient(
                                                colors: [.white.opacity(0.55), .white.opacity(0.1)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ),
                                            lineWidth: 1.2
                                        )
                                )
                                .shadow(color: .white.opacity(0.12), radius: 16, x: 0, y: 6)

                            Image(systemName: "key.viewfinder")
                                .font(.system(size: 38, weight: .medium))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.white, Color(white: 0.72)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                        }

                        Text("Mthongiosvn IPA")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.white)

                        Text("Hệ Thống Xác Thực Native iOS Độc Lập")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.65))
                    }

                    // Liquid Glass Login Card
                    LiquidGlassCard(cornerRadius: 28, padding: 24) {
                        VStack(alignment: .leading, spacing: 20) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Đăng Nhập Bằng Mã Key")
                                    .font(.system(size: 19, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)

                                Text("Nhập mã Key hợp lệ để mở khóa toàn bộ tính năng ứng dụng trên thiết bị này.")
                                    .font(.system(size: 13.5))
                                    .foregroundColor(.white.opacity(0.68))
                                    .fixedSize(horizontal: false, vertical: true)
                            }

                            // Input Box
                            VStack(alignment: .leading, spacing: 8) {
                                Text("MÃ KÍCH HOẠT (ACCESS KEY)")
                                    .font(.system(size: 11, weight: .bold))
                                    .tracking(1.1)
                                    .foregroundColor(.white.opacity(0.55))

                                HStack(spacing: 12) {
                                    Image(systemName: "lock.fill")
                                        .font(.system(size: 15))
                                        .foregroundColor(.white.opacity(0.6))

                                    Group {
                                        if isKeyVisible {
                                            TextField("Nhập mã Key...", text: $authViewModel.keyInput)
                                        } else {
                                            SecureField("Nhập mã Key...", text: $authViewModel.keyInput)
                                        }
                                    }
                                    .font(.system(size: 16, weight: .medium, design: .monospaced))
                                    .foregroundColor(.white)
                                    .autocapitalization(.none)
                                    .disableAutocorrection(true)
                                    .focused($isInputFocused)
                                    .submitLabel(.go)
                                    .onSubmit {
                                        authViewModel.submitKeyLogin()
                                    }

                                    Button {
                                        isKeyVisible.toggle()
                                    } label: {
                                        Image(systemName: isKeyVisible ? "eye.slash.fill" : "eye.fill")
                                            .font(.system(size: 15))
                                            .foregroundColor(.white.opacity(0.65))
                                            .frame(width: 32, height: 32)
                                    }
                                }
                                .padding(.horizontal, 14)
                                .frame(height: 52)
                                .background(Color.black.opacity(0.38))
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .strokeBorder(
                                            authViewModel.errorMessage != nil
                                            ? Color.red.opacity(0.75)
                                            : Color.white.opacity(isInputFocused ? 0.45 : 0.16),
                                            lineWidth: 1
                                        )
                                )
                            }

                            // Error Alert Banner
                            if let errorMessage = authViewModel.errorMessage {
                                HStack(spacing: 10) {
                                    Image(systemName: "xmark.octagon.fill")
                                        .foregroundColor(Color(red: 1.0, green: 0.38, blue: 0.38))
                                        .font(.system(size: 16))

                                    Text(errorMessage)
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundColor(Color(red: 1.0, green: 0.78, blue: 0.78))
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.red.opacity(0.16))
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .strokeBorder(Color.red.opacity(0.4), lineWidth: 1)
                                )
                            }

                            // Verify Button
                            Button {
                                isInputFocused = false
                                authViewModel.submitKeyLogin()
                            } label: {
                                HStack(spacing: 10) {
                                    if authViewModel.isChecking {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .black))
                                    } else {
                                        Image(systemName: "checkmark.shield.fill")
                                        Text("Xác Thực & Truy Cập")
                                    }
                                }
                            }
                            .buttonStyle(LiquidGlassButtonStyle(isPrimary: true))
                            .disabled(authViewModel.isChecking)
                        }
                    }
                    .frame(maxWidth: cardMaxWidth)

                    // Security Footer Note
                    HStack(spacing: 8) {
                        Image(systemName: "shield.lefthalf.filled")
                            .font(.system(size: 13))
                        Text("Mã hóa SHA-256 & Keychain • Hoạt động Offline 100%")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundColor(.white.opacity(0.48))

                    Spacer(minLength: 30)
                }
                .padding(.horizontal, 20)
                .frame(minHeight: geometry.size.height)
            }
        }
    }
}
