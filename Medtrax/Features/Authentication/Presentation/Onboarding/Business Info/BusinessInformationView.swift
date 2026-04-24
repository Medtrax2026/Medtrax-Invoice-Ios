//
//  BusinessInformationView.swift
//  MedTrax
//
//  Created by Hadi on 26/02/2026.
//

import SwiftUI

struct BusinessInformationView: View {
    @EnvironmentObject private var container: AppContainer
    var body: some View {
        BusinessInformationViewBody(
            viewModel: BusinessInformationViewModel(userRepo: container.userRepo)
        )
    }
}

struct BusinessInformationViewBody: View {
    
    @FocusState private var focusedField: AnyHashable?
    @StateObject  var viewModel: BusinessInformationViewModel
    let submitOrder = [
        focusID(AuthenticationField.businessName),
        focusID(AuthenticationField.businessEmail),
        focusID(AuthenticationField.addressLine1),
        focusID(AuthenticationField.addressLine2),
        focusID(AuthenticationField.city),
        focusID(AuthenticationField.state),
        focusID(AuthenticationField.zipCode),
    ]
    
    //    init(userRepo: UserRepository) {
    //        _viewModel = StateObject(wrappedValue: BusinessInformationViewModel(userRepo: userRepo))
    //    }
    
    var body: some View {
        
        KeyboardAwareScrollView(focusedField: $focusedField, bottomPadding: 0) { _ in
            VStack {
                ZStack {
                    Image(.appLogoBlue)
                    
                    Button {
                        viewModel.skip()
                    } label: {
                        HStack(spacing: 4) {
                            Text("Skip")
                                .font(.sfRounded(size: 16, weight: .medium))
                            
                            Image(.play)
                        }
                        .foregroundStyle(.blue)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .foregroundStyle(.lightGray.opacity(0.5))
                        )
                    }
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.horizontal, 20)
                }
                .padding(.bottom, 30)
                
                VStack {
                    Group {
                        Text("Business ")
                            .foregroundStyle(.appBlack)
                        
                        + Text("Information")
                            .foregroundStyle(.appBlue)
                    }
                    .font(.sfRounded(size: 30, weight: .semibold))
                    .padding(.bottom, 10)
                    
                    Text("This information will appear on your invoices.")
                        .font(.sfRounded(size: 14, weight: .regular))
                        .foregroundStyle(.appGray)
                        .padding(.bottom, 30)
                    
                    VStack(spacing: 20) {
                        
                        CustomTextField<AuthenticationField>(
                            title: "Business Name",
                            placeholder: "e.g. Smith Anesthesia LLC",
                            text: $viewModel.businessName,
                            field: .businessName,
                            focusedField: $focusedField,
                            submitLabel: .next
                        )
                        
                        CustomTextField<AuthenticationField>(
                            title: "Business Email",
                            placeholder: "billing@yourpractice.com",
                            text: $viewModel.businessEmail,
                            contentType: .emailAddress,
                            keyboardType: .emailAddress,
                            field: .businessEmail,
                            focusedField: $focusedField,
                            submitLabel: .next
                        )
                        .textInputAutocapitalization(.never)
                        
                        CustomTextField<AuthenticationField>(
                            title: "Address Line 1",
                            placeholder: "",
                            text: $viewModel.addressLine1,
                            field: .addressLine1,
                            focusedField: $focusedField,
                            submitLabel: .next
                        )
                        
                        CustomTextField<AuthenticationField>(
                            title: "Address Line 2",
                            placeholder: "",
                            text: $viewModel.addressLine2,
                            field: .addressLine2,
                            focusedField: $focusedField,
                            submitLabel: .next
                        )
                        
                        VStack(spacing: 10) {
                            HStack(spacing: 10) {
                                CustomTextField<AuthenticationField>(
                                    title: "City",
                                    placeholder: "",
                                    text: $viewModel.city,
                                    field: .city,
                                    focusedField: $focusedField,
                                    submitLabel: .next
                                )
                                
                                CustomTextField<AuthenticationField>(
                                    title: "State",
                                    placeholder: "",
                                    text: $viewModel.state,
                                    field: .state,
                                    focusedField: $focusedField,
                                    submitLabel: .next
                                )
                            }
                            
                            HStack {
                                CustomTextField<AuthenticationField>(
                                    title: "ZIP Code",
                                    placeholder: "",
                                    text: $viewModel.zipCode,
                                    keyboardType: .numberPad,
                                    field: .zipCode,
                                    focusedField: $focusedField,
                                    submitLabel: .done
                                )
                                
                                CountryMenu(title: "Country", selected: $viewModel.country)
                            }
                            .padding(.bottom, 5)
                            
                            Text("If you bill as an individual, you may leave this section blank.")
                                .font(.sfRounded(size: 14, weight: .regular))
                                .foregroundStyle(.appBlue)
                                .frame(maxWidth: .infinity)
                                .padding(14)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(.appBlue.opacity(0.1))
                                )
                        }
                    }
                    .padding(.bottom, 22)
                    
                    AppButton(text: "Save & Continue", image: .arrowRight, isLoading: viewModel.isLoading) {
                        Task { await viewModel.saveAndContinue() }
                    }
                }
                .padding(.bottom, 30)
                .padding(.horizontal, 30)
            }
        }
        .dismissKeyboardOnTap()
        .focusSubmitNavigation(focusedField: $focusedField, order: submitOrder)
    }
}
