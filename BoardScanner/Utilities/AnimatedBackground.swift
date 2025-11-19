//
//  AnimatedBackground.swift
//  BoardScanner
//
//  Fondo animado colorido estilo anime
//

import SwiftUI

struct AnimatedBackground: View {
    @State private var animate1 = false
    @State private var animate2 = false
    @State private var animate3 = false

    var body: some View {
        ZStack {
            // Gradiente base
            LinearGradient(
                colors: [
                    Color(hex: "#FEC8D8"),
                    Color(hex: "#FCCDE2"),
                    Color(hex: "#FAD3E7"),
                    Color(hex: "#D8B5E0")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Blobs animados
            GeometryReader { geometry in
                // Blob 1 - Rosa
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(hex: "#FF6B9D").opacity(0.6),
                                Color(hex: "#FF6B9D").opacity(0.2)
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 200
                        )
                    )
                    .frame(width: 400, height: 400)
                    .blur(radius: 60)
                    .offset(
                        x: animate1 ? geometry.size.width * 0.7 : -100,
                        y: animate1 ? -50 : geometry.size.height * 0.7
                    )
                    .animation(
                        .easeInOut(duration: 8)
                        .repeatForever(autoreverses: true),
                        value: animate1
                    )

                // Blob 2 - Púrpura
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(hex: "#C06C84").opacity(0.6),
                                Color(hex: "#C06C84").opacity(0.2)
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 200
                        )
                    )
                    .frame(width: 350, height: 350)
                    .blur(radius: 50)
                    .offset(
                        x: animate2 ? -100 : geometry.size.width * 0.8,
                        y: animate2 ? geometry.size.height * 0.6 : 100
                    )
                    .animation(
                        .easeInOut(duration: 10)
                        .repeatForever(autoreverses: true),
                        value: animate2
                    )

                // Blob 3 - Lavanda
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(hex: "#6C5B7B").opacity(0.5),
                                Color(hex: "#6C5B7B").opacity(0.1)
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 200
                        )
                    )
                    .frame(width: 300, height: 300)
                    .blur(radius: 40)
                    .offset(
                        x: animate3 ? geometry.size.width * 0.5 : geometry.size.width * 0.2,
                        y: animate3 ? geometry.size.height * 0.3 : geometry.size.height * 0.8
                    )
                    .animation(
                        .easeInOut(duration: 12)
                        .repeatForever(autoreverses: true),
                        value: animate3
                    )

                // Partículas flotantes
                ForEach(0..<20, id: \.self) { index in
                    FloatingParticle(index: index, geometry: geometry)
                }
            }
        }
        .onAppear {
            animate1 = true
            animate2 = true
            animate3 = true
        }
    }
}

struct FloatingParticle: View {
    let index: Int
    let geometry: GeometryProxy
    @State private var xOffset: CGFloat = 0
    @State private var yOffset: CGFloat = 0
    @State private var opacity: Double = 0

    var body: some View {
        let size = CGFloat.random(in: 3...8)
        let color = [
            Color(hex: "#FF6B9D"),
            Color(hex: "#C06C84"),
            Color(hex: "#6C5B7B"),
            Color.yellow,
            Color.orange
        ].randomElement() ?? Color.pink

        Circle()
            .fill(color)
            .frame(width: size, height: size)
            .blur(radius: 2)
            .offset(x: xOffset, y: yOffset)
            .opacity(opacity)
            .onAppear {
                let startX = CGFloat.random(in: 0...geometry.size.width)
                let startY = CGFloat.random(in: 0...geometry.size.height)
                let endX = CGFloat.random(in: 0...geometry.size.width)
                let endY = CGFloat.random(in: 0...geometry.size.height)

                xOffset = startX
                yOffset = startY

                withAnimation(
                    .easeInOut(duration: Double.random(in: 15...25))
                    .repeatForever(autoreverses: true)
                    .delay(Double(index) * 0.3)
                ) {
                    xOffset = endX
                    yOffset = endY
                    opacity = Double.random(in: 0.2...0.6)
                }
            }
    }
}

// MARK: - Mesh Gradient Background (iOS 18+)

struct MeshGradientBackground: View {
    @State private var animate = false

    var body: some View {
        ZStack {
            // Fallback para versiones anteriores
            LinearGradient(
                colors: [
                    Color(hex: "#FEC8D8"),
                    Color(hex: "#FCCDE2"),
                    Color(hex: "#D8B5E0")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Efectos adicionales
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(hex: "#FF6B9D").opacity(0.4),
                            Color.clear
                        ],
                        center: .topLeading,
                        startRadius: 0,
                        endRadius: 500
                    )
                )
                .blur(radius: 60)
                .offset(x: animate ? 100 : -100, y: animate ? -50 : 50)
                .animation(
                    .easeInOut(duration: 8)
                    .repeatForever(autoreverses: true),
                    value: animate
                )
        }
        .onAppear {
            animate = true
        }
    }
}

#Preview {
    AnimatedBackground()
        .ignoresSafeArea()
}
