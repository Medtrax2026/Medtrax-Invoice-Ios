//
//  ShareItem.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 24/03/2026.
//

import Foundation

struct ShareItem: Identifiable {
    var id: String { url.absoluteString }
    var url: URL
}
