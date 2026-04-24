//
//  FirebaseUserRepositoryImpl.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 03/03/2026.
//

import Foundation
import FirebaseFirestore

final class FirebaseUserRepositoryImpl: FirebaseUserRepository {

    private let usersRef = Firestore.firestore().collection("users")
    private var listener: ListenerRegistration?

    func attachUserListener(uid: String, listener: @escaping (Error?, UserModel?) -> Void) {
        guard self.listener == nil else { return }

        self.listener = usersRef.document(uid).addSnapshotListener { snapshot, error in
            if let error {
                listener(error, nil)
                return
            }
            
            guard let snapshot, snapshot.exists else {
                listener(FormError("User Snapshot does not exists"), nil)
                return
            }
            do {
                let user = try snapshot.data(as: UserModel.self)
                listener(nil, user)
            } catch {
                listener(error, nil)
            }
        }
    }

    func removeListener() {
        listener?.remove()
        listener = nil
    }

    /// Creates the document for the first time (no merge).
    func createUser(user: UserModel) async throws {
        let data = try Firestore.Encoder().encode(user)
        try await usersRef.document(user.id).setData(data) // create/overwrite
    }

    /// Updates existing (or creates if missing) while preserving other fields.
    func upsert(user: UserModel) async throws {
        let data = try Firestore.Encoder().encode(user)
        try await usersRef.document(user.id).setData(data, merge: true)
        
    }

    func fetch(uid: String) async throws -> UserModel? {
        let doc = try await usersRef.document(uid).getDocument()
        if doc.exists {
            let user = try doc.data(as: UserModel.self)
            return user
        }
        else {
            return nil
        }
    }

    func delete(uid: String) async throws {
        try await usersRef.document(uid).delete()
    }
}
