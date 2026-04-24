//
//  StorageManager.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 06/03/2026.
//


import Foundation
import FirebaseStorage
import UIKit

protocol StorageManaging {
    
    func uploadProfileImage(image: UIImage, userID: String) async throws -> URL
}

final class FirebaseStorageManager: StorageManaging {

    private let storage = Storage.storage()

    private let imageRef = Storage.storage().reference().child("users").child("profile_images")

    private var selectedImage: UIImage? = nil

    init() {}

    func uploadProfileImage(image: UIImage, userID: String) async throws -> URL {

        guard let imageData = image.jpegData(compressionQuality: 0.7) else {
            throw NSError(domain: "", code: 0, userInfo: [
                NSLocalizedDescriptionKey: "Failed to convert image to JPEG data"
            ])
        }

        let filename = "\(userID).jpg"

        let storageRef = imageRef.child(filename)

        _ = try await storageRef.putDataAsync(imageData)

        let downloadURL = try await storageRef.downloadURL()

        return downloadURL
    }

//    func updateSelectedImage(_ image: UIImage?) {
//        self.selectedImage = image
//    }
//
//    func getSelectedImage() -> UIImage? {
//        return selectedImage
//    }
}
