//
//  FirebaseAuthStore.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 03/03/2026.
//

import Foundation
import FirebaseAuth

protocol FirebaseAuthRepository {
    
    func currentUser() -> User?
    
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
