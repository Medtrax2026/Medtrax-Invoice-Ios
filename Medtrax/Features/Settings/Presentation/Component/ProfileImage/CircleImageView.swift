//
//  CircleImageView.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 06/03/2026.
//


import SwiftUI
import Kingfisher

struct CircleImageView: View {
    
    let size: CGFloat
    
    let selectedImage: UIImage?
    
    let imageUrl: String?
    
    var body: some View {
        if let selectedImage = selectedImage {
            Image(uiImage: selectedImage)
                .resizable()
                .clipShape(.circle)
                .frame(width: size, height: size)
                .background(
                    Circle()
                        .stroke(.appBlue, lineWidth: 2)
                )
        }
        else if let urlString = imageUrl {
            KFImage(URL(string: urlString))
                .resizable()
                .placeholder({
                    ZStack {
                        Circle()
                            .stroke(Color.appBlue, lineWidth: 2)
                            .frame(width: size, height: size)
                            .foregroundStyle(Color.gray)
                        
                        //                        ProgressView()
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: size, height: size)
                        
                    }
                })
                .clipShape(.circle)
                .frame(width: size, height: size)
        }
        else {
            Image(systemName: "person.circle.fill")
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
                .foregroundStyle(Color.gray)
                .background(Color.white)
                .clipShape(.circle)
                .background(
                    Circle()
                        .stroke(.appBlue, lineWidth: 2)
                )
        }
    }
}
