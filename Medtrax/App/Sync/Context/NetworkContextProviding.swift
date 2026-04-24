//
//  NetworkContextProviding.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 04/03/2026.
//


import Combine
import Foundation

protocol NetworkContextProviding {
    var isConnectedPublisher: AnyPublisher<Bool, Never> { get }
    var isConnected: Bool { get }
}