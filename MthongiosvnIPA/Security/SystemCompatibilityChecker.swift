import Foundation
import UIKit

struct SystemCompatibilityStatus {
    let isSupported: Bool
    let osVersionString: String
    let majorVersion: Int
    let minorVersion: Int
    let deviceModelName: String
    let isPad: Bool
    let reasonMessage: String
}

enum SystemCompatibilityChecker {
    static let minimumMajorVersion = 15
    static let maximumMajorVersion = 27

    static func evaluate() -> SystemCompatibilityStatus {
        let version = ProcessInfo.processInfo.operatingSystemVersion
        let osVersionString = "\(version.majorVersion).\(version.minorVersion).\(version.patchVersion)"
        let isPad = UIDevice.current.userInterfaceIdiom == .pad
        let deviceName = isPad ? "iPadOS" : "iOS"

        if version.majorVersion < minimumMajorVersion {
            return SystemCompatibilityStatus(
                isSupported: false,
                osVersionString: osVersionString,
                majorVersion: version.majorVersion,
                minorVersion: version.minorVersion,
                deviceModelName: deviceName,
                isPad: isPad,
                reasonMessage: "Phiên bản \(deviceName) \(osVersionString) quá cũ. Ứng dụng yêu cầu tối thiểu iOS 15.0."
            )
        }

        if version.majorVersion > maximumMajorVersion {
            return SystemCompatibilityStatus(
                isSupported: false,
                osVersionString: osVersionString,
                majorVersion: version.majorVersion,
                minorVersion: version.minorVersion,
                deviceModelName: deviceName,
                isPad: isPad,
                reasonMessage: "Phiên bản \(deviceName) \(osVersionString) vượt quá giới hạn hỗ trợ (iOS 15.0 – 27.x)."
            )
        }

        return SystemCompatibilityStatus(
            isSupported: true,
            osVersionString: osVersionString,
            majorVersion: version.majorVersion,
            minorVersion: version.minorVersion,
            deviceModelName: deviceName,
            isPad: isPad,
            reasonMessage: "Thiết bị tương thích hoàn toàn (\(deviceName) \(osVersionString))."
        )
    }
}
