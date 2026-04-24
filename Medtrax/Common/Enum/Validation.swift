//
//  Validators.swift
//  MedTrax
//
//  Created by Hadi on 25/02/2026.
//
import Foundation
import FirebaseAuth

enum Validation {
    static func required(_ value: String) -> Bool {
        !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    static func isValidEmail(_ value: String) -> Bool {
        let email = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !email.isEmpty else { return false }

        let pattern = #"^[A-Z0-9a-z._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$"#
        return email.range(of: pattern, options: .regularExpression) != nil
    }

    static func isValidPassword(_ value: String, min: Int = 8) -> Bool {
        value.count >= min
    }
    
    static func isValidPhoneNumber(_ value: String) -> Bool {
        do {
            let count = value.count
            let detector = try NSDataDetector(types: NSTextCheckingResult.CheckingType.phoneNumber.rawValue)
            let matches = detector.matches(in: value, options: [], range: NSRange(location: 0, length: count))
            return !matches.isEmpty && matches.first?.range == NSRange(location: 0, length: count)
        } catch {
            return false
        }
    }
}

enum PasswordValid {
    // min 8 chars + 1 uppercase + 1 number + 1 symbol
    private static let regex: NSRegularExpression = {
        let pattern = #"^(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,}$"#
        return try! NSRegularExpression(pattern: pattern, options: [])
    }()

    static func isValid(_ password: String) -> Bool {
        let range = NSRange(password.startIndex..<password.endIndex, in: password)
        return regex.firstMatch(in: password, options: [], range: range) != nil
    }
}

extension Validation {
    static func firstNameMessage(_ value: String) -> String? {
        required(value) ? nil : "Please enter your first name"
    }
    
    static func lastNameMessage(_ value: String) -> String? {
        required(value) ? nil : "Please enter your last name"
    }

    static func emailMessage(_ value: String) -> String? {
        let email = value.trimmingCharacters(in: .whitespacesAndNewlines)

        guard required(email) else {
            return "Please enter your email"
        }

        guard isValidEmail(email) else {
            return "Please enter a valid email address"
        }

        return nil
    }
    
    static func phoneMessage(_ value: String) -> String? {
        isValidPhoneNumber(value) ? nil : "Please Enter Correct Phone Number"
    }
    
    static func professionalTitleMessage(_ value: String) -> String? {
        required(value) ? nil : "Please enter your professional title"
    }

    static func loginPasswordMessage(_ value: String, min: Int = 8) -> String? {
        guard required(value) else {
            return "Please enter your password"
        }

        guard isValidPassword(value, min: min) else {
            return "Password must be at least \(min) characters"
        }

        return nil
    }

    static func signUpPasswordMessage(_ value: String) -> String? {
        guard required(value) else {
            return "Please enter your password"
        }

        guard PasswordValid.isValid(value) else {
            return "Password must contain at least 8 characters, 1 uppercase letter, 1 number, and 1 symbol"
        }

        return nil
    }

    static func confirmPasswordMessage(password: String, confirmPassword: String) -> String? {
        guard required(confirmPassword) else {
            return "Please confirm your password"
        }

        guard password == confirmPassword else {
            return "Passwords do not match."
        }

        return nil
    }
    
    static func validate(lineItems: [InvoiceLineItem]) -> String? {
                
        let dates = lineItems.map({ Calendar.current.startOfDay(for: $0.dateOfService) })
        
        // 1. check duplicates
        if dates.hasDuplicates() {
            return "Line items can not have the same date of service."
        }
        
        let grouped = Dictionary(grouping: lineItems) {
            Calendar.current.startOfDay(for: $0.dateOfService)
        }
        
        // 2. check work day and travel day
        for (day, items) in grouped {
            let types = Set(items.map(\.workType))
            if types.contains(.workDay) && types.contains(.travelDay) {
                let dateText = day.formatted(date: .abbreviated, time: .omitted)
                return "Work Day and Travel Day can’t be billed on the same date (\(dateText)). Please change the Work Type or pick a different Date of Service."
            }
        }
        
        return nil
    }
}

enum AuthErrorTarget {
    case email
    case password
    case none
}

struct AuthErrorPresentation {
    let target: AuthErrorTarget
    let message: String
}

enum AuthErrorMapper {
    static func map(_ error: Error) -> AuthErrorPresentation {
        let nsError = error as NSError

        guard let code = AuthErrorCode(rawValue: nsError.code) else {
            return AuthErrorPresentation(
                target: .none,
                message: "Something went wrong. Please try again."
            )
        }

        switch code {
        case .wrongPassword:
            return AuthErrorPresentation(
                target: .password,
                message: "Incorrect Password"
            )

        case .userNotFound:
            return AuthErrorPresentation(
                target: .email,
                message: "No account found with this email"
            )

        case .emailAlreadyInUse:
            return AuthErrorPresentation(
                target: .email,
                message: "This email is already in use"
            )

        case .invalidEmail:
            return AuthErrorPresentation(
                target: .email,
                message: "Please enter a valid email address"
            )

        case .invalidCredential:
            return AuthErrorPresentation(
                target: .password,
                message: "Invalid email or password"
            )

        case .networkError:
            return AuthErrorPresentation(
                target: .none,
                message: "Please check your internet connection and try again."
            )

        default:
            return AuthErrorPresentation(
                target: .none,
                message: error.localizedDescription//"Something went wrong. Please try again."
            )
        }
    }
}
