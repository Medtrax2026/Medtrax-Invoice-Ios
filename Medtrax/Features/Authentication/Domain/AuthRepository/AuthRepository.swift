//
//  AuthRepository.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 03/03/2026.
//

import Foundation
import FirebaseAuth
import Combine

protocol AuthRepository: UserSessionProviding {
    
    var publisher: AnyPublisher<Bool, Never> { get }

    var isLoggedIn: Bool { get }
    var currentUser: User? { get }
    var uid: String? { get }

    func signIn(email: String, password: String) async throws -> User
    func signUp(email: String, password: String) async throws -> User
    func resetPassword(email: String) async throws
    func changePassword(currentPassword: String, newPassword: String) async throws

    @MainActor
    func signInWithGoogle() async throws -> User

    @MainActor
    func signInWithApple() async throws -> User

    func signOut() throws
    
    func deleteAccount() async throws
}
