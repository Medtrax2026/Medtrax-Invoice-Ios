//
//  ResetPasswordViewModel.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 04/03/2026.
//

import SwiftUI
import Combine

@MainActor
final class ResetPasswordViewModel: ObservableObject {

    private let authRepo: AuthRepository

    @Published var email: String = ""
    @Published private(set) var emailError: String?
    @Published var isSubmitting: Bool = false
    @Published var showPopUp: Bool = false

    private var touched: Set<AuthenticationField> = []
    private var didAttemptSubmit: Bool = false

    var isSendDisabled: Bool {
        email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSubmitting
    }

    init(authRepo: AuthRepository) {
        self.authRepo = authRepo
    }

    func markTouched(_ field: AuthenticationField) {
        touched.insert(field)
    }

    func visibleError(for field: AuthenticationField) -> String? {
        if didAttemptSubmit || touched.contains(field) {
            return rawError(for: field)
        }
        return nil
    }

    @discardableResult
    func validate(_ field: AuthenticationField) -> Bool {
        switch field {
        case .email:
            emailError = Validation.emailMessage(email)
            return emailError == nil
        default:
            return true
        }
    }

    func sendResetLink() async {
        didAttemptSubmit = true

        let isEmailValid = validate(.email)
        guard isEmailValid else { return }

        let value = email.trimmingCharacters(in: .whitespacesAndNewlines)

        isSubmitting = true
        defer { isSubmitting = false }

        do {
            try await authRepo.resetPassword(email: value)
            withAnimation { showPopUp = true }
        } catch {
            let mapped = AuthErrorMapper.map(error)

            switch mapped.target {
            case .email:
                emailError = mapped.message
            case .password, .none:
                AlertManager.shared.showAlert(message: mapped.message)
            }
        }
    }

    func dismissPopUp() {
        withAnimation { showPopUp = false }
    }

    private func rawError(for field: AuthenticationField) -> String? {
        switch field {
        case .email:
            return emailError
        default:
            return nil
        }
    }
}
