//
//  Extension+Date.swift
//  Medtrax
//
//  Created by Hammad on 09/03/2026.
//

import Foundation


import Foundation

extension Date {
    func stripTime() -> Date {
        Calendar.current.startOfDay(for: self)
    }
    
    func shortDate() -> String {
        let f = DateFormatter()
        f.dateFormat = "MMM d, yyyy"
        return f.string(from: self)
    }
}
