//
//  NetworkContextAdapter.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 04/03/2026.
//


import Combine
import Foundation

final class NetworkContextAdapter: NetworkContextProviding {
    
    let service: NetworkService
    
    var isConnectedPublisher: AnyPublisher<Bool, Never> {
        service.publisher
            .removeDuplicates()
            .eraseToAnyPublisher()
    }
    
    var isConnected: Bool { service.isConnected } // if you have it; otherwise track in adapter
    
    init(service: NetworkService) {
        self.service = service
    }
}
