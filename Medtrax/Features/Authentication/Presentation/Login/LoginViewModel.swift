//
//  LoginViewModel.swift
//  MedTrax
//
//  Created by Hadi on 25/02/2026.
//

import SwiftUI
import Combine
import FirebaseAuth

@MainActor
final class LoginViewModel: ObservableObject {

    private let authRepo: AuthRepository
    private let userRepo: UserRepository

    @Published var email: String = ""
    @Published var password: String = ""
    @Published var rememberMe: Bool = false

    @Published private(set) var emailError: String?
    @Published private(set) var passwordError: String?
    @Published private(set) var isSubmitting: Bool = false

//    @Published var shouldNavigateToSignUp: Bool = false

    private var touched: Set<AuthenticationField> = []
    private var didAttemptSubmit: Bool = false

    @AppStorage("onboardingCompleted") private var onboardingCompleted: Bool = false
    @AppStorage("authenticationCompleted") private var authenticationCompleted: Bool = false

    init(
        authRepo: AuthRepository,
        userRepo: UserRepository,
    ) {
        self.authRepo = authRepo
        self.userRepo = userRepo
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

        case .password:
            passwordError = Validation.loginPasswordMessage(password)
            return passwordError == nil

        default:
            return true
        }
    }

    func signIn(rememberMe: Bool) async {
        didAttemptSubmit = true

        let isEmailValid = validate(.email)
        let isPasswordValid = validate(.password)

        guard isEmailValid && isPasswordValid else { return }

        isSubmitting = true
        defer { isSubmitting = false }

        do {
            let fbUser = try await authRepo.signIn(email: email, password: password)
            try await processAuthenticatedUser(fbUser: fbUser, signupMethod: .emailPassword, success: {})
        } catch {
            let mapped = AuthErrorMapper.map(error)

            switch mapped.target {
            case .email:
                emailError = mapped.message
            case .password:
                passwordError = mapped.message
            case .none:
                AlertManager.shared.showAlert(message: mapped.message)
            }
        }
    }

    func signInWithGoogle(success: @escaping () -> Void ) async {
        isSubmitting = true
        defer { isSubmitting = false }

        do {
            let fbUser = try await authRepo.signInWithGoogle()
            try await processAuthenticatedUser(fbUser: fbUser, signupMethod: .google, success: success)
        } catch {
            let mapped = AuthErrorMapper.map(error)
            AlertManager.shared.showAlert(message: mapped.message)
        }
    }

    func signInWithApple(success: @escaping () -> Void ) async {
        isSubmitting = true
        defer { isSubmitting = false }

        do {
            let fbUser = try await authRepo.signInWithApple()
            try await processAuthenticatedUser(fbUser: fbUser, signupMethod: .apple ,success: success)
        } catch {
            let mapped = AuthErrorMapper.map(error)
            AlertManager.shared.showAlert(message: mapped.message)
        }
    }
    
    
    private func processAuthenticatedUser(fbUser: User, signupMethod: SignUpMethod, success: @escaping () -> Void ) async throws {
        let split = (fbUser.displayName ?? "").splitFirstAndLastName()
        let firstName = split.firstName
        let lastName = split.lastName
        // 1. User exists
        if (try await userRepo.fetchUser()) != nil {
            authenticationCompleted = true
            onboardingCompleted = true
        }
        // not exists -> go to signup only for social sign in
        else if signupMethod == .apple || signupMethod == .google {
            Constants.pending = PendingSocialSignUp(
                method: signupMethod,
                firstName: firstName,
                lastName: lastName,
                email: fbUser.email ?? ""
            )
            success()
        }
        else {
            try await userRepo.create(firstName: "", lastName: "", email: email, professionalTitle: "", method: .emailPassword)
            authenticationCompleted = true
        }
    }
    
    private func rawError(for field: AuthenticationField) -> String? {
        switch field {
        case .email:
            return emailError
        case .password:
            return passwordError
        default:
            return nil
        }
    }
}
