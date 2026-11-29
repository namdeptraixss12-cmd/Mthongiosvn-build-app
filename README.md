# Mthongiosvn IPA — Ứng Dụng Native iOS Độc Lập

**Mthongiosvn IPA** là ứng dụng iOS thuần (100% Swift & SwiftUI, không sử dụng HTML/WebView), thiết kế theo ngôn ngữ **Liquid Glass** tối giản cao cấp, tích hợp hệ thống xác thực bằng mã Key mã hóa SHA-256 + Apple Keychain và hỗ trợ **iOS 15.0 đến 27.x** trên cả **iPhone** và **iPad**.

---

## 1. Cấu Trúc Dự Án

```text
MthongiosvnIPA_Project/
├── project.yml                                 # Cấu hình tự động sinh MthongiosvnIPA.xcodeproj (XcodeGen)
├── Scripts/
│   └── build_ipa.sh                            # Script biên dịch & đóng gói thành file MthongiosvnIPA.ipa
├── .github/workflows/
│   └── build-ios-ipa.yml                       # GitHub Actions tự động build file .ipa trên cloud (không cần máy Mac)
└── MthongiosvnIPA/
    ├── App/
    │   ├── MthongiosvnIPAApp.swift             # Điểm khởi chạy ứng dụng, khóa Dynamic Type cố định bố cục
    │   └── RootContainerView.swift             # Điều hướng mượt mà giữa Kiểm tra OS -> Đăng nhập Key -> Màn hình chính
    ├── Models/
    │   ├── AccessKeyRecord.swift               # Mô hình dữ liệu Key (chỉ lưu hash SHA-256 & trạng thái)
    │   └── UtilityModule.swift                 # Mô hình các mô-đun chức năng nội bộ
    ├── Security/
    │   ├── CryptoHasher.swift                  # Băm SHA-256 kèm Salt nội bộ & sinh Key ngẫu nhiên chuẩn SecRandom
    │   ├── KeychainStorage.swift               # Lưu trữ phiên đăng nhập & kho Key an toàn trong Apple Keychain
    │   └── SystemCompatibilityChecker.swift    # Kiểm tra & chặn phiên bản iOS ngoài dải 15.0 – 27.x
    ├── Services/
    │   └── KeyAuthService.swift                # Nghiệp vụ xác thực Key, duy trì phiên, tạo/khóa/thu hồi Key
    ├── ViewModels/
    │   └── AuthViewModel.swift                 # Quản lý trạng thái giao diện phản hồi tức thì & Haptic Feedback
    ├── Views/
    │   ├── Components/
    │   │   └── LiquidGlassTheme.swift          # Hệ thống thiết kế Liquid Glass Monochrome tối ưu GPU Metal
    │   ├── Auth/
    │   │   ├── IncompatibleOSView.swift        # Màn hình thông báo khi phiên bản iOS không tương thích
    │   │   └── KeyLoginView.swift              # Màn hình đăng nhập bằng Key
    │   ├── Main/
    │   │   └── MainDashboardView.swift         # Giao diện chính thích ứng iPhone & iPad, đăng xuất & nhập lại Key
    │   └── Admin/
    │       └── AdminKeyManagerView.swift       # Bảng điều khiển Quản trị viên (Tạo, Khóa, Mở khóa, Thu hồi Key)
    └── Resources/
        ├── Info.plist                          # Khai báo cấu hình iOS 15.0+, hỗ trợ iPhone & iPad
        └── Assets.xcassets/                    # Biểu tượng ứng dụng & bảng màu hệ thống
```

---

## 2. Thông Tin Xác Thực Mặc Định

Hệ thống **không lưu trữ mã Key dưới dạng văn bản thuần** trong mã nguồn hay bộ nhớ thường; mọi Key đều được băm **SHA-256 + Salt** và lưu trong **Apple Keychain**:

* **Key Người Dùng Mặc Định:** `MthongiosvnIpa`
* **Key Quản Trị Viên (Admin):** `MthongiosvnAdmin@2026` *(Mở khóa Bảng Điều Khiển Quản Trị để tạo Key mới, khóa tạm thời, mở khóa hoặc thu hồi Key).*

---

## 3. Hướng Dẫn Biên Dịch & Đóng Gói File `.ipa`

### Cách 1: Tự động đóng gói `.ipa` trên GitHub Actions (Không cần máy tính Mac)
1. Tải toàn bộ thư mục dự án lên một kho lưu trữ (Repository) trên **GitHub**.
2. Truy cập tab **Actions** -> chọn **Build Mthongiosvn IPA** -> bấm **Run workflow**.
3. Sau khoảng 2 phút, tải file **`MthongiosvnIPA.ipa`** tại mục **Artifacts**.
4. Cài đặt trực tiếp lên iPhone/iPad bằng **TrollStore**, **AltStore**, **SideStore**, **Sideloadly** hoặc **ESign / Scarlet**.

### Cách 2: Biên dịch trực tiếp trên macOS bằng Xcode
1. Cài đặt XcodeGen (nếu chưa có):
   ```bash
   brew install xcodegen
   ```
2. Chạy script đóng gói tự động:
   ```bash
   chmod +x Scripts/build_ipa.sh
   ./Scripts/build_ipa.sh
   ```
3. File thành phẩm được xuất ra tại: `build/MthongiosvnIPA.ipa`.
