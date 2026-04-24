//
//  AuthContextProviding.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 08/03/2026.
//

import Combine
import Foundation

protocol AuthContextProviding {
    var isLoggedInPublisher: AnyPublisher<Bool, Never> { get }
}
