//
//  ChangePasswordView.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 06/03/2026.
//

import SwiftUI

struct ChangePasswordView: View {
    
    @EnvironmentObject private var container: AppContainer
    
    let email: String
    
    var body: some View {
        ChangePasswordBody(
            vm: ChangePasswordViewModel(
                authRepo: container.authRepo,
                email: email
            )
        )
    }
}

private struct ChangePasswordBody: View {
    
    @Environment(\.dismiss) var dismiss
    
    @StateObject var vm: ChangePasswordViewModel
    
    @FocusState private var focusedField: AnyHashable?
    
    var body: some View {
        AppBackgroundView {
            ZStack {
                VStack {
                    
                    BackButtonTitle(title: "Change Password")
                        .padding(.bottom, 30)
                    
                    VStack(alignment: .leading, spacing: 20) {
                        CustomSecureField<AuthenticationField>(
                            title: "Current Password",
                            placeholder: "Enter your current password",
                            text: $vm.oldPassword,
                            field: .password,
                            focusedField: $focusedField,
                            errorText: vm.currentPasswordError
                        )
                        .onChange(of: vm.oldPassword) { oldValue, newValue in
                            if vm.visibleError(for: .password) != nil {
                                vm.validate(field: .password)
                            }
                        }
                        
                        Button {
                            vm.sendPasswordResetLink()
                        } label: {
                            Text("Forgot Password?")
                                .font(.sfRounded(size: 12, weight: .semibold))
                                .foregroundStyle(.appBlue)
                        }
                        
                        CustomSecureField<AuthenticationField>(
                            title: "New Password",
                            placeholder: "Enter your new password",
                            text: $vm.newPassword,
                            field: .password,
                            focusedField: $focusedField,
                            errorText: vm.newPasswordError
                        )
                        .onChange(of: vm.newPassword) { oldValue, newValue in
                            if vm.visibleError(for: .newPassword) != nil || vm.visibleError(for: .confirmPassword) != nil {
                                vm.validate(field: .newPassword)
                            }
                        }
                        
                        CustomSecureField<AuthenticationField>(
                            title: "Confirm New Password",
                            placeholder: "Confirm your new password",
                            text: $vm.confirmPassword,
                            field: .password,
                            focusedField: $focusedField,
                            errorText: vm.confirmPasswordError
                        )
                        .onChange(of: vm.confirmPassword) { oldValue, newValue in
                            if vm.visibleError(for: .confirmPassword) != nil || vm.visibleError(for: .newPassword) != nil {
                                vm.validate(field: .confirmPassword)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    AppButton(text: "Save Changes", image: .checkmarkCircleWhite, isLoading: vm.loading, action: {
                        vm.save()
                    })
                }
                .padding(.horizontal, 30)
                
                if let value = vm.popupCase {
                    Color.black
                        .opacity(0.6)
                        .ignoresSafeArea()
                    
                    CustomPopUp(
                        value: value,
                        buttonAction: {
                            dismiss()
                        }
                    )
                    .padding(.horizontal, 30)
                }
            }
        }
    }
}
