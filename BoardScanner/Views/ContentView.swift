//
//  ContentView.swift
//  BoardScanner
//
//  Vista principal que maneja la navegación entre pantallas
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var viewModel: ScannerViewModel
    @State private var showWelcome = true

    var body: some View {
        ZStack {
            // Background animado estilo anime
            AnimatedBackground()
                .ignoresSafeArea()

            if showWelcome {
                WelcomeView(showWelcome: $showWelcome)
                    .transition(.asymmetric(
                        insertion: .scale.combined(with: .opacity),
                        removal: .scale.combined(with: .opacity)
                    ))
            } else {
                if viewModel.hasScannedImage {
                    ResultsView()
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing),
                            removal: .move(edge: .leading)
                        ))
                } else {
                    ScanView()
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing),
                            removal: .move(edge: .leading)
                        ))
                }
            }
        }
        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: showWelcome)
        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: viewModel.hasScannedImage)
    }
}

#Preview {
    ContentView()
        .environmentObject(ScannerViewModel())
}
