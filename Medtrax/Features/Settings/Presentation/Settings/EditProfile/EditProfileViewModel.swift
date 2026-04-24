//
//  EditProfileViewModel.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 06/03/2026.
//

import Foundation
import Combine
import UIKit
import SwiftUI

@MainActor
final class EditProfileViewModel: ObservableObject {

    private let userRepo: UserRepository

    @Published var firstName: String = ""
    @Published var lastName: String = ""
    @Published var email: String = ""
    @Published var professionalTitle: String = ""

    @Published var selectedImage: UIImage? = nil
    @Published var imageURL: String? = nil
        
    @Published var isLoading: Bool = false
    
    @AppStorage("splashScreenCompleted") private var splashScreenCompleted = false
    @AppStorage("onboardingCompleted") private var onboardingCompleted = false
    @AppStorage("authenticationCompleted") private var authenticationCompleted: Bool = false

    init(userRepo: UserRepository, session: SessionStore) {
        self.userRepo = userRepo
        let user = session.user
        self.firstName = user?.firstName ?? ""
        self.lastName = user?.lastName ?? ""
        self.email = user?.email ?? ""
        self.professionalTitle = user?.professionalTitle ?? ""
        self.imageURL = user?.profileImageUrl
    }

    func update(success: @escaping () -> Void) {
        Task { @MainActor in
            self.isLoading = true
            defer { self.isLoading = false }
            
            let trimmedFirstName = firstName.trimmingCharacters(in: .whitespacesAndNewlines)
            let trimmedLastName = lastName.trimmingCharacters(in: .whitespacesAndNewlines)
            
            if trimmedFirstName.isEmpty {
                AlertManager.shared.showAlert(message: "First name is required.")
                return
            }
            
            if trimmedLastName.isEmpty {
                AlertManager.shared.showAlert(message: "Last name is required.")
                return
            }
            
            do {
                try await userRepo.updateProfile(
                    firstName: firstName,
                    lastName: lastName,
                    professionalTitle: professionalTitle,
                    selectedImage: selectedImage,
                )
                success()
            }
            catch {
                AlertManager.shared.showAlert(message: error)
            }
        }
    }

}
