//
//  SettingsViewModel.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 06/03/2026.
//


import Foundation
import Combine
import SwiftUI

@MainActor
final class SettingsViewModel: ObservableObject {
    
    private let userRepo: UserRepository
    private let authRepo: AuthRepository
    private let invoiceRepo: InvoiceRepository
    private let clientRepo: ClientRepository
    
    @Published var firstName: String = ""
    @Published var lastName: String = ""
    @Published var email: String = ""
    @Published var professionalTitle: String = ""
    @Published var imageURL: String? = nil
    
    @Published var showDeletePopup = false
    
    @Published var isLoading: Bool = false
    
    @AppStorage("splashScreenCompleted") private var splashScreenCompleted = false
    @AppStorage("onboardingCompleted") private var onboardingCompleted = false
    @AppStorage("authenticationCompleted") private var authenticationCompleted: Bool = false
    
    private var userCancellable: AnyCancellable? = nil
    
    init(userRepo: UserRepository, authRepo: AuthRepository, session: SessionStore, invoiceRepo: InvoiceRepository, clientRepo: ClientRepository) {
        self.userRepo = userRepo
        self.authRepo = authRepo
        self.clientRepo = clientRepo
        self.invoiceRepo = invoiceRepo
        self.load(session: session)
    }
    
    private func load(session: SessionStore) {
        userCancellable = session.$user
            .receive(on: RunLoop.main)
            .sink { [weak self] user in
                self?.firstName = user?.firstName ?? ""
                self?.lastName = user?.lastName ?? ""
                self?.email = user?.email ?? ""
                self?.professionalTitle = user?.professionalTitle ?? ""
                self?.imageURL = user?.profileImageUrl
            }
    }
    
    func deleteAccount(success: @escaping () -> Void) {
        Task { @MainActor in
            isLoading = true
            defer { isLoading = false }
            
            do {
                try? await clientRepo.eraseLocal()
                try? await invoiceRepo.eraseLocal()
                try await userRepo.deleteAccount()
                
                success()
            } catch {
                AlertManager.shared.showAlert(message: error)
            }
        }
    }
    
    func signOut() {
        Task { @MainActor in
            self.isLoading = true
            defer { self.isLoading = false }
            
            try authRepo.signOut()
            try? await clientRepo.eraseLocal()
            try? await invoiceRepo.eraseLocal()
            Constants.clearAll()
            authenticationCompleted = false
            onboardingCompleted = false
        }
    }
}
