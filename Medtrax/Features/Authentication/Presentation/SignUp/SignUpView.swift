//
//  SignUpView.swift
//  MedTrax
//
//  Created by Hadi on 25/02/2026.
//

import SwiftUI


struct SignUpView: View {
    
    @EnvironmentObject private var container: AppContainer
    
    var body: some View {
        SignUpViewBody(
            vm: SignUpViewModel(
                authRepo: container.authRepo,
                userRepo: container.userRepo
            )
        )
    }
}

struct SignUpViewBody: View {
    
    @StateObject var vm: SignUpViewModel
    
    @FocusState private var focusedField: AnyHashable?
    
    @Environment(\.dismiss) private var dismiss
    
    let submitOrder = [
        focusID(AuthenticationField.firstName),
        focusID(AuthenticationField.lastName),
        focusID(AuthenticationField.email),
        focusID(AuthenticationField.password),
        focusID(AuthenticationField.confirmPassword),
    ]
    
    var body: some View {
        ZStack {
            
            KeyboardAwareScrollView(focusedField: $focusedField, bottomPadding: 0) { _ in
                AppBackgroundView {
                    
                    VStack {
                        ZStack {
                            
                            Button(action: dismiss.callAsFunction) {
                                Image(.backArrow)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            
                            Image(.appLogoBlue)
                        }
                        .padding(.bottom, 30)
                        .padding(.top, 15)
                        
                        Group {
                            Text("Create your ")
                                .foregroundStyle(.appBlack)
                            
                            + Text("Account")
                                .foregroundStyle(.appBlue)
                            
                        }
                        .font(.sfRounded(size: 30, weight: .semibold))
                        .padding(.bottom, 30)
                        
                        VStack(spacing: 20) {
                            
                            CustomTextField<AuthenticationField>(
                                title: "First name",
                                placeholder: "Enter your First name",
                                text: $vm.firstName,
                                field: .firstName,
                                focusedField: $focusedField,
                                errorText: vm.visibleError(for: .firstName),
                                submitLabel: .next
                            )
                            .onChange(of: vm.firstName) { _, _ in
                                if vm.visibleError(for: .firstName) != nil {
                                    _ = vm.validate(.firstName)
                                }
                            }
                            
                            CustomTextField<AuthenticationField>(
                                title: "Last name",
                                placeholder: "Enter your Last name",
                                text: $vm.lastName,
                                field: .lastName,
                                focusedField: $focusedField,
                                errorText: vm.visibleError(for: .lastName),
                                submitLabel: .next
                            )
                            .onChange(of: vm.lastName) { _, _ in
                                if vm.visibleError(for: .lastName) != nil {
                                    _ = vm.validate(.lastName)
                                }
                            }
                            
                            CustomTextField<AuthenticationField>(
                                title: "Email",
                                placeholder: "Enter your email",
                                text: $vm.email,
                                keyboardType: .emailAddress,
                                field: .email,
                                focusedField: $focusedField,
                                errorText: vm.visibleError(for: .email),
                                submitLabel: .next
                            )
                            .textInputAutocapitalization(.never)
                            .disabled(vm.isEmailDisabled)
                            .onChange(of: vm.email) { _, _ in
                                if vm.visibleError(for: .email) != nil {
                                    _ = vm.validate(.email)
                                }
                            }
                            
                            DropdownTextField(
                                title: "Professional Title",
                                placeholder: "Professional Title",
                                text: $vm.professionalTitle,
                                options: ["CRNA", "MD", "DO", "NP", "PA", "RN", "Other"],
                                errorText: vm.visibleError(for: .professionalTitle),
                                onTextChanged: { _ in
                                    if vm.visibleError(for: .professionalTitle) != nil {
                                        _ = vm.validate(.professionalTitle)
                                    }
                                }
                            )
                            
                            if !vm.isSocialSignUpMode {
                                
                                CustomSecureField<AuthenticationField>(
                                    title: "Password",
                                    placeholder: "Enter your password",
                                    text: $vm.password,
                                    field: .password,
                                    focusedField: $focusedField,
                                    errorText: vm.visibleError(for: .password),
                                    submitLabel: .next
                                )
                                .onChange(of: vm.password) { _, _ in
                                    if vm.visibleError(for: .password) != nil {
                                        _ = vm.validate(.password)
                                    }
                                }
                                
                                CustomSecureField<AuthenticationField>(
                                    title: "Confirm Password",
                                    placeholder: "Confirm password",
                                    text: $vm.confirmPassword,
                                    field: .confirmPassword,
                                    focusedField: $focusedField,
                                    errorText: vm.visibleError(for: .confirmPassword),
                                    submitLabel: .done
                                )
                                .onChange(of: vm.confirmPassword) { _, _ in
                                    if vm.visibleError(for: .confirmPassword) != nil {
                                        _ = vm.validate(.confirmPassword)
                                    }
                                }
                                
                                if vm.shouldShowPasswordToast {
                                    ToastMsg()
                                }
                            }
                        }
                        
                        
                        AppButton(text: "Create your Account", image: .personAdd, isLoading: vm.isLoading, action: {
                            Task { await vm.signUp() }
                        })
                        .padding(.bottom, 20)
                        .padding(.top, 20)
                        
                        if !vm.showSocialButton {
                            HStack(spacing: 8) {
                                Rectangle()
                                    .frame(height: 1)
                                    .foregroundStyle(LinearGradient(colors: [.appGray, .white.opacity(0)], startPoint: .trailing, endPoint: .leading))
                                
                                
                                Text("or with")
                                    .font(.sfRounded(size: 14, weight: .regular))
                                    .foregroundStyle(.appGray)
                                
                                Rectangle()
                                    .frame(height: 1)
                                    .foregroundStyle(LinearGradient(colors: [.appGray, .white.opacity(0)], startPoint: .leading, endPoint: .trailing))
                                
                            }
                            .padding(.bottom, 30)
                            
                            HStack(spacing: 14) {
                                
                                SocialButtons(text: "Google", image: .google, action: {
                                    Task { await vm.signUpWithGoogle() }
                                })
                                
                                SocialButtons(text: "Apple", image: .apple, action: {
                                    Task { await vm.signUpWithApple() }
                                })
                            }
                            .padding(.bottom, 30)
                            
                        }
                        HStack {
                            Text("Do you already have an account?")
                                .font(.sfRounded(size: 14, weight: .regular))
                                .foregroundStyle(.appBlack)
                            
                            Button {
                                dismiss()
                            } label: {
                                Text("Sign In")
                                    .font(.sfRounded(size: 14, weight: .semibold))
                                    .foregroundStyle(.appBlue)
                            }
                        }
                        .padding(.bottom, 20)
                    }
                    .padding(.horizontal, 30)
                }
            }
            if vm.showPopUp {
                Color.black.opacity(0.5).ignoresSafeArea()
                
                CustomPopUp(
                    value: .signup,
                    buttonAction: { vm.onAccountCreatedOkayTapped() }
                )
                .padding(.horizontal, 35)
            }
        }
        .onAppear {
            vm.loadPendingSocialDraftIfNeeded()
        }
        .focusSubmitNavigation(focusedField: $focusedField, order: submitOrder)
    }
}
