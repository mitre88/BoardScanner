//
//  ImageProcessingService.swift
//  BoardScanner
//
//  Servicio de procesamiento de imágenes con Vision framework
//

import Foundation
import UIKit
import Vision
import CoreImage
import CoreImage.CIFilterBuiltins

class ImageProcessingService {
    private let context = CIContext()

    // MARK: - Image Cleaning

    /// Limpia la imagen: corrige perspectiva, remueve sombras y mejora contraste
    func cleanImage(_ image: UIImage) async -> UIImage {
        guard let ciImage = CIImage(image: image) else { return image }

        // 1. Detectar rectángulo del pizarrón
        let rectangle = await detectRectangle(in: ciImage)

        // 2. Corregir perspectiva
        let perspectiveCorrected = applyPerspectiveCorrection(
            to: ciImage,
            rectangle: rectangle
        )

        // 3. Mejorar la imagen (contraste, brillo, etc.)
        let enhanced = enhanceImage(perspectiveCorrected)

        // 4. Remover sombras
        let shadowRemoved = removeShadows(enhanced)

        // Convertir de nuevo a UIImage
        guard let outputImage = context.createCGImage(shadowRemoved, from: shadowRemoved.extent) else {
            return image
        }

        return UIImage(cgImage: outputImage)
    }

    // MARK: - Text Extraction

    /// Extrae todo el texto de la imagen usando Vision
    func extractText(from image: UIImage) async -> String {
        guard let cgImage = image.cgImage else { return "" }

        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.recognitionLanguages = ["es-ES", "en-US"]
        request.usesLanguageCorrection = true

        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])

        do {
            try handler.perform([request])

            guard let observations = request.results else { return "" }

            let recognizedText = observations.compactMap { observation in
                observation.topCandidates(1).first?.string
            }.joined(separator: "\n")

            return recognizedText

        } catch {
            print("Error extracting text: \(error)")
            return ""
        }
    }

    /// Extrae bloques de texto con sus ubicaciones
    func extractTextBlocks(from image: UIImage) async -> [TextBlock] {
        guard let cgImage = image.cgImage else { return [] }

        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.recognitionLanguages = ["es-ES", "en-US"]

        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])

        do {
            try handler.perform([request])

            guard let observations = request.results else { return [] }

            let blocks = observations.compactMap { observation -> TextBlock? in
                guard let candidate = observation.topCandidates(1).first else { return nil }

                return TextBlock(
                    text: candidate.string,
                    boundingBox: observation.boundingBox,
                    confidence: candidate.confidence
                )
            }

            return blocks

        } catch {
            print("Error extracting text blocks: \(error)")
            return []
        }
    }

    // MARK: - Drawing Detection

    /// Detecta dibujos, diagramas y formas en la imagen
    func detectDrawings(in image: UIImage) async -> [DetectedDrawing] {
        guard let cgImage = image.cgImage else { return [] }

        // Request para detectar rectángulos (pizarrón, diagramas, etc.)
        let rectangleRequest = VNDetectRectanglesRequest()
        rectangleRequest.minimumConfidence = 0.6
        rectangleRequest.maximumObservations = 10

        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])

        do {
            try handler.perform([rectangleRequest])

            var drawings: [DetectedDrawing] = []

            // Procesar rectángulos detectados
            if let rectangles = rectangleRequest.results {
                let rectDrawings = rectangles.map { observation in
                    DetectedDrawing(
                        boundingBox: observation.boundingBox,
                        confidence: observation.confidence,
                        type: .diagram
                    )
                }
                drawings.append(contentsOf: rectDrawings)
            }

            return drawings

        } catch {
            print("Error detecting drawings: \(error)")
            return []
        }
    }

    // MARK: - Private Methods

    private func detectRectangle(in image: CIImage) async -> VNRectangleObservation? {
        let request = VNDetectRectanglesRequest()
        request.minimumConfidence = 0.8
        request.maximumObservations = 1

        let handler = VNImageRequestHandler(ciImage: image, options: [:])

        do {
            try handler.perform([request])
            return request.results?.first
        } catch {
            return nil
        }
    }

    private func applyPerspectiveCorrection(
        to image: CIImage,
        rectangle: VNRectangleObservation?
    ) -> CIImage {
        guard let rectangle = rectangle else { return image }

        let perspectiveCorrection = CIFilter.perspectiveCorrection()
        perspectiveCorrection.inputImage = image

        let imageSize = image.extent.size

        // Convertir coordenadas normalizadas a coordenadas de imagen
        let topLeft = CGPoint(
            x: rectangle.topLeft.x * imageSize.width,
            y: rectangle.topLeft.y * imageSize.height
        )
        let topRight = CGPoint(
            x: rectangle.topRight.x * imageSize.width,
            y: rectangle.topRight.y * imageSize.height
        )
        let bottomLeft = CGPoint(
            x: rectangle.bottomLeft.x * imageSize.width,
            y: rectangle.bottomLeft.y * imageSize.height
        )
        let bottomRight = CGPoint(
            x: rectangle.bottomRight.x * imageSize.width,
            y: rectangle.bottomRight.y * imageSize.height
        )

        perspectiveCorrection.topLeft = topLeft
        perspectiveCorrection.topRight = topRight
        perspectiveCorrection.bottomLeft = bottomLeft
        perspectiveCorrection.bottomRight = bottomRight

        return perspectiveCorrection.outputImage ?? image
    }

    private func enhanceImage(_ image: CIImage) -> CIImage {
        // Mejorar contraste
        let colorControls = CIFilter.colorControls()
        colorControls.inputImage = image
        colorControls.contrast = 1.2
        colorControls.brightness = 0.1
        colorControls.saturation = 0.8

        guard let contrastOutput = colorControls.outputImage else { return image }

        // Agudizar
        let sharpen = CIFilter.sharpenLuminance()
        sharpen.inputImage = contrastOutput
        sharpen.sharpness = 0.5

        return sharpen.outputImage ?? contrastOutput
    }

    private func removeShadows(_ image: CIImage) -> CIImage {
        // Aplicar filtro de exposición automática
        let exposure = CIFilter.exposureAdjust()
        exposure.inputImage = image
        exposure.ev = 0.5

        guard let exposureOutput = exposure.outputImage else { return image }

        // Reducir ruido
        let noiseReduction = CIFilter.noiseReduction()
        noiseReduction.inputImage = exposureOutput
        noiseReduction.noiseLevel = 0.02
        noiseReduction.sharpness = 0.4

        return noiseReduction.outputImage ?? exposureOutput
    }
}
