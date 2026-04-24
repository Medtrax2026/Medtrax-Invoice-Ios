//
//  ChangePasswordViewModel.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 09/03/2026.
//


import Combine
import Foundation

final class ChangePasswordViewModel: ObservableObject {
    
    let authRepo: AuthRepository
    
    @Published private(set) var loading = false
    @Published private var didTapCreate = false
    
    @Published var oldPassword = ""
    @Published var newPassword = ""
    @Published var confirmPassword = ""
    
    @Published private(set) var currentPasswordError: String? = nil
    @Published private(set) var newPasswordError: String? = nil
    @Published private(set) var confirmPasswordError: String? = nil
    
//    @Published private(set) var showSuccessPopup = false
    @Published private(set) var popupCase: CustomPopupCase? = nil
    
    var shouldShowPasswordToast: Bool {
        didTapCreate && !PasswordValid.isValid(newPassword)
    }
    
    private var email: String
    
    init(authRepo: AuthRepository, email: String) {
        self.authRepo = authRepo
        self.email = email
    }
    
    func save() {
        didTapCreate = true
        
        currentPasswordError = nil
        newPasswordError = nil
        confirmPasswordError = nil
        
        let requiredFields = [
            oldPassword.trimmingCharacters(in: .whitespacesAndNewlines),
            newPassword.trimmingCharacters(in: .whitespacesAndNewlines),
            confirmPassword.trimmingCharacters(in: .whitespacesAndNewlines)
        ]
        let isValidPassword = validate(field: .password)
        let isValidNewPassword = validate(field: .newPassword)
        let isValidConfirmPassword = validate(field: .confirmPassword)
        
        guard isValidPassword, isValidNewPassword, isValidConfirmPassword else {
            if requiredFields.filter(\.isEmpty).count > 1 {
                AlertManager.shared.showAlert(message: "Please fill all fields.")
            }
            return
        }
        
        Task { @MainActor in
            self.loading = true
            defer { self.loading = false }
            
            do {
                try await authRepo.changePassword(currentPassword: oldPassword, newPassword: newPassword)
                self.popupCase = .changePassword
//                showSuccessPopup = true
            }
            catch {
                let mapped = AuthErrorMapper.map(error)
                switch mapped.target {
                case .password:
                    currentPasswordError = mapped.message
                case .none, .email:
                    AlertManager.shared.showAlert(message: error)
                }
            }
        }
    }
    
    func sendPasswordResetLink() {
        self.loading = true
        Task {
            
            do {
                try await authRepo.resetPassword(email: email)
                await MainActor.run {
                    self.popupCase = .resetPassword(email: email)
                    self.loading = false
                }
            }
            catch {
                self.currentPasswordError = error.localizedDescription
            }
        }
    }
    
    func visibleError(for field: AuthenticationField) -> String? {
        if didTapCreate {
            return rawError(field: field)
        }
        return nil
    }
    
    @discardableResult
    func validate(field: AuthenticationField) -> Bool {
        switch field {
        case .password:
            currentPasswordError = oldPassword.isEmpty ? "Please Enter Current Password" : nil
            return currentPasswordError == nil
            
        case .newPassword:
            newPasswordError = Validation.signUpPasswordMessage(newPassword)
            return newPasswordError == nil
            
        case .confirmPassword:
            confirmPasswordError = Validation.confirmPasswordMessage(password: newPassword, confirmPassword: confirmPassword)
            return confirmPasswordError == nil
            
        default:
            return true
        }
    }
    
    private func rawError(field: AuthenticationField) -> String? {
        switch field {
        case .password: return currentPasswordError
        case .newPassword: return newPasswordError
        case .confirmPassword: return confirmPasswordError
        default: return nil
        }
    }
}
