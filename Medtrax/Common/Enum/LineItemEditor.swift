//
//  LineItemEditor.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 13/03/2026.
//


enum LineItemEditor: Hashable {
    case add
    case edit(selectedItemIndex: Int)
    case createInvoice
    
    var navTitle: String {
        switch self {
        case .add, .createInvoice:
            "Add Line Item"
        case .edit:
            "Edit Line Item"
        }
    }
    var buttonTitle: String {
        switch self {
        case .add, .createInvoice:
            "Continue"
            
        case .edit:
            "Save Changes"
        }
    }
}
