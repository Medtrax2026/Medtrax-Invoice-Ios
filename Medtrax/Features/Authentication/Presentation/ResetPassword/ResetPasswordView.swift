//
//  ResetPasswordView.swift
//  MedTrax
//
//  Created by Hadi on 25/02/2026.
//

import SwiftUI

struct ResetPasswordView: View {
    
    @EnvironmentObject private var container: AppContainer
    
    var body: some View {
        ResetPasswordViewBody(vm: ResetPasswordViewModel(authRepo: container.authRepo))
    }
}


struct ResetPasswordViewBody: View {
    
    @StateObject var vm: ResetPasswordViewModel
    @FocusState private var focusedField: AnyHashable?
    @EnvironmentObject private var router: Router
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        AppBackgroundView {
            ZStack {
                VStack {
                    ZStack {
                        BackButtonTitle(title: "")
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Image(.appLogoBlue)
                            .padding(.top, 15)
                        
                    }
                    .padding(.bottom, 28)

                    Group {
                        Text("Reset ")
                            .foregroundStyle(.appBlack)
                        + Text("Password")
                            .foregroundStyle(.appBlue)
                    }
                    .font(.sfRounded(size: 30, weight: .semibold))
                    .padding(.bottom, 10)
                    
                    Text("Enter your email address and we'll send you a reset link")
                        .font(.sfRounded(size: 14, weight: .regular))
                        .foregroundStyle(.appGray)
                        .multilineTextAlignment(.center)
                        .padding(.bottom, 30)
                    
                    CustomTextField<AuthenticationField>(
                        title: "Email",
                        placeholder: "Enter your Email",
                        text: $vm.email,
                        keyboardType: .emailAddress,
                        field: .email,
                        focusedField: $focusedField,
                        errorText: vm.visibleError(for: .email),
                        submitLabel: .done
                    )
                    .textInputAutocapitalization(.never)
                    .onChange(of: vm.email) { _, _ in
                        if vm.visibleError(for: .email) != nil {
                            _ = vm.validate(.email)
                        }
                    }
                    
                    Spacer()
                    
                    AppButton(text: "Send Reset Link", image: .arrowRight, isLoading: vm.isSubmitting, action: {
                        Task { await vm.sendResetLink() }
                    })
                    .disabled(vm.isSendDisabled)
                    .opacity(vm.isSendDisabled ? 0.5 : 1)
                    .padding(.bottom, 30)
                }
                .padding(.horizontal, 30)
                .ignoresSafeArea(.keyboard)
                
                if vm.showPopUp {
                    Color.black.opacity(0.6)
                        .ignoresSafeArea()
                    
                    CustomPopUp(
                        value: .resetPassword(email: vm.email.trimmed()),
                        buttonAction: router.popToRootOnBoarding,
                    )
                    .padding(.horizontal, 35)
                }
            }
        }
    }
}
