//
//  AppSyncCoordinator.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 04/03/2026.
//


import Foundation
import Combine

final class AppSyncCoordinator {
    
    private let networkContext: NetworkContextProviding
    private let authContext: AuthContextProviding
    
    private let invoiceRepo: InvoiceRepository
    private let clientRepo: ClientRepository
    private let userRepo: UserRepository
    
    private var timer: Timer! = nil
    private var bag = Set<AnyCancellable>()
    private var isLoggedIn = false
        
    init(
        networkContext: NetworkContextProviding,
        authContext: AuthContextProviding,
        invoiceRepo: InvoiceRepository,
        clientRepo: ClientRepository,
        userRepo: UserRepository
    ) {
        self.networkContext = networkContext
        self.authContext = authContext
        self.userRepo = userRepo
        self.invoiceRepo = invoiceRepo
        self.clientRepo = clientRepo
        self.start()
    }
    
    deinit {
        self.stopTimer()
    }
    
    private func start() {
        
        authContext.isLoggedInPublisher
            .removeDuplicates()
            .receive(on: DispatchQueue.global(qos: .background))
            .sink { [weak self] isLoggedIn in
                self?.isLoggedIn = isLoggedIn
                if isLoggedIn {
                    Task { await self?.postNetworkChangeNotification(connected: true) }
                }
            }
            .store(in: &bag)
        
        networkContext.isConnectedPublisher
            .removeDuplicates()
            .receive(on: DispatchQueue.global(qos: .background))
            .sink { [weak self] connected in
                guard let self else { return }
                Task {
                    await self.postNetworkChangeNotification(connected: connected)
                }
            }
            .store(in: &bag)
    }
    
    private func postNetworkChangeNotification(connected: Bool) async {
        guard isLoggedIn else { return }
        await withTaskGroup(of: Void.self) { [weak self] tg in
            tg.addTask { await self?.invoiceRepo.setConnected(connected)  }
            tg.addTask { await self?.clientRepo.setConnected(connected)  }
            await tg.waitForAll()
        }
        if !Constants.didMigrateToRealm {
            Constants.didMigrateToRealm = true
        }
    }
    
    func startTimer() {
        guard self.timer == nil else { return }
        self.timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true, block: { [weak self] _ in
            guard let self = self else { return }
            Task {
                await self.postNetworkChangeNotification(connected: self.networkContext.isConnected)
            }
        })
    }
    
    func stopTimer() {
        self.timer?.invalidate()
        self.timer = nil
    }
}
