//
//  UserRepositoryImpl.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 03/03/2026.
//

import Foundation
import FirebaseAuth
import Combine
import UIKit

final class UserRepositoryImpl: UserRepository {
    
    private let firebaseUserRepo: FirebaseUserRepository
    private let authRepo: AuthRepository
    private let storage: StorageManaging
    
    private let remoteInvoiceStore: RemoteInvoiceStore
    private let remoteClientStore: RemoteClientStore
    
    private var currentUser: UserModel? = nil
    
    private let userSubject = CurrentValueSubject<UserModel?, Never>(nil)
    
    var userPublisher: AnyPublisher<UserModel?, Never> {
        userSubject.eraseToAnyPublisher()
    }
    
    init(firebaseUserRepo: FirebaseUserRepository, authRepo: AuthRepository, storage: StorageManaging, invoiceStore: RemoteInvoiceStore, clientStore: RemoteClientStore) {
        self.firebaseUserRepo = firebaseUserRepo
        self.authRepo = authRepo
        self.storage = storage
        self.remoteInvoiceStore = invoiceStore
        self.remoteClientStore = clientStore
    }
    
    func startListener() {
        guard let uid = authRepo.currentUser?.uid else { return }
        firebaseUserRepo.attachUserListener(uid: uid) { [weak self] error, user in
            if let error { AlertManager.shared.showAlert(message: error) }
            self?.updateCache(user: user)
        }
    }
    
    func stopListener() {
        firebaseUserRepo.removeListener()
        self.currentUser = nil
        self.userSubject.send(nil)
    }
    
    func create(firstName: String, lastName: String, email: String, professionalTitle: String, method: SignUpMethod) async throws {
        guard let uid = authRepo.currentUser?.uid else {
            throw FormError("User not logged in.")
        }
        let user = UserModel(
            id: uid,
            firstName: firstName.trimmingCharacters(in: .whitespacesAndNewlines),
            lastName: lastName.trimmingCharacters(in: .whitespacesAndNewlines),
            email: email.trimmingCharacters(in: .whitespacesAndNewlines),
            professionalTitle: professionalTitle.trimmingCharacters(in: .whitespacesAndNewlines),
            profileImageUrl: nil,
            businessName: nil,
            businessEmail: nil,
            addressLine1: nil,
            addressLine2: nil,
            city: nil,
            state: nil,
            zipCode: nil,
            country: nil,
            method: method
        )
        try await firebaseUserRepo.createUser(user: user)
        self.updateCache(user: user)
    }
    
    func fetchUser() async throws -> UserModel? {
        guard let uid = authRepo.currentUser?.uid else {
            throw FormError("User not logged in.")
        }
        
        let user = try await firebaseUserRepo.fetch(uid: uid)
        return user
    }
    
    func deleteAccount() async throws {
        guard let uid = authRepo.currentUser?.uid else {
            throw FormError("User not logged in.")
        }
        
        // 1. delete Firestore subcollection
        try await remoteInvoiceStore.deleteAll(uid: uid)
        try await remoteClientStore.deleteAll(uid: uid)

        // 2. delete main user doc
        try await firebaseUserRepo.delete(uid: uid)

        // 3. delete Firebase Auth user
        try await authRepo.deleteAccount()

        // 4. cleanup
        firebaseUserRepo.removeListener()
        currentUser = nil
        userSubject.send(nil)
    }
    
    func updateProfile(
        firstName: String,
        lastName: String,
        professionalTitle: String,
        selectedImage: UIImage?
    ) async throws {
        
        guard let uid = authRepo.currentUser?.uid else {
            throw FormError("User not logged in.")
        }
        
        guard var currentUser = currentUser else {
            throw FormError("User not found")
        }
        
        if let selectedImage {
            let downloadURL = try await storage.uploadProfileImage(
                image: selectedImage,
                userID: uid
            )
            currentUser.profileImageUrl = downloadURL.absoluteString
        }
        currentUser.firstName = firstName
        currentUser.lastName = lastName
        currentUser.professionalTitle = professionalTitle
        
        try await firebaseUserRepo.upsert(user: currentUser)
        self.updateCache(user: currentUser)
    }
    
    func updateBusinessInfo(
            businessName: String?,
            businessEmail: String?,
            addressLine1: String?,
            addressLine2: String?,
            city: String?,
            state: String?,
            zipCode: String?,
            country: Country?
    ) async throws {
        
        guard var currentUser else {
            throw FormError("User not found to update")
        }
        
        currentUser.businessName = businessName?.trimmedOrNil()
        currentUser.businessEmail = businessEmail?.trimmedOrNil()
        currentUser.addressLine1 = addressLine1?.trimmedOrNil()
        currentUser.addressLine2 = addressLine2?.trimmedOrNil()
        currentUser.city = city?.trimmedOrNil()
        currentUser.state = state?.trimmedOrNil()
        currentUser.zipCode = zipCode?.trimmedOrNil()
        currentUser.country = country
        
        try await firebaseUserRepo.upsert(user: currentUser)
        self.updateCache(user: currentUser)
    }
    
    func updateCache(user: UserModel?) {
        self.currentUser = user
        self.userSubject.send(user)
    }
}
