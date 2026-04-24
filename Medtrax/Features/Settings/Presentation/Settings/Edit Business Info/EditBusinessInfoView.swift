//
//  EditBusinessView.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 06/03/2026.
//

import SwiftUI

struct EditBusinessInfoView: View {
    
    @EnvironmentObject private var container: AppContainer
    
    var body: some View {
        EditBusinessInfoViewBody(
            vm: EditBusinessInfoViewModel(
                userRepo: container.userRepo,
                session: container.session
            )
        )
    }
}


struct EditBusinessInfoViewBody: View {
    
    @StateObject var vm: EditBusinessInfoViewModel
    
    @Environment(\.dismiss) var dismiss
    
    @FocusState private var focusedField: AnyHashable?
    
    let submitOrder = [
        focusID(AuthenticationField.businessName),
        focusID(AuthenticationField.businessEmail),
        focusID(AuthenticationField.addressLine1),
        focusID(AuthenticationField.addressLine2),
        focusID(AuthenticationField.city),
        focusID(AuthenticationField.state),
        focusID(AuthenticationField.zipCode),
    ]
    
    var body: some View {
        KeyboardAwareScrollView(focusedField: $focusedField, bottomPadding: focusedField == nil ? 0 : 300) { _ in
            AppBackgroundView {
                VStack {
                    BackButtonTitle(title: "Business Information")
                        .padding(.bottom, 30)
                    
                    VStack (spacing: 20) {
                        CustomTextField<AuthenticationField>(
                            title: "Business Name",
                            placeholder: "e.g. Smith Anesthesia LLC",
                            text: $vm.businessName,
                            field: .businessName,
                            focusedField: $focusedField,
                            submitLabel: .next
                        )
                        
                        CustomTextField<AuthenticationField>(
                            title: "Business Email",
                            placeholder: "billing@yourpractice.com",
                            text: $vm.businessEmail,
                            keyboardType: .emailAddress,
                            field: .businessEmail,
                            focusedField: $focusedField,
                            submitLabel: .next
                        )
                        .textInputAutocapitalization(.never)
                        
                        CustomTextField<AuthenticationField>(
                            title: "Address Line 1",
                            placeholder: "",
                            text: $vm.addressLine1,
                            field: .addressLine1,
                            focusedField: $focusedField,
                            submitLabel: .next
                        )
                        
                        CustomTextField<AuthenticationField>(
                            title: "Address Line 2",
                            placeholder: "",
                            text: $vm.addressLine2,
                            field: .addressLine2,
                            focusedField: $focusedField,
                            submitLabel: .next
                        )
                        
                        VStack(spacing: 20) {
                            HStack(spacing: 10) {
                                CustomTextField<AuthenticationField>(
                                    title: "City",
                                    placeholder: "",
                                    text: $vm.city,
                                    field: .city,
                                    focusedField: $focusedField,
                                    submitLabel: .next
                                )
                                
                                CustomTextField<AuthenticationField>(
                                    title: "State",
                                    placeholder: "",
                                    text: $vm.state,
                                    field: .state,
                                    focusedField: $focusedField,
                                    submitLabel: .next
                                )
                            }
                            
                            HStack {
                                CustomTextField<AuthenticationField>(
                                    title: "ZIP Code",
                                    placeholder: "",
                                    text: $vm.zipCode,
                                    field: .zipCode,
                                    focusedField: $focusedField,
                                    submitLabel: .done
                                )
                                
                                CountryMenu(title: "Country", selected: $vm.country)
                            }
                        }
                        .padding(.bottom, 40)
                        
                        AppButton(text: "Save Changes", image: .checkmarkCircleWhite, isLoading: vm.isLoading, action: {
                            vm.updateBusinessInfo(success: dismiss.callAsFunction)
                        })
                        .padding(.bottom, 30)
                    }
                }
                .padding(.horizontal, 30)
            }
        }
        .focusSubmitNavigation(focusedField: $focusedField, order: submitOrder)
    }
}
