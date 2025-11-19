//
//  ScannerViewModel.swift
//  BoardScanner
//
//  ViewModel principal para gestionar el escaneo y procesamiento
//

import SwiftUI
import Combine
import Vision
import VisionKit

@MainActor
class ScannerViewModel: ObservableObject {
    // MARK: - Published Properties

    @Published var currentScan: ScanResult?
    @Published var recentScans: [ScanResult] = []
    @Published var processingStatus: ProcessingStatus = .idle
    @Published var capturedImage: UIImage?
    @Published var showScanner = false
    @Published var progress: Double = 0.0

    // MARK: - Services

    private let cameraService: CameraService
    private let imageProcessingService: ImageProcessingService
    private let aiService: AIService

    // MARK: - Computed Properties

    var hasScannedImage: Bool {
        currentScan != nil
    }

    // MARK: - Initialization

    init() {
        self.cameraService = CameraService()
        self.imageProcessingService = ImageProcessingService()
        self.aiService = AIService()
    }

    // MARK: - Public Methods

    func startScanning() {
        processingStatus = .capturing
        showScanner = true
    }

    func processCapturedImage(_ image: UIImage) async {
        processingStatus = .processing
        progress = 0.0

        do {
            // 1. Limpiar la imagen (remover sombras, corregir perspectiva)
            progress = 0.2
            let cleanedImage = await imageProcessingService.cleanImage(image)

            // 2. Extraer texto usando Vision
            processingStatus = .analyzing
            progress = 0.4
            let extractedText = await imageProcessingService.extractText(from: cleanedImage)

            // 3. Detectar dibujos y diagramas
            progress = 0.6
            let drawings = await imageProcessingService.detectDrawings(in: cleanedImage)

            // 4. Generar contenido estructurado con IA
            processingStatus = .generating
            progress = 0.8
            let structuredContent = await aiService.generateStructuredNotes(
                from: extractedText,
                drawings: drawings
            )

            // 5. Crear resultado del escaneo
            progress = 1.0
            let result = ScanResult(
                originalImage: image.jpegData(compressionQuality: 0.8),
                processedImage: cleanedImage.jpegData(compressionQuality: 0.8),
                extractedText: extractedText,
                structuredNotes: structuredContent.notes,
                keyIdeas: structuredContent.keyIdeas,
                pendingItems: structuredContent.pendingItems,
                conceptMap: structuredContent.conceptMap
            )

            currentScan = result
            recentScans.insert(result, at: 0)
            processingStatus = .completed

            // Guardar en UserDefaults o CoreData
            saveScans()

        } catch {
            processingStatus = .error(error.localizedDescription)
        }
    }

    func resetScan() {
        currentScan = nil
        capturedImage = nil
        processingStatus = .idle
        progress = 0.0
    }

    func deleteScan(_ scan: ScanResult) {
        recentScans.removeAll { $0.id == scan.id }
        if currentScan?.id == scan.id {
            currentScan = nil
        }
        saveScans()
    }

    // MARK: - Private Methods

    private func saveScans() {
        // Implementar persistencia (UserDefaults, CoreData, o SwiftData)
        // Por ahora, guardamos solo los últimos 10 escaneos
        if recentScans.count > 10 {
            recentScans = Array(recentScans.prefix(10))
        }
    }

    private func loadScans() {
        // Cargar escaneos guardados
    }
}
