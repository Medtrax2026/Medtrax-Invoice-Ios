//
//  UserModel.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 03/03/2026.
//

import Foundation

struct UserModel: Identifiable, Codable {
    var id: String
    var firstName: String
    var lastName: String
    var email: String
    var professionalTitle: String
    var profileImageUrl: String?
    
    /// Business Information
    var businessName: String?
    var businessEmail: String?
    var addressLine1: String?
    var addressLine2: String?
    var city: String?
    var state: String?
    var zipCode: String?
    var country: Country?
    var method: SignUpMethod
    
    // Convenience for UI / display
    var fullName: String {
        [firstName, lastName].mergedName()
    }
    
    // Backward compatibility key mapping
    enum CodingKeys: String, CodingKey {
        case id
        case firstName
        case lastName
        case name
        case email
        case professionalTitle
        case profileImageUrl
        case businessName
        case businessEmail
        case addressLine1
        case addressLine2
        case city
        case state
        case zipCode
        case country
        case method
    }
    
    init(
        id: String,
        firstName: String,
        lastName: String,
        email: String,
        professionalTitle: String,
        profileImageUrl: String? = nil,
        businessName: String? = nil,
        businessEmail: String? = nil,
        addressLine1: String? = nil,
        addressLine2: String? = nil,
        city: String? = nil,
        state: String? = nil,
        zipCode: String? = nil,
        country: Country? = nil,
        method: SignUpMethod
    ) {
        self.id = id
        self.firstName = firstName
        self.lastName = lastName
        self.email = email
        self.professionalTitle = professionalTitle
        self.profileImageUrl = profileImageUrl
        self.businessName = businessName
        self.businessEmail = businessEmail
        self.addressLine1 = addressLine1
        self.addressLine2 = addressLine2
        self.city = city
        self.state = state
        self.zipCode = zipCode
        self.country = country
        self.method = method
    }
    
    // CHANGED: custom decoding for old + new documents
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        id = try container.decode(String.self, forKey: .id)
        email = try container.decode(String.self, forKey: .email)
        professionalTitle = try container.decode(String.self, forKey: .professionalTitle)
        profileImageUrl = try container.decodeIfPresent(String.self, forKey: .profileImageUrl)
        
        businessName = try container.decodeIfPresent(String.self, forKey: .businessName)
        businessEmail = try container.decodeIfPresent(String.self, forKey: .businessEmail)
        addressLine1 = try container.decodeIfPresent(String.self, forKey: .addressLine1)
        addressLine2 = try container.decodeIfPresent(String.self, forKey: .addressLine2)
        city = try container.decodeIfPresent(String.self, forKey: .city)
        state = try container.decodeIfPresent(String.self, forKey: .state)
        zipCode = try container.decodeIfPresent(String.self, forKey: .zipCode)
        country = try container.decodeIfPresent(Country.self, forKey: .country)
        method = try container.decode(SignUpMethod.self, forKey: .method)
        
        // Prefer new fields first
        let decodedFirstName = try container.decodeIfPresent(String.self, forKey: .firstName)
        let decodedLastName = try container.decodeIfPresent(String.self, forKey: .lastName)
        
        if let decodedFirstName, let decodedLastName {
            firstName = decodedFirstName
            lastName = decodedLastName
        } else if let oldFullName = try container.decodeIfPresent(String.self, forKey: .name) {
            let split = oldFullName.splitFirstAndLastName()
            firstName = split.firstName
            lastName = split.lastName
        } else {
            firstName = ""
            lastName = ""
        }
    }
    
    // CHANGED: encode new fields, optionally also keep old `name`
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(id, forKey: .id)
        try container.encode(firstName, forKey: .firstName)
        try container.encode(lastName, forKey: .lastName)
        try container.encode(fullName, forKey: .name) // optional compatibility field
        try container.encode(email, forKey: .email)
        try container.encode(professionalTitle, forKey: .professionalTitle)
        try container.encodeIfPresent(profileImageUrl, forKey: .profileImageUrl)
        
        try container.encodeIfPresent(businessName, forKey: .businessName)
        try container.encodeIfPresent(businessEmail, forKey: .businessEmail)
        try container.encodeIfPresent(addressLine1, forKey: .addressLine1)
        try container.encodeIfPresent(addressLine2, forKey: .addressLine2)
        try container.encodeIfPresent(city, forKey: .city)
        try container.encodeIfPresent(state, forKey: .state)
        try container.encodeIfPresent(zipCode, forKey: .zipCode)
        try container.encodeIfPresent(country, forKey: .country)
        try container.encode(method, forKey: .method)
    }
}
