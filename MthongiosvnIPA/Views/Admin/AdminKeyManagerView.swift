import SwiftUI
import UIKit

struct AdminKeyManagerView: View {
    @EnvironmentObject private var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var newKeyLabel: String = ""
    @State private var customRawKey: String = ""
    @State private var selectedRole: KeyRole = .vip
    @State private var validDaysSelection: Int = 30
    @State private var copiedToast: Bool = false

    private let durationOptions: [(title: String, days: Int)] = [
        ("7 Ngày", 7),
        ("30 Ngày", 30),
        ("365 Ngày", 365),
        ("Vĩnh viễn", 0)
    ]

    var body: some View {
        ZStack {
            LiquidGlassBackground()

            VStack(spacing: 0) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Quản Trị Hệ Thống Key")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        Text("Tạo, khóa tạm thời và thu hồi mã truy cập")
                            .font(.system(size: 12.5))
                            .foregroundColor(.white.opacity(0.6))
                    }

                    Spacer()

                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 26))
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
                .padding(20)

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 20) {
                        createKeySection

                        if let generatedKey = authViewModel.lastGeneratedPlainKey {
                            generatedKeyBanner(plainKey: generatedKey)
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            Text("DANH SÁCH KEY ĐÃ LƯU HASH (\(authViewModel.managedKeys.count))")
                                .font(.system(size: 11.5, weight: .bold))
                                .tracking(1.1)
                                .foregroundColor(.white.opacity(0.55))

                            ForEach(authViewModel.managedKeys) { record in
                                keyRecordRow(record)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
            }
        }
        .dynamicTypeSize(.medium)
        .preferredColorScheme(.dark)
        .onAppear {
            authViewModel.refreshManagedKeys()
        }
    }

    private var createKeySection: some View {
        LiquidGlassCard(cornerRadius: 22, padding: 18) {
            VStack(alignment: .leading, spacing: 14) {
                Text("Cấp Phát Key Mới")
                    .font(.system(size: 16.5, weight: .bold, design: .rounded))
                    .foregroundColor(.white)

                TextField("Tên ghi chú (VD: Khách VIP 01)", text: $newKeyLabel)
                    .font(.system(size: 14))
                    .padding(12)
                    .background(Color.black.opacity(0.35))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .foregroundColor(.white)

                TextField("Tùy chọn mã Key (để trống để tự sinh ngẫu nhiên)", text: $customRawKey)
                    .font(.system(size: 14, design: .monospaced))
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                    .padding(12)
                    .background(Color.black.opacity(0.35))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .foregroundColor(.white)

                HStack(spacing: 10) {
                    Picker("Cấp độ", selection: $selectedRole) {
                        ForEach(KeyRole.allCases, id: \.self) { role in
                            Text(role.rawValue).tag(role)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                HStack(spacing: 8) {
                    ForEach(durationOptions, id: \.days) { option in
                        Button {
                            validDaysSelection = option.days
                        } label: {
                            Text(option.title)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(validDaysSelection == option.days ? .black : .white.opacity(0.8))
                                .frame(maxWidth: .infinity)
                                .frame(height: 34)
                                .background(validDaysSelection == option.days ? Color.white : Color.white.opacity(0.08))
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                    }
                }

                Button {
                    authViewModel.createKey(
                        label: newKeyLabel,
                        customKey: customRawKey,
                        role: selectedRole,
                        validDays: validDaysSelection == 0 ? nil : validDaysSelection
                    )
                    newKeyLabel = ""
                    customRawKey = ""
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "plus.circle.fill")
                        Text("Tạo & Mã Hóa Key")
                    }
                }
                .buttonStyle(LiquidGlassButtonStyle(isPrimary: true))
            }
        }
    }

    private func generatedKeyBanner(plainKey: String) -> some View {
        LiquidGlassCard(cornerRadius: 18, padding: 16) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("KEY MỚI ĐÃ TẠO (SAO CHÉP NGAY)")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white.opacity(0.75))
                    Spacer()
                    if copiedToast {
                        Text("Đã sao chép!")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.green)
                    }
                }

                HStack {
                    Text(plainKey)
                        .font(.system(size: 15, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                        .lineLimit(1)

                    Spacer()

                    Button {
                        UIPasteboard.general.string = plainKey
                        HapticFeedback.success()
                        copiedToast = true
                    } label: {
                        Image(systemName: "doc.on.doc.fill")
                            .font(.system(size: 15))
                            .foregroundColor(.black)
                            .padding(8)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                }

                Text("Lưu ý bảo mật: Hệ thống chỉ lưu mã băm SHA-256 và không lưu lại văn bản gốc sau khi đóng bảng này.")
                    .font(.system(size: 11.5))
                    .foregroundColor(.white.opacity(0.6))
            }
        }
    }

    private func keyRecordRow(_ record: AccessKeyRecord) -> some View {
        LiquidGlassCard(cornerRadius: 18, padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(record.label)
                            .font(.system(size: 15.5, weight: .bold))
                            .foregroundColor(.white)
                        Text(record.maskedHint)
                            .font(.system(size: 13, design: .monospaced))
                            .foregroundColor(.white.opacity(0.65))
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 4) {
                        Text(record.role.badgeTitle)
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.white.opacity(0.14))
                            .clipShape(Capsule())

                        Text(record.status.displayLabel)
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundColor(statusColor(for: record.status))
                    }
                }

                HStack(spacing: 10) {
                    if record.status != .revoked {
                        Button {
                            authViewModel.toggleLock(for: record)
                        } label: {
                            Label(
                                record.status == .locked ? "Mở Khóa" : "Khóa Key",
                                systemImage: record.status == .locked ? "lock.open.fill" : "lock.fill"
                            )
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 36)
                            .background(Color.white.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }

                        Button {
                            authViewModel.revokeKey(for: record)
                        } label: {
                            Label("Thu Hồi", systemImage: "xmark.shield.fill")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(Color(red: 1.0, green: 0.45, blue: 0.45))
                                .frame(maxWidth: .infinity)
                                .frame(height: 36)
                                .background(Color.red.opacity(0.16))
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                    } else {
                        Button {
                            authViewModel.restoreKey(for: record)
                        } label: {
                            Label("Khôi Phục Key", systemImage: "arrow.uturn.backward.circle.fill")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 36)
                                .background(Color.white.opacity(0.12))
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }

                        if !record.isBuiltInDefault {
                            Button {
                                authViewModel.removeKey(for: record)
                            } label: {
                                Image(systemName: "trash.fill")
                                    .font(.system(size: 13))
                                    .foregroundColor(.red)
                                    .frame(width: 40, height: 36)
                                    .background(Color.red.opacity(0.16))
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            }
                        }
                    }
                }
            }
        }
    }

    private func statusColor(for status: KeyStatus) -> Color {
        switch status {
        case .active: return Color(red: 0.45, green: 0.95, blue: 0.65)
        case .locked: return Color(red: 1.0, green: 0.80, blue: 0.35)
        case .revoked: return Color(red: 1.0, green: 0.42, blue: 0.42)
        }
    }
}
