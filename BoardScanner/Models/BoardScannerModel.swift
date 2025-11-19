//
//  BoardScannerModel.swift
//  BoardScanner
//
//  Modelos de datos para la aplicación
//

import SwiftUI
import Vision

// MARK: - Scan Result

struct ScanResult: Identifiable, Codable {
    let id: UUID
    let date: Date
    var originalImage: Data?
    var processedImage: Data?
    var extractedText: String
    var structuredNotes: StructuredNotes?
    var keyIdeas: [String]
    var pendingItems: [String]
    var conceptMap: ConceptMap?

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        originalImage: Data? = nil,
        processedImage: Data? = nil,
        extractedText: String = "",
        structuredNotes: StructuredNotes? = nil,
        keyIdeas: [String] = [],
        pendingItems: [String] = [],
        conceptMap: ConceptMap? = nil
    ) {
        self.id = id
        self.date = date
        self.originalImage = originalImage
        self.processedImage = processedImage
        self.extractedText = extractedText
        self.structuredNotes = structuredNotes
        self.keyIdeas = keyIdeas
        self.pendingItems = pendingItems
        self.conceptMap = conceptMap
    }
}

// MARK: - Structured Notes

struct StructuredNotes: Codable {
    var title: String
    var sections: [NoteSection]

    struct NoteSection: Identifiable, Codable {
        let id: UUID
        var heading: String
        var bulletPoints: [String]
        var subSections: [NoteSection]

        init(
            id: UUID = UUID(),
            heading: String,
            bulletPoints: [String] = [],
            subSections: [NoteSection] = []
        ) {
            self.id = id
            self.heading = heading
            self.bulletPoints = bulletPoints
            self.subSections = subSections
        }
    }
}

// MARK: - Concept Map

struct ConceptMap: Codable {
    var nodes: [ConceptNode]
    var connections: [ConceptConnection]

    struct ConceptNode: Identifiable, Codable {
        let id: UUID
        var title: String
        var description: String
        var position: CGPoint
        var color: String

        init(
            id: UUID = UUID(),
            title: String,
            description: String = "",
            position: CGPoint = .zero,
            color: String = "#FF6B9D"
        ) {
            self.id = id
            self.title = title
            self.description = description
            self.position = position
            self.color = color
        }
    }

    struct ConceptConnection: Identifiable, Codable {
        let id: UUID
        var fromNodeId: UUID
        var toNodeId: UUID
        var label: String

        init(
            id: UUID = UUID(),
            fromNodeId: UUID,
            toNodeId: UUID,
            label: String = ""
        ) {
            self.id = id
            self.fromNodeId = fromNodeId
            self.toNodeId = toNodeId
            self.label = label
        }
    }
}

// MARK: - Processing Status

enum ProcessingStatus: Equatable {
    case idle
    case capturing
    case processing
    case analyzing
    case generating
    case completed
    case error(String)

    var displayText: String {
        switch self {
        case .idle:
            return "Listo para escanear"
        case .capturing:
            return "Capturando imagen..."
        case .processing:
            return "Procesando imagen..."
        case .analyzing:
            return "Analizando contenido..."
        case .generating:
            return "Generando apuntes..."
        case .completed:
            return "¡Completado!"
        case .error(let message):
            return "Error: \(message)"
        }
    }

    var icon: String {
        switch self {
        case .idle:
            return "camera.circle.fill"
        case .capturing:
            return "camera.metering.center.weighted"
        case .processing:
            return "wand.and.stars"
        case .analyzing:
            return "brain.head.profile"
        case .generating:
            return "doc.text.fill"
        case .completed:
            return "checkmark.circle.fill"
        case .error:
            return "exclamationmark.triangle.fill"
        }
    }

    var color: Color {
        switch self {
        case .idle:
            return Color(hex: "#6C5B7B")
        case .capturing:
            return Color(hex: "#FF6B9D")
        case .processing:
            return Color(hex: "#C06C84")
        case .analyzing:
            return Color.blue
        case .generating:
            return Color.purple
        case .completed:
            return Color.green
        case .error:
            return Color.red
        }
    }
}

// MARK: - Drawing Detection

struct DetectedDrawing: Identifiable {
    let id: UUID
    let boundingBox: CGRect
    let confidence: Float
    let type: DrawingType

    init(
        id: UUID = UUID(),
        boundingBox: CGRect,
        confidence: Float,
        type: DrawingType
    ) {
        self.id = id
        self.boundingBox = boundingBox
        self.confidence = confidence
        self.type = type
    }

    enum DrawingType {
        case arrow
        case diagram
        case chart
        case shape
        case unknown
    }
}

// MARK: - Text Block

struct TextBlock: Identifiable {
    let id: UUID
    let text: String
    let boundingBox: CGRect
    let confidence: Float

    init(
        id: UUID = UUID(),
        text: String,
        boundingBox: CGRect,
        confidence: Float
    ) {
        self.id = id
        self.text = text
        self.boundingBox = boundingBox
        self.confidence = confidence
    }
}
