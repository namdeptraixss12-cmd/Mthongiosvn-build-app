import SwiftUI

struct IncompatibleOSView: View {
    let status: SystemCompatibilityStatus

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            LiquidGlassCard {
                VStack(spacing: 18) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 46))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, Color.gray],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )

                    Text("Phiên Bản iOS Không Tương Thích")
                        .font(.system(size: 21, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)

                    Text(status.reasonMessage)
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(.white.opacity(0.78))
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)

                    Divider()
                        .background(Color.white.opacity(0.15))

                    HStack {
                        Text("Hệ thống hiện tại:")
                            .foregroundColor(.white.opacity(0.6))
                        Spacer()
                        Text("\(status.deviceModelName) \(status.osVersionString)")
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                    }
                    .font(.system(size: 14))

                    HStack {
                        Text("Phạm vi hỗ trợ:")
                            .foregroundColor(.white.opacity(0.6))
                        Spacer()
                        Text("iOS 15.0 – 27.x")
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                    }
                    .font(.system(size: 14))
                }
            }
            .frame(maxWidth: 460)

            Spacer()
        }
        .padding(24)
    }
}
