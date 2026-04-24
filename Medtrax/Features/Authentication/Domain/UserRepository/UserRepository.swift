//
//  UserRepository.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 03/03/2026.
//

import Foundation
import Combine
import UIKit

protocol UserRepository {
    
    var userPublisher: AnyPublisher<UserModel?, Never> { get }
    
    func startListener()
    func stopListener()

    func create(firstName: String, lastName: String, email: String, professionalTitle: String, method: SignUpMethod) async throws

//    func businessInfo(
//        businessName: String?,
//        businessEmail: String?,
//        addressLine1: String?,
//        addressLine2: String?,
//        city: String?,
//        state: String?,
//        zipCode: String?,
//        country: Country?
//    ) async -> Bool

    func fetchUser() async throws -> UserModel?
    
    func deleteAccount() async throws
    
    func updateProfile(
        firstName: String,
        lastName: String,
        professionalTitle: String,
        selectedImage: UIImage?
    ) async throws
    
    func updateBusinessInfo(
        businessName: String?,
        businessEmail: String?,
        addressLine1: String?,
        addressLine2: String?,
        city: String?,
        state: String?,
        zipCode: String?,
        country: Country?
    ) async throws
}
