//
//  BlueCircleButton.swift
//  Medtrax
//
//  Created by Hammad on 03/03/2026.
//

import SwiftUI

struct BlueCircleButton: View {

    let image: ImageResource
    let action: () -> Void

    var imageWidth: CGFloat
    var imageHeight: CGFloat
    var buttonWidth: CGFloat
    var buttonHeight: CGFloat

    init(
        image: ImageResource,
        imageWidth: CGFloat = .width * 0.06,
        imageHeight: CGFloat = .height * 0.028,
        buttonWidth: CGFloat = .width * 0.17,
        buttonHeight: CGFloat = .height * 0.08,
        action: @escaping () -> Void
    ) {
        self.image = image
        self.imageWidth = imageWidth
        self.imageHeight = imageHeight
        self.buttonWidth = buttonWidth
        self.buttonHeight = buttonHeight
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Image(image)
                .resizable()
                .scaledToFit()
                .frame(width: imageWidth, height: imageHeight)
                .frame(width: buttonWidth, height: buttonHeight)
                .background(
                    LinearGradient(
                        colors: [Color.lightBlue, Color.appBlue],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(Circle())
                .shadow(color: Color.black.opacity(0.05), radius: 18, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }
}
