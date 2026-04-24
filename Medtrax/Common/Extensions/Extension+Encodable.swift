//
//  Extension+Encodable.swift
//  MedTrax
//
//  Created by Hamza Hashmi on 27/02/2026.
//

import Foundation
import FirebaseFirestore

extension Encodable {
    
//    func asDictionary() throws -> [String: Any] {
//        let encoder = JSONEncoder()
//        encoder.dateEncodingStrategy = .iso8601
//        let data = try JSONEncoder().encode(self)
//        guard let dictionary = try JSONSerialization.jsonObject(with: data, options: .fragmentsAllowed) as? [String: Any] else {
//            throw NSError(domain: "Decoding Error", code: 0, userInfo: nil)
//        }
//        return dictionary
//    }
    
    func asDictionary(using encoder: Firestore.Encoder = Firestore.Encoder()) throws -> [String : Any] {
        let dictionary = try encoder.encode(self)
        return dictionary
    }
}
