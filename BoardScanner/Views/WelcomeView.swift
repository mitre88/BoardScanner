//
//  WelcomeView.swift
//  BoardScanner
//
//  Pantalla de bienvenida con diseño anime colorido y divertido
//

import SwiftUI

struct WelcomeView: View {
    @Binding var showWelcome: Bool
    @State private var animateLogo = false
    @State private var animateTitle = false
    @State private var animateSubtitle = false
    @State private var animateButton = false
    @State private var floatingOffset: CGFloat = 0

    var body: some View {
        ZStack {
            // Burbujas decorativas flotantes
            ForEach(0..<15, id: \.self) { index in
                FloatingBubble(index: index)
            }

            VStack(spacing: 30) {
                Spacer()

                // Logo animado estilo anime
                ZStack {
                    // Efecto de brillo
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.purple.opacity(0.3),
                                    Color.pink.opacity(0.3),
                                    Color.blue.opacity(0.3)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 200, height: 200)
                        .blur(radius: 30)
                        .scaleEffect(animateLogo ? 1.2 : 0.8)
                        .animation(
                            .easeInOut(duration: 2)
                            .repeatForever(autoreverses: true),
                            value: animateLogo
                        )

                    // Icono principal
                    ZStack {
                        RoundedRectangle(cornerRadius: 40)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color(hex: "#FF6B9D"),
                                        Color(hex: "#C06C84"),
                                        Color(hex: "#6C5B7B")
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 150, height: 150)
                            .shadow(color: Color.purple.opacity(0.5), radius: 20, x: 0, y: 10)

                        // Ilustración de pizarrón estilo anime
                        VStack(spacing: 8) {
                            // Pizarrón
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.white.opacity(0.9))
                                .frame(width: 80, height: 60)
                                .overlay(
                                    VStack(spacing: 4) {
                                        // Líneas de texto dibujadas
                                        ForEach(0..<3) { _ in
                                            RoundedRectangle(cornerRadius: 2)
                                                .fill(Color(hex: "#6C5B7B"))
                                                .frame(width: 60, height: 3)
                                        }
                                    }
                                )

                            // Brillitos kawaii
                            HStack(spacing: 15) {
                                ForEach(0..<2) { _ in
                                    StarShape()
                                        .fill(Color.yellow)
                                        .frame(width: 20, height: 20)
                                }
                            }
                            .offset(y: -10)
                        }
                    }
                    .scaleEffect(animateLogo ? 1.0 : 0.5)
                    .rotationEffect(.degrees(animateLogo ? 0 : -10))
                    .offset(y: floatingOffset)
                }
                .frame(height: 250)

                // Título con efecto de brillo
                VStack(spacing: 12) {
                    Text("BoardScanner")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [
                                    Color(hex: "#FF6B9D"),
                                    Color(hex: "#C06C84"),
                                    Color(hex: "#6C5B7B")
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .shadow(color: Color.purple.opacity(0.3), radius: 10, x: 0, y: 5)
                        .scaleEffect(animateTitle ? 1.0 : 0.8)
                        .opacity(animateTitle ? 1.0 : 0.0)

                    // Subtítulo kawaii
                    HStack(spacing: 8) {
                        Image(systemName: "sparkles")
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color.yellow, Color.orange],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )

                        Text("¡Captura Mágica de Pizarrones!")
                            .font(.system(size: 20, weight: .semibold, design: .rounded))
                            .foregroundColor(Color(hex: "#6C5B7B"))

                        Image(systemName: "sparkles")
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color.yellow, Color.orange],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    }
                    .scaleEffect(animateSubtitle ? 1.0 : 0.8)
                    .opacity(animateSubtitle ? 1.0 : 0.0)
                }

                // Características con iconos kawaii
                VStack(spacing: 16) {
                    FeatureRow(
                        icon: "camera.viewfinder",
                        text: "Escaneo inteligente",
                        color: Color(hex: "#FF6B9D")
                    )
                    FeatureRow(
                        icon: "wand.and.stars",
                        text: "IA que organiza tus notas",
                        color: Color(hex: "#C06C84")
                    )
                    FeatureRow(
                        icon: "brain.head.profile",
                        text: "Mapas conceptuales automáticos",
                        color: Color(hex: "#6C5B7B")
                    )
                }
                .padding(.horizontal)
                .opacity(animateSubtitle ? 1.0 : 0.0)

                Spacer()

                // Botón de inicio con efecto glass
                Button(action: {
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                        showWelcome = false
                    }
                }) {
                    HStack(spacing: 12) {
                        Text("¡Empezar!")
                            .font(.system(size: 24, weight: .bold, design: .rounded))

                        Image(systemName: "arrow.right.circle.fill")
                            .font(.system(size: 24))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 50)
                    .padding(.vertical, 20)
                    .background(
                        LinearGradient(
                            colors: [
                                Color(hex: "#FF6B9D"),
                                Color(hex: "#C06C84")
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(Capsule())
                    .shadow(color: Color.purple.opacity(0.5), radius: 20, x: 0, y: 10)
                    .overlay(
                        Capsule()
                            .stroke(Color.white.opacity(0.3), lineWidth: 2)
                    )
                }
                .scaleEffect(animateButton ? 1.0 : 0.8)
                .opacity(animateButton ? 1.0 : 0.0)
                .padding(.bottom, 50)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
                animateLogo = true
            }
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.2)) {
                animateTitle = true
            }
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.4)) {
                animateSubtitle = true
            }
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.6)) {
                animateButton = true
            }

            // Animación de flotación
            withAnimation(
                .easeInOut(duration: 2)
                .repeatForever(autoreverses: true)
            ) {
                floatingOffset = -10
            }
        }
    }
}

// MARK: - Componentes auxiliares

struct FeatureRow: View {
    let icon: String
    let text: String
    let color: Color

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 50, height: 50)

                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(color)
            }

            Text(text)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundColor(Color(hex: "#6C5B7B"))

            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.7))
                .shadow(color: color.opacity(0.2), radius: 10, x: 0, y: 5)
        )
    }
}

struct FloatingBubble: View {
    let index: Int
    @State private var yOffset: CGFloat = 0
    @State private var opacity: Double = 0

    var body: some View {
        Circle()
            .fill(
                LinearGradient(
                    colors: [
                        Color(hex: "#FF6B9D").opacity(0.3),
                        Color(hex: "#C06C84").opacity(0.3),
                        Color(hex: "#6C5B7B").opacity(0.3)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: CGFloat.random(in: 30...80))
            .blur(radius: 10)
            .offset(
                x: CGFloat.random(in: -150...150),
                y: yOffset
            )
            .opacity(opacity)
            .onAppear {
                withAnimation(
                    .easeInOut(duration: Double.random(in: 3...6))
                    .repeatForever(autoreverses: true)
                    .delay(Double(index) * 0.2)
                ) {
                    yOffset = CGFloat.random(in: -100...100)
                    opacity = Double.random(in: 0.3...0.7)
                }
            }
    }
}

struct StarShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outerRadius = min(rect.width, rect.height) / 2
        let innerRadius = outerRadius / 2

        for i in 0..<10 {
            let angle = (Double(i) * 36 - 90) * .pi / 180
            let radius = i % 2 == 0 ? outerRadius : innerRadius
            let x = center.x + radius * cos(angle)
            let y = center.y + radius * sin(angle)

            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }

        path.closeSubpath()
        return path
    }
}

// Extension para colores hex
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    WelcomeView(showWelcome: .constant(true))
}
