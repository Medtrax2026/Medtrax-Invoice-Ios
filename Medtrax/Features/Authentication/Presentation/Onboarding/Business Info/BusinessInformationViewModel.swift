//
//  BusinessInformationViewModel.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 04/03/2026.
//


import SwiftUI
import Combine

@MainActor
final class BusinessInformationViewModel: ObservableObject {

    private let userRepo: UserRepository

    @Published var businessName = ""
    @Published var businessEmail = ""
    @Published var addressLine1 = ""
    @Published var addressLine2 = ""
    @Published var city = ""
    @Published var state = ""
    @Published var zipCode = ""
    @Published var country: Country? = nil

    @Published var isLoading = false
    @AppStorage("onboardingCompleted") private var onboardingCompleted = false

    init(userRepo: UserRepository) {
        self.userRepo = userRepo
    }

    func skip() {
        onboardingCompleted = true
    }

    func saveAndContinue() async {
        isLoading = true
        defer { isLoading = false }

        do {
            try await userRepo.updateBusinessInfo(
                businessName: businessName,
                businessEmail: businessEmail,
                addressLine1: addressLine1,
                addressLine2: addressLine2,
                city: city,
                state: state,
                zipCode: zipCode,
                country: country
            )
            onboardingCompleted = true
        }
        catch {
            AlertManager.shared.showAlert(message: error)
        }
    }
}
