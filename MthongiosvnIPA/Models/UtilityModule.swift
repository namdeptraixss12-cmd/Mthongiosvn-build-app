import Foundation

struct UtilityModule: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let subtitle: String
    let iconName: String
    let category: String
    let statusText: String
    let metricValue: String
    let detailDescription: String
}

extension UtilityModule {
    static let defaultModules: [UtilityModule] = [
        UtilityModule(
            title: "Kiểm Tra Hệ Thống iOS",
            subtitle: "Chẩn đoán kiến trúc ARM64, RAM & phiên bản OS",
            iconName: "cpu.fill",
            category: "Hệ thống",
            statusText: "Sẵn sàng",
            metricValue: "iOS 15 – 27.x",
            detailDescription: "Quét thông số phần cứng thiết bị, dung lượng bộ nhớ khả dụng, trạng thái bảo mật Keychain và xác minh môi trường thực thi độc lập."
        ),
        UtilityModule(
            title: "Trình Quản Lý Cấu Hình",
            subtitle: "Tối ưu thông số vận hành cục bộ trên thiết bị",
            iconName: "slider.horizontal.3",
            category: "Cấu hình",
            statusText: "Đã kích hoạt",
            metricValue: "60 / 120 FPS",
            detailDescription: "Điều chỉnh độ nhạy phản hồi giao diện, tối ưu luồng xử lý đồ họa Metal và giảm độ trễ khung hình khi thao tác liên tục."
        ),
        UtilityModule(
            title: "Két An Toàn Keychain",
            subtitle: "Mã hóa phiên đăng nhập chuẩn AES-256 / SHA-256",
            iconName: "lock.shield.fill",
            category: "Bảo mật",
            statusText: "Được bảo vệ",
            metricValue: "Zero Plain-Text",
            detailDescription: "Toàn bộ mã xác thực được băm một chiều với Salt riêng biệt và cô lập trong phân vùng bảo mật phần cứng Secure Enclave / Keychain."
        ),
        UtilityModule(
            title: "Nhật Ký Phiên Làm Việc",
            subtitle: "Theo dõi lịch sử xác thực và trạng thái bản quyền",
            iconName: "doc.text.magnifyingglass",
            category: "Giám sát",
            statusText: "Trực tuyến",
            metricValue: "Offline Native",
            detailDescription: "Hoạt động 100% độc lập ngay trên iPhone/iPad mà không cần mở trình duyệt hay phụ thuộc kết nối website bên ngoài."
        )
    ]
}
