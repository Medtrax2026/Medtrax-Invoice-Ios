import SwiftUI

struct EditProfileView: View {

    @EnvironmentObject private var container: AppContainer

    var body: some View {
        EditProfileViewBody(
            userRepo: container.userRepo,
            session: container.session
        )
    }
}

struct EditProfileViewBody: View {
    
    @StateObject private var vm: EditProfileViewModel
    @FocusState private var focusedField: AnyHashable?
    @Environment(\.dismiss) var dismiss
    
    init(userRepo: UserRepository, session: SessionStore) {
        _vm = StateObject(
            wrappedValue: EditProfileViewModel(
                userRepo: userRepo,
                session: session
            )
        )
    }
    
    var body: some View {
        AppBackgroundView {
            VStack {
                BackButtonTitle(title: "Account Information")
                    .padding(.bottom, 30)
                
                KeyboardAwareScrollView(focusedField: $focusedField, bottomPadding: 350) { _ in
                    CircleImagePicker(selectedImage: vm.selectedImage, imageURL: vm.imageURL) { selectedImage in
                        vm.selectedImage = selectedImage
                    }
                    .padding(.bottom, 30)
                    
                    VStack(spacing: 20) {
                        CustomTextField<AuthenticationField>(
                            title: "First name",
                            placeholder: "Enter your First name",
                            text: $vm.firstName,
                            field: .firstName,
                            focusedField: $focusedField,
                        )
                        
                        CustomTextField<AuthenticationField>(
                            title: "Last name",
                            placeholder: "Enter your Last name",
                            text: $vm.lastName,
                            field: .lastName,
                            focusedField: $focusedField,
                        )
                        
                        CustomTextField<AuthenticationField>(
                            title: "Email",
                            placeholder: "",
                            text: $vm.email,
                            isDisabled: true,
                            field: .email,
                            focusedField: $focusedField
                        )
                        
                        DropdownTextField(
                            title: "Professional Title",
                            placeholder: "Professional Title",
                            text: $vm.professionalTitle,
                            options: ["CRNA", "MD", "DO", "NP", "PA", "RN", "Other"],
                            errorText: nil,
                            onTextChanged: {_ in },
                            focusID: AnyHashable(AuthenticationField.professionalTitle), // UPDATED
                            focusedField: $focusedField
                        )
                        
                    }
                }
            }
            .scrollIndicators(.hidden)
            .overlay(alignment: .bottom, content: {
                AppButton(text: "Save Changes", image: .checkmarkCircleWhite, isLoading: vm.isLoading) {
                    vm.update(success: dismiss.callAsFunction)
                }
                .padding(.bottom, 30)
            })
            .padding(.horizontal, 30)
        }
    }
}
