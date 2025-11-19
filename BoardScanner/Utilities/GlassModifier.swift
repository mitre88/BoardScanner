//
//  GlassModifier.swift
//  BoardScanner
//
//  Modificador para efecto liquid glass / glassmorphism
//

import SwiftUI

struct GlassModifier: ViewModifier {
    var opacity: Double = 0.7
    var blur: CGFloat = 20
    var cornerRadius: CGFloat = 25

    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    // Capa de vidrio con gradiente
                    LinearGradient(
                        colors: [
                            Color.white.opacity(opacity * 0.8),
                            Color.white.opacity(opacity * 0.5)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .blur(radius: 2)

                    // Borde brillante
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.8),
                                    Color.white.opacity(0.2)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .shadow(color: Color.black.opacity(0.1), radius: 20, x: 0, y: 10)
            .shadow(color: Color.white.opacity(0.5), radius: 5, x: 0, y: -2)
    }
}

extension View {
    func glassEffect(
        opacity: Double = 0.7,
        blur: CGFloat = 20,
        cornerRadius: CGFloat = 25
    ) -> some View {
        self.modifier(GlassModifier(
            opacity: opacity,
            blur: blur,
            cornerRadius: cornerRadius
        ))
    }
}

// MARK: - Glass Card Component

struct GlassCard<Content: View>: View {
    let content: Content
    var padding: CGFloat = 20
    var cornerRadius: CGFloat = 25

    init(
        padding: CGFloat = 20,
        cornerRadius: CGFloat = 25,
        @ViewBuilder content: () -> Content
    ) {
        self.padding = padding
        self.cornerRadius = cornerRadius
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .background(
                ZStack {
                    // Fondo difuminado
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.7),
                                    Color.white.opacity(0.5)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .background(
                            .ultraThinMaterial,
                            in: RoundedRectangle(cornerRadius: cornerRadius)
                        )

                    // Borde brillante
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.9),
                                    Color.white.opacity(0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                }
            )
            .shadow(color: Color.black.opacity(0.1), radius: 20, x: 0, y: 10)
            .shadow(color: Color.white.opacity(0.5), radius: 5, x: 0, y: -2)
    }
}

// MARK: - Glass Button

struct GlassButton: View {
    let title: String
    let icon: String?
    let action: () -> Void
    var color: Color = Color(hex: "#FF6B9D")

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                }

                Text(title)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 30)
            .padding(.vertical, 16)
            .background(
                ZStack {
                    LinearGradient(
                        colors: [
                            color,
                            color.opacity(0.8)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )

                    // Brillo superior
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.4),
                            Color.clear
                        ],
                        startPoint: .top,
                        endPoint: .center
                    )
                }
            )
            .clipShape(Capsule())
            .shadow(color: color.opacity(0.5), radius: 15, x: 0, y: 8)
            .overlay(
                Capsule()
                    .stroke(Color.white.opacity(0.3), lineWidth: 1.5)
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Scale Button Style

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

#Preview {
    ZStack {
        LinearGradient(
            colors: [
                Color(hex: "#FEC8D8"),
                Color(hex: "#FCCDE2"),
                Color(hex: "#D8B5E0")
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()

        VStack(spacing: 30) {
            GlassCard {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Ejemplo Glass Card")
                        .font(.title2.bold())
                    Text("Este es un ejemplo del efecto liquid glass con blur y gradientes.")
                        .font(.body)
                }
            }

            GlassButton(
                title: "Acción",
                icon: "star.fill",
                action: {}
            )
        }
        .padding()
    }
}
