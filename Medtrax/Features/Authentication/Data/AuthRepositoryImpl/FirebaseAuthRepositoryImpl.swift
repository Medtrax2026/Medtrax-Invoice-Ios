//
//  AuthRepositoryImpl.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 03/03/2026.
//

import Foundation
import FirebaseAuth
import FirebaseCore
import UIKit
import GoogleSignIn
import AuthenticationServices

final class FirebaseAuthRepositoryImpl: NSObject, FirebaseAuthRepository {

    private let auth: Auth

    // Apple Sign-In state
    private var currentNonce: String?
    private var appleContinuation: CheckedContinuation<User, Error>?
    private var appleAnchor: ASPresentationAnchor?

    init(auth: Auth = .auth()) {
        self.auth = auth
        super.init()
    }

    func currentUser() -> User? {
        auth.currentUser
    }

    // MARK: - Email/Password

    func signIn(email: String, password: String) async throws -> User {
        let result = try await auth.signIn(withEmail: email, password: password)
        return result.user
    }

    func signUp(email: String, password: String) async throws -> User {
        let result = try await auth.createUser(withEmail: email, password: password)
        return result.user
    }

    func resetPassword(email: String) async throws {
        try await auth.sendPasswordReset(withEmail: email)
    }
    
    func changePassword(currentPassword: String, newPassword: String) async throws {
        guard let currentUser = auth.currentUser else {
            throw FormError("No Authenticated User found, please relogin")
        }
        guard let email = currentUser.email else {
            throw FormError("No Email found, unable to update password")
        }
        let credential = EmailAuthProvider.credential(withEmail: email, password: currentPassword)
        // renew token for fresh authentication
        try await currentUser.reauthenticate(with: credential)
        // update password
        try await currentUser.updatePassword(to: newPassword)
    }

    // MARK: - Google

    @MainActor
    func signInWithGoogle() async throws -> User {
        guard let clientID = FirebaseApp.app()?.options.clientID else {
            let err = makeError("Firebase clientID missing (GoogleService-Info.plist).")
            print("Firebase Sign In Google error: \(err)")
            throw err
        }
        
        GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)
        
        let presentingVC = ApplicationUtility.rootViewController
        let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: presentingVC)
        
        guard
            let idToken = result.user.idToken?.tokenString,
            let accessToken = result.user.accessToken.tokenString as String?
        else {
            let err = makeError("Google Sign-In token missing.")
            print("Firebase Sign In Google error: \(err)")
            throw err
        }
        
        let credential = GoogleAuthProvider.credential(withIDToken: idToken, accessToken: accessToken)
        let authResult = try await auth.signIn(with: credential)
        return authResult.user
    }

    // MARK: - Apple

    @MainActor
    func signInWithApple() async throws -> User {
        let nonce = randomNonceString()
        currentNonce = nonce
        
        let root = ApplicationUtility.rootViewController
        appleAnchor = root.view.window ?? UIWindow()
        
        return try await withCheckedThrowingContinuation { continuation in
            self.appleContinuation = continuation
            
            let request = ASAuthorizationAppleIDProvider().createRequest()
            request.requestedScopes = [.fullName, .email]
            request.nonce = sha256(nonce)
            
            let controller = ASAuthorizationController(authorizationRequests: [request])
            controller.delegate = self
            controller.presentationContextProvider = self
            controller.performRequests()
        }
    }

    // MARK: - Exit

    func signOut() throws {
        GIDSignIn.sharedInstance.signOut()
        try auth.signOut()
    }

    func deleteAccount() async throws {
        guard let user = auth.currentUser else {
            let err = makeError("No signed-in user.")
            print("Firebase Delete error: \(err)")
            throw err
        }
        try await user.delete()
    }

    private func makeError(_ message: String) -> NSError {
        NSError(domain: "FirebaseAuthRepositoryImpl", code: 0, userInfo: [
            NSLocalizedDescriptionKey: message
        ])
    }
}

// MARK: - Apple Delegates

extension FirebaseAuthRepositoryImpl: ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
    
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        appleAnchor ?? ASPresentationAnchor()
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        guard let continuation = appleContinuation else { return }
        appleContinuation = nil
        
        guard let nonce = currentNonce else {
            let err = makeError("Apple nonce missing.")
            print("Firebase AuthorizationController error: \(err)")
            continuation.resume(throwing: err)
            return
        }
        
        guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else {
            let err = makeError("Invalid Apple credential.")
            print("Firebase AuthorizationController error: \(err)")
            continuation.resume(throwing: err)
            return
        }
        
        guard let tokenData = credential.identityToken else {
            let err = makeError("Apple identity token missing.")
            print("Firebase AuthorizationController error: \(err)")
            continuation.resume(throwing: err)
            return
        }
        
        guard let idTokenString = String(data: tokenData, encoding: .utf8) else {
            let err = makeError("Apple identity token invalid.")
            print("Firebase AuthorizationController error: \(err)")
            continuation.resume(throwing: err)
            return
        }
        
        let firebaseCredential = OAuthProvider.appleCredential(
            withIDToken: idTokenString,
            rawNonce: nonce,
            fullName: credential.fullName
        )
        
        Task {
            do {
                let result = try await self.auth.signIn(with: firebaseCredential)
                
                // FirebaseAuth-only: optionally set displayName
                if let fullName = credential.fullName {
                    let name = [fullName.givenName, fullName.familyName]
                        .compactMap { $0 }
                        .joined(separator: " ")
                        .trimmingCharacters(in: .whitespacesAndNewlines)
                    
                    if !name.isEmpty, (result.user.displayName ?? "").isEmpty {
                        let change = result.user.createProfileChangeRequest()
                        change.displayName = name
                        try await change.commitChanges()
                    }
                }
                
                continuation.resume(returning: result.user)
            } catch {
                print("Firebase Auth error: \(error)")
                continuation.resume(throwing: error)
            }
        }
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        print("Firebase Authorization Controller error: \(error)")
        appleContinuation?.resume(throwing: error)
        appleContinuation = nil
    }
}
