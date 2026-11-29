import Foundation
import CryptoKit

enum CryptoHasher {
    /// Salt nội bộ giúp ngăn chặn tấn công Rainbow Table đối với mã băm Key
    private static let internalSalt = "MTHONGIOSVN_IOS_2026_SECURE_SALT_v1"

    /// Băm chuỗi Key đầu vào bằng SHA-256 kèm Salt. Tuyệt đối không lưu Key dạng plain-text.
    static func sha256Hash(of rawKey: String) -> String {
        let normalized = rawKey.trimmingCharacters(in: .whitespacesAndNewlines)
        let saltedPayload = "\(internalSalt):\(normalized)"
        let inputData = Data(saltedPayload.utf8)
        let digest = SHA256.hash(data: inputData)
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    /// Tạo chuỗi Key ngẫu nhiên an toàn cho Quản trị viên cấp phát
    static func generateSecureKey(prefix: String = "MTHONG", segments: Int = 3) -> String {
        let charset = Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789")
        var parts: [String] = [prefix]
        for _ in 0..<segments {
            var segment = ""
            for _ in 0..<4 {
                var randomByte: UInt8 = 0
                let status = SecRandomCopyBytes(kSecRandomDefault, 1, &randomByte)
                let index = status == errSecSuccess ? Int(randomByte) % charset.count : Int.random(in: 0..<charset.count)
                segment.append(charset[index])
            }
            parts.append(segment)
        }
        return parts.joined(separator: "-")
    }
}
