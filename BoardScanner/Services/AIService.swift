//
//  AIService.swift
//  BoardScanner
//
//  Servicio de IA usando Apple Intelligence y Natural Language framework
//  para generar apuntes estructurados y mapas conceptuales
//

import Foundation
import NaturalLanguage
import CoreML

class AIService {
    private let tagger = NLTagger(tagSchemes: [.nameType, .lexicalClass, .lemma])
    private let tokenizer = NLTokenizer(unit: .sentence)

    // MARK: - Structured Content Generation

    struct StructuredContent {
        let notes: StructuredNotes
        let keyIdeas: [String]
        let pendingItems: [String]
        let conceptMap: ConceptMap
    }

    /// Genera contenido estructurado a partir del texto extraído
    func generateStructuredNotes(
        from text: String,
        drawings: [DetectedDrawing]
    ) async -> StructuredContent {
        // 1. Analizar el texto y dividirlo en secciones
        let sections = await analyzeSections(text)

        // 2. Extraer ideas clave usando NLP
        let keyIdeas = extractKeyIdeas(from: text)

        // 3. Identificar pendientes y tareas
        let pendingItems = extractPendingItems(from: text)

        // 4. Generar mapa conceptual
        let conceptMap = await generateConceptMap(from: text, sections: sections)

        // 5. Crear título inteligente
        let title = generateTitle(from: text)

        let notes = StructuredNotes(
            title: title,
            sections: sections
        )

        return StructuredContent(
            notes: notes,
            keyIdeas: keyIdeas,
            pendingItems: pendingItems,
            conceptMap: conceptMap
        )
    }

    // MARK: - Private Methods

    /// Analiza el texto y lo divide en secciones lógicas
    private func analyzeSections(_ text: String) async -> [StructuredNotes.NoteSection] {
        let lines = text.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        var sections: [StructuredNotes.NoteSection] = []
        var currentSection: StructuredNotes.NoteSection?
        var currentBullets: [String] = []

        for line in lines {
            // Detectar si es un encabezado (título en mayúsculas, línea corta, etc.)
            if isHeading(line) {
                // Guardar sección anterior
                if var section = currentSection {
                    section.bulletPoints = currentBullets
                    sections.append(section)
                }

                // Crear nueva sección
                currentSection = StructuredNotes.NoteSection(
                    heading: line,
                    bulletPoints: []
                )
                currentBullets = []
            } else {
                // Es contenido de la sección
                if currentSection != nil {
                    currentBullets.append(line)
                } else {
                    // Crear sección por defecto si no hay encabezado
                    currentSection = StructuredNotes.NoteSection(
                        heading: "Notas Generales",
                        bulletPoints: []
                    )
                    currentBullets.append(line)
                }
            }
        }

        // Agregar última sección
        if var section = currentSection {
            section.bulletPoints = currentBullets
            sections.append(section)
        }

        // Si no hay secciones, crear una por defecto
        if sections.isEmpty && !lines.isEmpty {
            sections.append(
                StructuredNotes.NoteSection(
                    heading: "Notas del Pizarrón",
                    bulletPoints: lines
                )
            )
        }

        return sections
    }

    /// Determina si una línea es un encabezado
    private func isHeading(_ line: String) -> Bool {
        // Criterios para identificar encabezados:
        // 1. Línea corta (< 50 caracteres)
        // 2. Termina sin puntuación
        // 3. Primera letra en mayúscula
        // 4. No contiene muchas palabras (< 7)

        let wordCount = line.components(separatedBy: .whitespaces).count

        guard line.count < 50,
              wordCount < 7,
              !line.hasSuffix("."),
              !line.hasSuffix(","),
              !line.hasSuffix(":"),
              let firstChar = line.first,
              firstChar.isUppercase else {
            return false
        }

        // Verificar si contiene palabras clave de encabezados
        let headingKeywords = [
            "tema", "tema:", "título", "capítulo", "sección",
            "introducción", "concepto", "definición", "ejemplo",
            "problema", "solución", "conclusión", "resumen"
        ]

        let lowercaseLine = line.lowercased()
        for keyword in headingKeywords {
            if lowercaseLine.contains(keyword) {
                return true
            }
        }

        // Si tiene pocas palabras y primera letra mayúscula, probablemente es encabezado
        return wordCount <= 5
    }

    /// Extrae las ideas clave del texto usando NLP
    private func extractKeyIdeas(from text: String) -> [String] {
        var keyIdeas: [String] = []

        // Tokenizar en oraciones
        tokenizer.string = text
        var sentences: [String] = []

        tokenizer.enumerateTokens(in: text.startIndex..<text.endIndex) { range, _ in
            let sentence = String(text[range])
            sentences.append(sentence.trimmingCharacters(in: .whitespacesAndNewlines))
            return true
        }

        // Identificar oraciones importantes usando NLP
        tagger.string = text

        for sentence in sentences {
            // Buscar oraciones con palabras clave importantes
            let importance = calculateImportance(of: sentence, in: text)

            if importance > 0.6 {
                keyIdeas.append(sentence)
            }
        }

        // Limitar a las 5 ideas más importantes
        return Array(keyIdeas.prefix(5))
    }

    /// Calcula la importancia de una oración
    private func calculateImportance(of sentence: String, in fullText: String) -> Double {
        var score: Double = 0.0

        // Palabras clave que indican importancia
        let importantKeywords = [
            "importante", "clave", "fundamental", "esencial", "básico",
            "definición", "concepto", "principio", "ley", "teorema",
            "recordar", "nota", "atención", "observar"
        ]

        let lowercaseSentence = sentence.lowercased()

        // Incrementar score por palabras clave
        for keyword in importantKeywords {
            if lowercaseSentence.contains(keyword) {
                score += 0.3
            }
        }

        // Incrementar score si está al inicio del texto
        if fullText.lowercased().hasPrefix(lowercaseSentence) {
            score += 0.2
        }

        // Incrementar score si contiene números (fórmulas, datos)
        if sentence.rangeOfCharacter(from: .decimalDigits) != nil {
            score += 0.2
        }

        // Incrementar score si tiene longitud moderada (no muy corta ni muy larga)
        let wordCount = sentence.components(separatedBy: .whitespaces).count
        if wordCount >= 5 && wordCount <= 20 {
            score += 0.3
        }

        return min(score, 1.0)
    }

    /// Extrae items pendientes o tareas del texto
    private func extractPendingItems(from text: String) -> [String] {
        var pendingItems: [String] = []

        let lines = text.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }

        // Palabras clave que indican tareas pendientes
        let taskKeywords = [
            "revisar", "estudiar", "practicar", "resolver",
            "completar", "terminar", "hacer", "leer",
            "investigar", "buscar", "repasar", "ejercicio",
            "tarea", "pendiente", "homework", "assignment"
        ]

        for line in lines {
            let lowercaseLine = line.lowercased()

            // Buscar líneas que contengan palabras clave de tareas
            for keyword in taskKeywords {
                if lowercaseLine.contains(keyword) && !line.isEmpty {
                    pendingItems.append(line)
                    break
                }
            }

            // Detectar listas con viñetas o números
            if line.hasPrefix("•") || line.hasPrefix("-") || line.hasPrefix("*") {
                let cleaned = line.dropFirst().trimmingCharacters(in: .whitespaces)
                if !cleaned.isEmpty {
                    pendingItems.append(cleaned)
                }
            }

            // Detectar listas numeradas
            if let firstChar = line.first, firstChar.isNumber,
               line.count > 2, line[line.index(line.startIndex, offsetBy: 1)] == "." {
                let cleaned = line.dropFirst(2).trimmingCharacters(in: .whitespaces)
                if !cleaned.isEmpty {
                    pendingItems.append(cleaned)
                }
            }
        }

        // Limitar a 10 items
        return Array(Set(pendingItems)).prefix(10).map { String($0) }
    }

    /// Genera un mapa conceptual del contenido
    private func generateConceptMap(
        from text: String,
        sections: [StructuredNotes.NoteSection]
    ) async -> ConceptMap {
        var nodes: [ConceptMap.ConceptNode] = []
        var connections: [ConceptMap.ConceptConnection] = []

        // Extraer conceptos principales usando NLP
        let concepts = extractMainConcepts(from: text)

        // Colores para los nodos
        let colors = [
            "#FF6B9D", "#C06C84", "#6C5B7B",
            "#4A90E2", "#7B68EE", "#FF69B4",
            "#FFA07A", "#20B2AA", "#9370DB"
        ]

        // Crear nodos en un layout circular
        let centerX: CGFloat = 200
        let centerY: CGFloat = 250
        let radius: CGFloat = 120

        for (index, concept) in concepts.enumerated() {
            let angle = (Double(index) / Double(concepts.count)) * 2 * .pi
            let x = centerX + radius * cos(angle)
            let y = centerY + radius * sin(angle)

            let node = ConceptMap.ConceptNode(
                title: concept.title,
                description: concept.description,
                position: CGPoint(x: x, y: y),
                color: colors[index % colors.count]
            )

            nodes.append(node)
        }

        // Crear conexiones entre conceptos relacionados
        for i in 0..<nodes.count {
            let nextIndex = (i + 1) % nodes.count

            if i < nodes.count - 1 || nodes.count <= 3 {
                connections.append(
                    ConceptMap.ConceptConnection(
                        fromNodeId: nodes[i].id,
                        toNodeId: nodes[nextIndex].id,
                        label: ""
                    )
                )
            }
        }

        // Agregar algunas conexiones cruzadas para conceptos relacionados
        if nodes.count >= 4 {
            connections.append(
                ConceptMap.ConceptConnection(
                    fromNodeId: nodes[0].id,
                    toNodeId: nodes[nodes.count / 2].id,
                    label: "relacionado"
                )
            )
        }

        return ConceptMap(nodes: nodes, connections: connections)
    }

    /// Extrae los conceptos principales del texto
    private func extractMainConcepts(from text: String) -> [(title: String, description: String)] {
        var concepts: [(String, String)] = []

        tagger.string = text

        // Extraer entidades nombradas (nombres propios, términos técnicos)
        var entities: [String] = []

        tagger.enumerateTags(
            in: text.startIndex..<text.endIndex,
            unit: .word,
            scheme: .nameType
        ) { tag, range in
            if let tag = tag {
                let entity = String(text[range])
                entities.append(entity)
            }
            return true
        }

        // Agregar entidades únicas
        let uniqueEntities = Array(Set(entities))

        // Crear conceptos a partir de las entidades
        for entity in uniqueEntities.prefix(6) {
            concepts.append((entity, "Concepto clave"))
        }

        // Si no hay suficientes entidades, usar las primeras palabras importantes
        if concepts.count < 3 {
            let words = text.components(separatedBy: .whitespacesAndNewlines)
                .filter { $0.count > 4 } // Palabras de al menos 5 caracteres
                .prefix(6)

            for word in words {
                if concepts.count < 6 {
                    concepts.append((word.capitalized, "Término importante"))
                }
            }
        }

        // Asegurar al menos 3 conceptos
        if concepts.isEmpty {
            concepts = [
                ("Concepto 1", "Idea principal"),
                ("Concepto 2", "Idea secundaria"),
                ("Concepto 3", "Idea complementaria")
            ]
        }

        return concepts
    }

    /// Genera un título inteligente para los apuntes
    private func generateTitle(from text: String) -> String {
        // Buscar la primera línea que parezca un título
        let lines = text.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        for line in lines.prefix(3) {
            if isHeading(line) {
                return line
            }
        }

        // Si no se encuentra título, usar las primeras palabras
        let words = text.components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .prefix(5)

        if !words.isEmpty {
            return words.joined(separator: " ")
        }

        return "Apuntes del Pizarrón"
    }
}
