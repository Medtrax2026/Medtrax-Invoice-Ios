import SwiftUI
import MessageUI

struct SettingsView: View {
    
    @EnvironmentObject private var container: AppContainer
    
    var body: some View {
        SettingsViewBody(
            vm: SettingsViewModel(
                userRepo: container.userRepo,
                authRepo: container.authRepo,
                session: container.session,
                invoiceRepo: container.invoiceRepo,
                clientRepo: container.clientRepo
            )
        )
    }
}

struct SettingsViewBody: View {
    
    @EnvironmentObject private var router: Router
    
    @StateObject var vm: SettingsViewModel
    @State private var showLogoutAlert = false
    
    @State private var showMailComposer = false
    @State private var showMailUnavailableAlert = false
    
    private let supportEmail = "Medtraxinc@gmail.com"
    
    var body: some View {
        let fullName = "\(vm.firstName) \(vm.lastName)".trimmingCharacters(in: .whitespaces)
        ZStack {
            ScrollView {
                VStack {
                    Text("Settings")
                        .font(.sfRounded(size: 30, weight: .semibold))
                        .foregroundStyle(.appBlack)
                        .padding(.bottom, 27)
                        .padding(.top, 15)
                    
                    SettingsProfileHeader(
                        userName: fullName,
                        userEmail: vm.email,
                        subscriptionPlan: "MedTrax Pro",
                        subDescription: "Active subscription • $29.99/month",
                        selectedImage: nil,
                        imageUrl: vm.imageURL,
                        manageSubAction: {}
                    )
                    .padding(.bottom, 20)
                    
                    VStack(spacing: 20) {
                        SettingsSection(title: "General") {
                            SettingRow(icon: .person, text: "Personal Details", action: {
                                router.pushSettings(route: .editProfile)
                            })
                            SettingRow(icon: .breifcase, text: "Business Information", action: {
                                router.pushSettings(route: .businessInfo)
                            })
                            SettingRow(icon: .twoPerson, text: "Clients", action: {
                                router.pushSettings(route: .clients(showBackButton: true))
                            })
                        }
                        
                        SettingsSection(title: "Security") {
                            SettingRow(icon: .lock, text: "Change Password", action: {
                                router.pushSettings(route: .changePassword(email: vm.email))
                            })
                            SettingRow(icon: .shield, text: "Privacy Support", action: {
                                router.pushSettings(route: .privacySupport)
                            })
                            SettingRow(icon: .mail, text: "Contact Support", action: {
                                //                                router.pushSettings(route: .contactSupport)
                                openSupportMail()
                            })
                        }
                        
                        SettingsSection(title: "Connection") {
                            SettingRow(icon: .doorExit, text: "Log Out", isTextRed: true, action: { showLogoutAlert = true })
                            
                            SettingRow(icon: .exclamationMark, text: "Delete Account", isTextRed: true , isDeleteButton: true, action: { vm.showDeletePopup = true })
                        }
                    }
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 80)
            }
            
            if showLogoutAlert {
                Color.black.opacity(0.45)
                    .ignoresSafeArea()
                RedPopUp(
                    image: .exclamationMark,
                    title: "Log Out?",
                    subtitle: "Are you sure you want to log out?",
                    buttonText: "Log Out",
                    onCancel: { showLogoutAlert = false },
                    action: {
                        vm.signOut()
                        router.popToRootOnBoarding()
                    }
                )
            }
            
            if vm.isLoading {
                ProgressView()
            }
            
            if vm.showDeletePopup {
                Color.black.opacity(0.45)
                    .ignoresSafeArea()
                    .onTapGesture { vm.showDeletePopup = false }
                
                RedPopUp(
                    image: .exclamationMark,
                    title: "Delete Account",
                    subtitle: "This action cannot be undone. This will permanently delete your account.",
                    buttonText: "Yes, delete it",
                    onCancel: { vm.showDeletePopup = false },
                    action: {
                        vm.showDeletePopup = false
                        vm.deleteAccount(success: vm.signOut)
                    }
                )
            }
        }
        .sheet(isPresented: $showMailComposer) {
            MailComposerView(
                recipients: [supportEmail],
                subject: "Support Request",
                body: "",
                onFinish: nil
            )
        }
        .alert("Mail Not Available", isPresented: $showMailUnavailableAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Please set up a Mail account on your device to send email.")
        }
    }
    
    private func openSupportMail() {
        if MFMailComposeViewController.canSendMail() {
            showMailComposer = true
        } else {
            showMailUnavailableAlert = true
        }
    }
}
