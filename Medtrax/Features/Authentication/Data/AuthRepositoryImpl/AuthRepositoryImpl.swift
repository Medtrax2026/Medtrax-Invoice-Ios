//
//  AuthRepositoryImpl.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 03/03/2026.
//

import Foundation
import FirebaseAuth
import Combine

final class AuthRepositoryImpl: AuthRepository {
    private let firebaseAuthRepo: FirebaseAuthRepository
    private let auth: Auth

    private var listenerHandle: AuthStateDidChangeListenerHandle?

    private(set) var isLoggedIn: Bool = false
    private(set) var currentUser: User?
    var uid: String? { currentUser?.uid }
    
    private let subject: CurrentValueSubject<Bool, Never>
    var publisher: AnyPublisher<Bool, Never> {
        subject.eraseToAnyPublisher()
    }

    init(firebaseAuthRepo: FirebaseAuthRepository, auth: Auth = .auth()) {
        self.firebaseAuthRepo = firebaseAuthRepo
        self.auth = auth
        
        let initialUser = auth.currentUser
        let initialLoggedIn = (initialUser != nil)
        
        self.currentUser = initialUser
        self.isLoggedIn = initialLoggedIn
        self.subject =  CurrentValueSubject<Bool, Never>(initialLoggedIn)
        
        setupListener()
    }

    deinit {
        if let handle = listenerHandle {
            auth.removeStateDidChangeListener(handle)
        }
    }

    private func setupListener() {
        listenerHandle = auth.addStateDidChangeListener { [weak self] _, user in
            guard let self else { return }
            
            let loggedIn = (user != nil)
            
            self.currentUser = user
            if loggedIn != self.isLoggedIn {
                self.isLoggedIn = loggedIn
                self.subject.send(loggedIn)
            }
        }
    }

    // MARK: - Email/Password

    func signIn(email: String, password: String) async throws -> User {
        do {
            return try await firebaseAuthRepo.signIn(email: email, password: password)
        }
        catch {
            print("Auth signIn error: \(error)")
            throw error
        }
    }

    func signUp(email: String, password: String) async throws -> User {
        do {
            return try await firebaseAuthRepo.signUp(email: email, password: password)
        }
        catch {
            print("Auth signUp error: \(error)")
            throw error
        }
    }

    func resetPassword(email: String) async throws {
        do {
            try await firebaseAuthRepo.resetPassword(email: email)
        }
        catch {
            print("Reset Password error: \(error)")
            throw error
        }
    }
    
    func changePassword(currentPassword: String, newPassword: String) async throws {
        do {
            try await firebaseAuthRepo.changePassword(currentPassword: currentPassword, newPassword: newPassword)
        }
        catch {
            print("Change Password Error: \(error)")
            throw error
        }
    }

    // MARK: - OAuth

    @MainActor
    func signInWithGoogle() async throws -> User {
        do {
            return try await firebaseAuthRepo.signInWithGoogle()
        }
        catch {
            print("Auth SignIn Google error: \(error)")
            throw error
        }
    }

    @MainActor
    func signInWithApple() async throws -> User {
        do {
            return try await firebaseAuthRepo.signInWithApple()
        }
        catch {
            print("Auth SignIn Apple error: \(error)")
            throw error
        }
    }

    // MARK: - Exit

    func signOut() throws {
        do {
            try firebaseAuthRepo.signOut()
        } catch {
            print("Auth SignOut error: \(error)")
            throw error
        }
    }

    func deleteAccount() async throws {
        do {
            try await firebaseAuthRepo.deleteAccount()
        } catch {
            AlertManager.shared.showAlert(message: error)
        }
    }
}
