//
//  SignUpViewModel.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 03/03/2026.
//
import SwiftUI
import Combine
import FirebaseAuth

@MainActor
final class SignUpViewModel: ObservableObject {

    private let authRepo: AuthRepository
    private let userRepo: UserRepository

    @Published var firstName: String = ""
    @Published var lastName: String = ""
    @Published var email: String = ""
    @Published var professionalTitle: String = ""
    @Published var password: String = ""
    @Published var confirmPassword: String = ""

    @Published private(set) var firstNameError: String?
    @Published private(set) var lastNameError: String?
    @Published private(set) var emailError: String?
    @Published private(set) var professionalTitleError: String?
    @Published private(set) var passwordError: String?
    @Published private(set) var confirmPasswordError: String?

    @Published var didTapCreate: Bool = false
    @Published var isLoading: Bool = false
    @Published var showPopUp: Bool = false

    @Published private(set) var signUpMethod: SignUpMethod = .emailPassword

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

        loadPendingSocialDraftIfNeeded()
    }

    var isSocialSignUpMode: Bool {
        signUpMethod == .google || signUpMethod == .apple
    }

    var isEmailDisabled: Bool { isSocialSignUpMode }

    var showTextField: Bool { isSocialSignUpMode }
    
    var showSocialButton: Bool { isSocialSignUpMode }
    
    var shouldShowPasswordToast: Bool {
        guard !isSocialSignUpMode else { return false }
        return didTapCreate && !PasswordValid.isValid(password)
    }

    func loadPendingSocialDraftIfNeeded() {
        guard let pending = Constants.pending else { return }
        
        signUpMethod = pending.method
        
        
        firstName = pending.firstName
        lastName = pending.lastName
        email = pending.email
        password = ""
        confirmPassword = ""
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
        case .firstName:
            firstNameError = Validation.firstNameMessage(firstName)
            return firstNameError == nil
            
        case .lastName:
            lastNameError = Validation.lastNameMessage(lastName)
            return lastNameError == nil

        case .email:
            emailError = Validation.emailMessage(email)
            return emailError == nil

        case .professionalTitle:
            professionalTitleError = Validation.professionalTitleMessage(professionalTitle)
            return professionalTitleError == nil

        case .password:
            if isSocialSignUpMode {
                passwordError = nil
                return true
            }
            passwordError = Validation.signUpPasswordMessage(password)
            return passwordError == nil

        case .confirmPassword:
            if isSocialSignUpMode {
                confirmPasswordError = nil
                return true
            }
            confirmPasswordError = Validation.confirmPasswordMessage(
                password: password,
                confirmPassword: confirmPassword
            )
            return confirmPasswordError == nil

        default:
            return true
        }
    }

    func signUp() async {
        didTapCreate = true
        didAttemptSubmit = true

        if isSocialSignUpMode {
            let requiredValues = [
                firstName.trimmingCharacters(in: .whitespacesAndNewlines),
                lastName.trimmingCharacters(in: .whitespacesAndNewlines),
                email.trimmingCharacters(in: .whitespacesAndNewlines),
                professionalTitle.trimmingCharacters(in: .whitespacesAndNewlines),
                signUpMethod.rawValue
            ]

            let emptyCount = requiredValues.filter(\.isEmpty).count

            let isFirstNameValid = validate(.firstName)
            let isLastNameValid = validate(.lastName)
            let isEmailValid = validate(.email)
            let isProfessionalTitleValid = validate(.professionalTitle)

            guard isFirstNameValid,
                  isLastNameValid,
                  isEmailValid,
                  isProfessionalTitleValid else {
                if emptyCount > 1 {
                    AlertManager.shared.showAlert(message: "Please fill all fields.")
                }
                return
            }

            isLoading = true
            defer { isLoading = false }

            do {
                try await userRepo.create(
                    firstName: firstName,
                    lastName: lastName,
                    email: email,
                    professionalTitle: professionalTitle,
                    method: signUpMethod
                )
                
                Constants.pending = nil
                showPopUp = true
//                authenticationCompleted = true
//                onboardingCompleted = false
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
            
            return
        }

        let requiredValues = [
            firstName.trimmingCharacters(in: .whitespacesAndNewlines),
            lastName.trimmingCharacters(in: .whitespacesAndNewlines),
            email.trimmingCharacters(in: .whitespacesAndNewlines),
            professionalTitle.trimmingCharacters(in: .whitespacesAndNewlines),
            password.trimmingCharacters(in: .whitespacesAndNewlines),
            confirmPassword.trimmingCharacters(in: .whitespacesAndNewlines)
        ]

        let emptyCount = requiredValues.filter(\.isEmpty).count

        let isFirstNameValid = validate(.firstName)
        let isLastNameValid = validate(.lastName)
        let isEmailValid = validate(.email)
        let isProfessionalTitleValid = validate(.professionalTitle)
        let isPasswordValid = validate(.password)
        let isConfirmPasswordValid = validate(.confirmPassword)

        guard isFirstNameValid,
              isLastNameValid,
              isEmailValid,
              isProfessionalTitleValid,
              isPasswordValid,
              isConfirmPasswordValid else {
            if emptyCount > 1 {
                AlertManager.shared.showAlert(message: "Please fill all fields.")
            }
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            _ = try await authRepo.signUp(
                email: email,
                password: password
            )

            try await userRepo.create(
                firstName: firstName,
                lastName: lastName,
                email: email,
                professionalTitle: professionalTitle,
                method: .emailPassword
            )

            showPopUp = true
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

    func onAccountCreatedOkayTapped() {
        showPopUp = false
        authenticationCompleted = true
    }

    func signUpWithGoogle() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let fbUser = try await authRepo.signInWithGoogle()
            try await performSocialSignup(fbUser: fbUser, method: .google)
        } catch {
            let mapped = AuthErrorMapper.map(error)
            AlertManager.shared.showAlert(message: mapped.message)
        }
    }

    func signUpWithApple() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let fbUser = try await authRepo.signInWithApple()
            try await performSocialSignup(fbUser: fbUser, method: .apple)
        } catch {
            let mapped = AuthErrorMapper.map(error)
            AlertManager.shared.showAlert(message: mapped.message)
        }
    }
    
    private func performSocialSignup(fbUser: User, method: SignUpMethod) async throws {
        // 1. User exists
        if (try await userRepo.fetchUser()) != nil {
            authenticationCompleted = true
            onboardingCompleted = true
        }
        else {
            signUpMethod = method
            
            let split = (fbUser.displayName ?? "").splitFirstAndLastName()
            firstName = split.firstName
            lastName = split.lastName
            
            email = (fbUser.email ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            password = ""
            confirmPassword = ""
            Constants.pending = PendingSocialSignUp(
                method: .google,
                firstName: firstName,
                lastName: lastName,
                email: email
            )
        }
    }

    private func rawError(for field: AuthenticationField) -> String? {
        switch field {
        case .firstName:
            return firstNameError
        case .lastName:
            return lastNameError
        case .email:
            return emailError
        case .professionalTitle:
            return professionalTitleError
        case .password:
            return passwordError
        case .confirmPassword:
            return confirmPasswordError
        default:
            return nil
        }
    }
}
