//
//  BoardScannerApp.swift
//  BoardScanner
//
//  Captura Inteligente de Pizarrón con Apple Intelligence
//

import SwiftUI

@main
struct BoardScannerApp: App {
    @StateObject private var scannerViewModel = ScannerViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(scannerViewModel)
        }
    }
}
