//
//  FirebaseUserRepository.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 03/03/2026.
//

import Foundation
import FirebaseFirestore

protocol FirebaseUserRepository {
    func attachUserListener(uid: String, listener: @escaping (Error?, UserModel?) -> Void)
    func removeListener()
    func createUser(user: UserModel) async throws
    func upsert(user: UserModel) async throws
    func fetch(uid: String) async throws -> UserModel?
    func delete(uid: String) async throws
    
//    func updateProfile(
//        uid: String,
//        name: String,
//        professionalTitle: String?,
//        profileImageUrl: String?
//    ) async throws
//    
//    func updateBusinessInfo(
//        uid: String,
//        businessName: String?,
//        businessEmail: String?,
//        addressLine1: String?,
//        addressLine2: String?,
//        city: String?,
//        state: String?,
//        zipCode: String?,
//        country: Country?
//    ) async throws
}
