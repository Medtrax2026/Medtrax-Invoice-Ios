//
//  CustomPopupCase.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 12/03/2026.
//

import Foundation
import DeveloperToolsSupport

enum CustomPopupCase {
    case resetPassword(email: String)
    case resetPasswordSettings(email: String)
    case signup
    case invoiceSummaryDetail
    case changePassword
    case addLineItems
    
    var text: String {
        switch self {
        case .resetPassword, .resetPasswordSettings:
            "Check Your "
        case .signup:
            "Account Created "
        case .invoiceSummaryDetail, .addLineItems:
            "Invoice "
        case .changePassword:
            "Password Changed "
        }
    }
    
    var highlightText: String {
        switch self {
        case .resetPassword, .resetPasswordSettings:
            "Email"
        case .signup, .changePassword:
            "Successfully"
        case .invoiceSummaryDetail, .addLineItems:
            "Saved"
        }
    }
    
    var description: String {
        switch self {
        case .resetPassword:
            "We've sent a password reset link to "
        case .resetPasswordSettings:
            "You can update your password using this link sent to "
        case .signup:
            "Your account has been created."
        case .invoiceSummaryDetail:
            "Your invoice has been successfully saved."
        case .changePassword:
            "Your password has been changed"
        case .addLineItems:
            "Your invoice has been successfully saved."
        }
    }
    
    var highlightDescription: String {
        switch self {
        case .resetPassword(let email), .resetPasswordSettings(email: let email):
            return email
        case .signup, .invoiceSummaryDetail, .changePassword, .addLineItems:
            return ""
        }
    }
    
    var buttonText: String {
        switch self {
        case .resetPassword, .resetPasswordSettings, .invoiceSummaryDetail, .addLineItems:
            "Okay"
//            "Return to home"
        case .signup:
            "Continue"
        case .changePassword:
            "Okay"
        }
    }
    
    var buttonImage: ImageResource {
        switch self {
        case .resetPasswordSettings, .invoiceSummaryDetail, .addLineItems:
                .arrowRight
        case .resetPassword, .signup, .changePassword:
                .checkmarkCircleWhite
        }
    }
}
