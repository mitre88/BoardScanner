//
//  ScanView.swift
//  BoardScanner
//
//  Vista de escaneo con cámara y procesamiento en tiempo real
//

import SwiftUI
import VisionKit

struct ScanView: View {
    @EnvironmentObject var viewModel: ScannerViewModel
    @State private var showImagePicker = false
    @State private var showCamera = false
    @State private var animateScanner = false

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                // Header con glass effect
                VStack(spacing: 12) {
                    HStack {
                        Image(systemName: "sparkles")
                            .font(.title2)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [
                                        Color(hex: "#FF6B9D"),
                                        Color(hex: "#C06C84")
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )

                        Text("BoardScanner")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [
                                        Color(hex: "#FF6B9D"),
                                        Color(hex: "#6C5B7B")
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )

                        Spacer()

                        // Historial button
                        Button(action: {}) {
                            Image(systemName: "clock.fill")
                                .font(.title3)
                                .foregroundColor(Color(hex: "#6C5B7B"))
                                .padding(12)
                                .background(
                                    Circle()
                                        .fill(Color.white.opacity(0.8))
                                )
                        }
                    }

                    Text("Apunta al pizarrón y captura la magia")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(Color(hex: "#6C5B7B").opacity(0.8))
                }
                .padding()
                .background(
                    .ultraThinMaterial,
                    in: RoundedRectangle(cornerRadius: 0)
                )

                Spacer()

                // Animated Scanner Icon
                ZStack {
                    // Círculos de pulso
                    ForEach(0..<3, id: \.self) { index in
                        Circle()
                            .stroke(
                                Color(hex: "#FF6B9D").opacity(0.3),
                                lineWidth: 2
                            )
                            .frame(width: 200, height: 200)
                            .scaleEffect(animateScanner ? 1.5 : 1.0)
                            .opacity(animateScanner ? 0 : 0.8)
                            .animation(
                                .easeOut(duration: 2)
                                .repeatForever(autoreverses: false)
                                .delay(Double(index) * 0.4),
                                value: animateScanner
                            )
                    }

                    // Icono central
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color(hex: "#FF6B9D"),
                                        Color(hex: "#C06C84")
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 150, height: 150)
                            .shadow(color: Color(hex: "#FF6B9D").opacity(0.5), radius: 20)

                        Image(systemName: "viewfinder.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.white)
                            .rotationEffect(.degrees(animateScanner ? 360 : 0))
                            .animation(
                                .linear(duration: 4)
                                .repeatForever(autoreverses: false),
                                value: animateScanner
                            )
                    }
                }

                Spacer()

                // Status indicator
                if viewModel.processingStatus != .idle {
                    GlassCard(padding: 16) {
                        HStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(viewModel.processingStatus.color.opacity(0.2))
                                    .frame(width: 50, height: 50)

                                if viewModel.processingStatus == .processing ||
                                   viewModel.processingStatus == .analyzing ||
                                   viewModel.processingStatus == .generating {
                                    ProgressView()
                                        .tint(viewModel.processingStatus.color)
                                } else {
                                    Image(systemName: viewModel.processingStatus.icon)
                                        .font(.title2)
                                        .foregroundColor(viewModel.processingStatus.color)
                                }
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                Text(viewModel.processingStatus.displayText)
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(Color(hex: "#6C5B7B"))

                                if viewModel.progress > 0 && viewModel.progress < 1 {
                                    ProgressView(value: viewModel.progress)
                                        .tint(viewModel.processingStatus.color)
                                }
                            }

                            Spacer()
                        }
                    }
                    .padding(.horizontal)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                // Action buttons
                VStack(spacing: 16) {
                    // Main scan button
                    Button(action: {
                        showCamera = true
                    }) {
                        HStack(spacing: 16) {
                            Image(systemName: "camera.fill")
                                .font(.title2)

                            Text("Escanear Pizarrón")
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                        .background(
                            ZStack {
                                LinearGradient(
                                    colors: [
                                        Color(hex: "#FF6B9D"),
                                        Color(hex: "#C06C84")
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )

                                // Brillo animado
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.3),
                                        Color.clear
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            }
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 25))
                        .shadow(color: Color(hex: "#FF6B9D").opacity(0.5), radius: 20, x: 0, y: 10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 25)
                                .stroke(Color.white.opacity(0.3), lineWidth: 2)
                        )
                    }
                    .buttonStyle(ScaleButtonStyle())

                    // Secondary button - Choose from library
                    Button(action: {
                        showImagePicker = true
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "photo.on.rectangle")
                                .font(.title3)

                            Text("Elegir de Galería")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                        }
                        .foregroundColor(Color(hex: "#6C5B7B"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.white.opacity(0.7))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(
                                    LinearGradient(
                                        colors: [
                                            Color(hex: "#FF6B9D").opacity(0.5),
                                            Color(hex: "#6C5B7B").opacity(0.5)
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    ),
                                    lineWidth: 2
                                )
                        )
                    }
                    .buttonStyle(ScaleButtonStyle())
                }
                .padding()
                .padding(.bottom, 20)
            }

            // Tips overlay
            if viewModel.processingStatus == .idle {
                VStack {
                    Spacer()

                    GlassCard(padding: 16, cornerRadius: 20) {
                        HStack(spacing: 12) {
                            Image(systemName: "lightbulb.fill")
                                .font(.title3)
                                .foregroundColor(.yellow)

                            Text("Tip: Asegúrate de tener buena iluminación")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundColor(Color(hex: "#6C5B7B"))
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 180)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .sheet(isPresented: $showCamera) {
            CameraViewWrapper { image in
                Task {
                    await viewModel.processCapturedImage(image)
                }
            }
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePickerView { image in
                Task {
                    await viewModel.processCapturedImage(image)
                }
            }
        }
        .onAppear {
            animateScanner = true
        }
    }
}

// MARK: - Camera View Wrapper

struct CameraViewWrapper: UIViewControllerRepresentable {
    let onImageCaptured: (UIImage) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onImageCaptured: onImageCaptured)
    }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onImageCaptured: (UIImage) -> Void

        init(onImageCaptured: @escaping (UIImage) -> Void) {
            self.onImageCaptured = onImageCaptured
        }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            if let image = info[.originalImage] as? UIImage {
                onImageCaptured(image)
            }
            picker.dismiss(animated: true)
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true)
        }
    }
}

// MARK: - Image Picker View

struct ImagePickerView: UIViewControllerRepresentable {
    let onImageSelected: (UIImage) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .photoLibrary
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onImageSelected: onImageSelected)
    }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onImageSelected: (UIImage) -> Void

        init(onImageSelected: @escaping (UIImage) -> Void) {
            self.onImageSelected = onImageSelected
        }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            if let image = info[.originalImage] as? UIImage {
                onImageSelected(image)
            }
            picker.dismiss(animated: true)
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true)
        }
    }
}

#Preview {
    ScanView()
        .environmentObject(ScannerViewModel())
}
