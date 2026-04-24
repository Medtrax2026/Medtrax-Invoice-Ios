//
//  AuthContextAdapter.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 08/03/2026.
//

import Combine
import Foundation

final class AuthContextAdapter: AuthContextProviding {
    
    let service: AuthRepository
    
    var isLoggedInPublisher: AnyPublisher<Bool, Never> {
        service.publisher
            //.removeDuplicates()
            .eraseToAnyPublisher()
    }
    
    var isLoggedIn: Bool { service.isLoggedIn }
    
    init(service: AuthRepository) {
        self.service = service
    }
}
