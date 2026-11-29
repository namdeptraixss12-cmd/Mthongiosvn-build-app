import Foundation

enum KeyRole: String, Codable, CaseIterable {
    case member = "Member"
    case vip = "VIP"
    case admin = "Admin"

    var badgeTitle: String {
        switch self {
        case .member: return "THÀNH VIÊN"
        case .vip: return "VIP PRO"
        case .admin: return "QUẢN TRỊ VIÊN"
        }
    }
}

enum KeyStatus: String, Codable {
    case active = "active"
    case locked = "locked"
    case revoked = "revoked"

    var displayLabel: String {
        switch self {
        case .active: return "Hoạt động"
        case .locked: return "Đang khóa"
        case .revoked: return "Đã thu hồi"
        }
    }
}

/// Bản ghi Key chỉ lưu mã băm SHA-256 và nhãn hiển thị ẩn danh (maskedHint), tuyệt đối không lưu Key gốc.
struct AccessKeyRecord: Identifiable, Codable, Equatable {
    let id: UUID
    var label: String
    var maskedHint: String
    var keyHash: String
    var role: KeyRole
    var status: KeyStatus
    var createdAt: Date
    var expiresAt: Date?
    var lastUsedAt: Date?
    var isBuiltInDefault: Bool

    var isExpired: Bool {
        guard let expiresAt = expiresAt else { return false }
        return Date() > expiresAt
    }

    var canAuthenticate: Bool {
        return status == .active && !isExpired
    }
}
