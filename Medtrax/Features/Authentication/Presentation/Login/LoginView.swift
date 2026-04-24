//
//  LoginView.swift
//  MedTrax
//
//  Created by Hadi on 25/02/2026.
//

import SwiftUI

struct LoginView: View {
    
    @EnvironmentObject private var container: AppContainer
    
    var body: some View {
        LoginViewBody(
            vm: LoginViewModel(
                authRepo: container.authRepo,
                userRepo: container.userRepo
            )
        )
    }
}


struct LoginViewBody: View {
    
    @StateObject var vm: LoginViewModel
    
    @StateObject private var am = AlertManager.shared
    
    @FocusState private var focusedField: AnyHashable?
    
    @AppStorage("rememberMe") private var rememberMe: Bool = Constants.rememberMe
    
    @EnvironmentObject private var router: Router
    
    let submitOrder = [
        focusID(AuthenticationField.email),
        focusID(AuthenticationField.password)
    ]
    
    var body: some View {
        NavigationStack(path: $router.onboardingPath) {
            AppBackgroundView {
                VStack {
                    Image(.appLogoBlue)
                        .padding(.bottom, 30)
                        .padding(.top, 15)
                    
                    Group {
                        Text("Welcome ")
                            .foregroundStyle(.appBlack)
                        
                        + Text("Back!")
                            .foregroundStyle(.appBlue)
                        
                    }
                    .font(.sfRounded(size: 30, weight: .semibold))
                    .padding(.bottom, 30)
                    
                    VStack(spacing: 20) {
                        CustomTextField<AuthenticationField>(
                            title: "Email",
                            placeholder: "Enter your Email",
                            text: $vm.email,
                            keyboardType: .emailAddress,
                            field: .email,
                            focusedField: $focusedField,
                            errorText: vm.visibleError(for: .email),
                            submitLabel: .next
                        )
                        .textInputAutocapitalization(.never)
                        .onChange(of: vm.email) { _, _ in
                            // if user already saw error, keep it updated while typing
                            if vm.visibleError(for: .email) != nil { _ = vm.validate(.email) }
                        }
                        .onChange(of: vm.email) { _, _ in
                            if vm.visibleError(for: .email) != nil {
                                _ = vm.validate(.email)
                            }
                        }
                        
                        CustomSecureField<AuthenticationField>(
                            title: "Password",
                            placeholder: "Enter your Password",
                            text: $vm.password,
                            field: .password,
                            focusedField: $focusedField,
                            errorText: vm.visibleError(for: .password),
                            submitLabel: .done
                        )
                        .onChange(of: vm.password) { _, _ in
                            if vm.visibleError(for: .password) != nil { _ = vm.validate(.password) }
                        }
                    }
                    .padding(.bottom, 20)
                    
                    HStack {
                        HStack {
                            Button {
                                rememberMe.toggle()
                            } label: {
                                if rememberMe {
                                    Image(systemName: "checkmark.square.fill")
                                        .resizable()
                                        .foregroundStyle(.appBlue)
                                        .frame(width: 16, height: 16)
                                }
                                else {
                                    Image(systemName: "square")
                                        .resizable()
                                        .foregroundStyle(.appBlue)
                                        .frame(width: 16, height: 16)
                                }
                                
                                
                                Text("Keep me signed in")
                                    .font(.sfRounded(size: 12, weight: .regular))
                                    .foregroundStyle(.appBlack)
                            }
                        }
                        
                        Spacer()
                        
                        Button {
                            router.pushOnboarding(.resetPassword)
                        } label: {
                            Text("Forgot Password?")
                                .font(.sfRounded(size: 12, weight: .semibold))
                                .foregroundStyle(.appRed)
                        }
                    }
                    .padding(.bottom, 30)
                    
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
                            Task { await vm.signInWithGoogle(success: { router.pushOnboarding(.signUp)}) }
                        })
                        
                        SocialButtons(text: "Apple", image: .apple, action: {
                            Task { await vm.signInWithApple(success: { router.pushOnboarding(.signUp)}) }
                        })
                    }
                    
                    Spacer()
                    
                    AppButton(text: "Login", image: .arrowEnter, isLoading: vm.isSubmitting, action: {
                        Task {
                            await vm.signIn(rememberMe: rememberMe)
                        }
                    })
                    .padding(.bottom, 20)
                    
                    HStack {
                        Text("Don’t have an account?")
                            .foregroundStyle(.appBlack)
                            .font(.sfRounded(size: 14, weight: .regular))
                        
                        Button {
                            router.pushOnboarding(.signUp)
                        } label: {
                            Text("Sign up")
                                .foregroundStyle(.appBlue)
                                .font(.sfRounded(size: 14, weight: .semibold))
                        }
                    }
                }
                .padding(.horizontal, 30)
                .ignoresSafeArea(.keyboard)
            }
            .ignoresSafeArea(.keyboard)
            .navigationDestination(for: OnboardingRoute.self, destination: { route in
                switch route {
                case .signUp:
                    SignUpView()
                case .resetPassword:
                    ResetPasswordView()
                }
            })
            .focusSubmitNavigation(focusedField: $focusedField, order: submitOrder)
        }
        .alert(am.message, isPresented: $am.isPresented) {
            
        }
    }
}
