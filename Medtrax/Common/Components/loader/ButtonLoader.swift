//
//  ButtonLoader.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 09/03/2026.
//


import SwiftUI

struct ButtonLoader: View {
    
    var loaderColor: Color
    var size: CGFloat = 20
    var lineWidth: CGFloat = 3
    var speed: Double = 0.8
    
    @State private var isRotating = false
    
    var body: some View {
        ZStack {
            Circle()
                .trim(from: 0.12, to: 0.88)
                .stroke(
                    style: StrokeStyle(
                        lineWidth: lineWidth,
                        lineCap: .round
                    )
                )
                .foregroundStyle(
                    AngularGradient(
                        gradient: Gradient(stops: [
                            .init(color: loaderColor.opacity(0.00), location: 0.00),
                            .init(color: loaderColor.opacity(0.06), location: 0.08),
                            .init(color: loaderColor.opacity(0.14), location: 0.16),
                            .init(color: loaderColor.opacity(0.28), location: 0.26),
                            .init(color: loaderColor.opacity(0.48), location: 0.38),
                            .init(color: loaderColor.opacity(0.70), location: 0.52),
                            .init(color: loaderColor.opacity(0.88), location: 0.66),
                            .init(color: loaderColor.opacity(1.00), location: 0.80),
                            .init(color: loaderColor.opacity(1.00), location: 1.00)
                        ]),
                        center: .center,
                        startAngle: .degrees(0),
                        endAngle: .degrees(360)
                    )
                )
        }
        .frame(width: size, height: size)
        .rotationEffect(.degrees(isRotating ? 360 : 0))
        .onAppear {
            withAnimation(.linear(duration: speed).repeatForever(autoreverses: false)) {
                isRotating.toggle()
            }
        }
        .onDisappear {
            isRotating = false
        }
    }
}
