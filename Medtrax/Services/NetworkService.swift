//
//  NetworkService.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 04/03/2026.
//

import Foundation
import Network
import Combine

final class NetworkService {

    private let monitor = NWPathMonitor()
    
    private let queue = DispatchQueue(label: "NetworkMonitorQueue")

    // Combine publisher for connectivity changes (true = reachable)
    private let subject = CurrentValueSubject<Bool, Never>(false)
    var publisher: AnyPublisher<Bool, Never> { subject.eraseToAnyPublisher() }

    // Current state you can query synchronously
    private(set) var isConnected: Bool = false
    private(set) var isExpensive: Bool = false // e.g., Cellular / Tethering
    private(set) var supportsDNS: Bool = false
    private(set) var supportsIPv4: Bool = false
    private(set) var supportsIPv6: Bool = false

    init() {
        // Start network monitoring once for app lifetime
        self.start()
    }

    private func start() {
        monitor.pathUpdateHandler = { [weak self] path in
            guard let self else { return }
            let connected = (path.status == .satisfied)
            self.isExpensive = path.isExpensive
            self.supportsDNS = path.supportsDNS
            self.supportsIPv4 = path.supportsIPv4
            self.supportsIPv6 = path.supportsIPv6

            // Publish only changes not duplicates
            if connected != self.isConnected {
                self.isConnected = connected
                self.subject.send(connected)
            }
        }
        monitor.start(queue: queue)
    }

    func stop() {
        monitor.cancel()
    }
}
