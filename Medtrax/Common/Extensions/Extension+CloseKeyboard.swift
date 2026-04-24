//
//  Extension+CloseKeyboard.swift
//  Medtrax
//
//  Created by Hammad on 05/03/2026.
//

import UIKit

extension UIApplication {
    static func closeKeyboard() {
        shared.sendAction(#selector(UIResponder.resignFirstResponder),to: nil ,from: nil ,for: nil)
    }
}
