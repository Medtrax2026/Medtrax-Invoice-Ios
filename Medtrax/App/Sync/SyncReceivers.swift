//
//  SyncReceivers.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 04/03/2026.
//

protocol ConnectivityReceivable: AnyObject {
    func setConnected(_ on: Bool) async
}
