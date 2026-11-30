import Foundation
import SwiftUI
import UIKit

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var currentRecord: AccessKeyRecord?
    @Published var keyInput: String = ""
    @Published var errorMessage: String?
    @Published var isChecking: Bool = false
    @Published var managedKeys: [AccessKeyRecord] = []
    @Published var lastGeneratedPlainKey: String?

    private let authService = KeyAuthService.shared

    init() {
        restoreSessionOnLaunch()
    }

    func restoreSessionOnLaunch() {
        if let validRecord = authService.restoreSavedSession() {
            self.currentRecord = validRecord
            self.isAuthenticated = true
            self.refreshManagedKeys()
        } else {
            self.currentRecord = nil
            self.isAuthenticated = false
        }
    }

    func submitKeyLogin() {
        errorMessage = nil
        isChecking = true

        let inputSnapshot = keyInput
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { [weak self] in
            guard let self = self else { return }
            self.isChecking = false

            let result = self.authService.verifyAndLogin(rawKey: inputSnapshot)
            switch result {
            case .success(let record):
                HapticFeedback.success()
                self.currentRecord = record
                self.keyInput = ""
                self.errorMessage = nil
                self.refreshManagedKeys()
                withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
                    self.isAuthenticated = true
                }
            default:
                HapticFeedback.error()
                withAnimation(.easeInOut(duration: 0.2)) {
                    self.errorMessage = result.errorMessage
                }
            }
        }
    }

    func logout() {
        HapticFeedback.impact()
        authService.clearSavedSession()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.88)) {
            self.isAuthenticated = false
            self.currentRecord = nil
            self.keyInput = ""
            self.errorMessage = nil
            self.lastGeneratedPlainKey = nil
        }
    }

    // MARK: - Quản trị viên
    func refreshManagedKeys() {
        managedKeys = authService.loadAllKeys()
    }

    func createKey(label: String, customKey: String, role: KeyRole, validDays: Int?) {
        let created = authService.createNewKey(
            label: label,
            customRawKey: customKey,
            role: role,
            validDays: validDays
        )
        lastGeneratedPlainKey = created.plainKeyOnce
        HapticFeedback.success()
        refreshManagedKeys()
    }

    func toggleLock(for record: AccessKeyRecord) {
        let nextStatus: KeyStatus = (record.status == .locked) ? .active : .locked
        authService.updateKeyStatus(id: record.id, newStatus: nextStatus)
        HapticFeedback.impact()
        refreshManagedKeys()
        syncCurrentSessionState()
    }

    func revokeKey(for record: AccessKeyRecord) {
        authService.updateKeyStatus(id: record.id, newStatus: .revoked)
        HapticFeedback.error()
        refreshManagedKeys()
        syncCurrentSessionState()
    }

    func restoreKey(for record: AccessKeyRecord) {
        authService.updateKeyStatus(id: record.id, newStatus: .active)
        HapticFeedback.success()
        refreshManagedKeys()
    }

    func removeKey(for record: AccessKeyRecord) {
        authService.deleteRevokedKey(id: record.id)
        HapticFeedback.impact()
        refreshManagedKeys()
    }

    private func syncCurrentSessionState() {
        if authService.restoreSavedSession() == nil {
            logout()
        }
    }
}

enum HapticFeedback {
    static func success() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }

    static func error() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.error)
    }

    static func impact() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
}
