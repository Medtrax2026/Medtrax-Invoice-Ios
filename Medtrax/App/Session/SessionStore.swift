//
//  SessionStore.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 08/03/2026.
//


import Foundation
import Combine

@MainActor
final class SessionStore: ObservableObject {

    @Published private(set) var user: UserModel? = nil
    
    private var bag = Set<AnyCancellable>()
    private let userRepo: UserRepository

    init(userRepo: UserRepository) {
        self.userRepo = userRepo
    }

    /// Call after login success (or on app start if already logged in)
    func start() {
        userRepo.startListener()
        
        userRepo.userPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] user in
                self?.user = user
            }
            .store(in: &bag)
    }

    func stop() {
        userRepo.stopListener()
        user = nil
        bag.removeAll()
    }
}
