//
//  UserDetailsViewModel.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 06/03/2026.
//


import Foundation
import UIKit
import Combine

final class EditBusinessInfoViewModel: ObservableObject {
    
    private let userRepo: UserRepository
    
    @Published var isLoading: Bool = false
    
    @Published var businessName: String = ""
    @Published var businessEmail: String = ""
    @Published var addressLine1: String = ""
    @Published var addressLine2: String = ""
    @Published var city: String = ""
    @Published var state: String = ""
    @Published var zipCode: String = ""
    @Published var country: Country? = nil
    
    init(userRepo: UserRepository, session: SessionStore) {
        self.userRepo = userRepo
        let user = session.user
        // Business
        self.businessName = user?.businessName ?? ""
        self.businessEmail = user?.businessEmail ?? ""
        self.addressLine1 = user?.addressLine1 ?? ""
        self.addressLine2 = user?.addressLine2 ?? ""
        self.city = user?.city ?? ""
        self.state = user?.state ?? ""
        self.zipCode = user?.zipCode ?? ""
        self.country = user?.country
    }
    
    func updateBusinessInfo(success: @escaping () -> Void) {
        Task { @MainActor in
            self.isLoading = true
            defer { self.isLoading = false }
            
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
                success()
            }
            catch {
                AlertManager.shared.showAlert(message: error)
            }
        }
    }
}
