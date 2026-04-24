//
//  CircleImagePicker.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 06/03/2026.
//

import SwiftUI

struct CircleImagePicker: View {
    
    @State private var showConfirmationDialog = false
    
    @State var sourceType: UIImagePickerController.SourceType = .photoLibrary
    
    @State var showSheet = false
    
    var selectedImage: UIImage?
    
    var imageURL: String?
    
    var didSelectImage: (UIImage) -> Void
    
    var body: some View {
        
        ZStack {
            
            // Camera Button
            Button {
                showConfirmationDialog = true
            } label: {
                ZStack(alignment: .bottomTrailing) {
                    
                    CircleImageView(size: 133, selectedImage: selectedImage, imageUrl: imageURL)
                    
                    Image(.editPencil)
                        .scaledToFill()
                        .padding(6.5)
                        .background(Circle()
                            .foregroundStyle(.white))
                        .padding(.bottom, 6)
                }
            }
        }
        .confirmationDialog("", isPresented: $showConfirmationDialog, titleVisibility: .hidden) {
                Button("Camera") {
                    sourceType = .camera
                    showSheet = true
                }
            
            Button("Gallery") {
                sourceType = .photoLibrary
                showSheet = true
            }
            
        }
        .sheet(isPresented: $showSheet) {
            ImagePicker(sourceType: sourceType, didSelectImage: didSelectImage)
//            Text("Dummy image Picker")
//                .ignoresSafeArea(.all)
        }
    }
}
