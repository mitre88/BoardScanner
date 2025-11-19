//
//  ResultsView.swift
//  BoardScanner
//
//  Vista de resultados con apuntes estructurados y mapas conceptuales
//

import SwiftUI

struct ResultsView: View {
    @EnvironmentObject var viewModel: ScannerViewModel
    @State private var selectedTab = 0
    @State private var showShareSheet = false

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 12) {
                    HStack {
                        Button(action: {
                            withAnimation {
                                viewModel.resetScan()
                            }
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "chevron.left")
                                Text("Volver")
                            }
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(Color(hex: "#6C5B7B"))
                        }

                        Spacer()

                        Text("Resultados")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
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

                        Button(action: { showShareSheet = true }) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.title3)
                                .foregroundColor(Color(hex: "#6C5B7B"))
                                .padding(12)
                                .background(
                                    Circle()
                                        .fill(Color.white.opacity(0.8))
                                )
                        }
                    }

                    // Tab selector
                    HStack(spacing: 0) {
                        TabButton(
                            title: "Apuntes",
                            icon: "doc.text.fill",
                            isSelected: selectedTab == 0
                        ) {
                            withAnimation(.spring(response: 0.3)) {
                                selectedTab = 0
                            }
                        }

                        TabButton(
                            title: "Mapa",
                            icon: "brain.head.profile",
                            isSelected: selectedTab == 1
                        ) {
                            withAnimation(.spring(response: 0.3)) {
                                selectedTab = 1
                            }
                        }

                        TabButton(
                            title: "Ideas",
                            icon: "lightbulb.fill",
                            isSelected: selectedTab == 2
                        ) {
                            withAnimation(.spring(response: 0.3)) {
                                selectedTab = 2
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding()
                .background(
                    .ultraThinMaterial,
                    in: RoundedRectangle(cornerRadius: 0)
                )

                // Content
                TabView(selection: $selectedTab) {
                    NotesTabView(scan: viewModel.currentScan)
                        .tag(0)

                    ConceptMapTabView(scan: viewModel.currentScan)
                        .tag(1)

                    KeyIdeasTabView(scan: viewModel.currentScan)
                        .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
        }
    }
}

// MARK: - Tab Button

struct TabButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 20))

                Text(title)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
            }
            .foregroundColor(isSelected ? .white : Color(hex: "#6C5B7B").opacity(0.6))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                Group {
                    if isSelected {
                        LinearGradient(
                            colors: [
                                Color(hex: "#FF6B9D"),
                                Color(hex: "#C06C84")
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    } else {
                        Color.clear
                    }
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 15))
        }
    }
}

// MARK: - Notes Tab View

struct NotesTabView: View {
    let scan: ScanResult?

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                if let scan = scan, let notes = scan.structuredNotes {
                    // Title
                    GlassCard {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.yellow)
                                Text(notes.title)
                                    .font(.system(size: 24, weight: .bold, design: .rounded))
                                    .foregroundColor(Color(hex: "#6C5B7B"))
                            }

                            Text("Generado con IA")
                                .font(.system(size: 14, design: .rounded))
                                .foregroundColor(Color(hex: "#6C5B7B").opacity(0.6))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    // Sections
                    ForEach(notes.sections) { section in
                        NoteSectionCard(section: section)
                    }

                    // Raw text
                    if !scan.extractedText.isEmpty {
                        DisclosureGroup {
                            Text(scan.extractedText)
                                .font(.system(size: 14, design: .monospaced))
                                .foregroundColor(Color(hex: "#6C5B7B"))
                                .padding()
                        } label: {
                            HStack {
                                Image(systemName: "text.alignleft")
                                Text("Ver texto extraído")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                            }
                            .foregroundColor(Color(hex: "#6C5B7B"))
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.white.opacity(0.6))
                        )
                    }
                } else {
                    EmptyStateView()
                }
            }
            .padding()
        }
    }
}

// MARK: - Note Section Card

struct NoteSectionCard: View {
    let section: StructuredNotes.NoteSection

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                // Heading
                HStack {
                    Image(systemName: "bookmark.fill")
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

                    Text(section.heading)
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: "#6C5B7B"))
                }

                // Bullet points
                ForEach(section.bulletPoints, id: \.self) { point in
                    HStack(alignment: .top, spacing: 12) {
                        Circle()
                            .fill(Color(hex: "#FF6B9D"))
                            .frame(width: 8, height: 8)
                            .padding(.top, 6)

                        Text(point)
                            .font(.system(size: 16, design: .rounded))
                            .foregroundColor(Color(hex: "#6C5B7B"))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                // Subsections
                ForEach(section.subSections) { subSection in
                    VStack(alignment: .leading, spacing: 12) {
                        Text(subSection.heading)
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundColor(Color(hex: "#C06C84"))
                            .padding(.leading, 12)

                        ForEach(subSection.bulletPoints, id: \.self) { point in
                            HStack(alignment: .top, spacing: 12) {
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(Color(hex: "#C06C84"))
                                    .frame(width: 6, height: 6)
                                    .padding(.top, 7)

                                Text(point)
                                    .font(.system(size: 15, design: .rounded))
                                    .foregroundColor(Color(hex: "#6C5B7B"))
                            }
                            .padding(.leading, 24)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - Concept Map Tab View

struct ConceptMapTabView: View {
    let scan: ScanResult?
    @State private var scale: CGFloat = 1.0

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                if let conceptMap = scan?.conceptMap {
                    GlassCard {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Image(systemName: "brain.head.profile")
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [Color.blue, Color.purple],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )

                                Text("Mapa Conceptual")
                                    .font(.system(size: 22, weight: .bold, design: .rounded))
                                    .foregroundColor(Color(hex: "#6C5B7B"))
                            }

                            Text("Visualiza las conexiones entre ideas")
                                .font(.system(size: 14, design: .rounded))
                                .foregroundColor(Color(hex: "#6C5B7B").opacity(0.6))
                        }
                    }

                    // Concept map visualization
                    ConceptMapView(conceptMap: conceptMap)
                        .frame(height: 500)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 25)
                                .fill(Color.white.opacity(0.6))
                        )
                } else {
                    EmptyStateView()
                }
            }
            .padding()
        }
    }
}

// MARK: - Concept Map View

struct ConceptMapView: View {
    let conceptMap: ConceptMap

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Connections
                ForEach(conceptMap.connections) { connection in
                    if let fromNode = conceptMap.nodes.first(where: { $0.id == connection.fromNodeId }),
                       let toNode = conceptMap.nodes.first(where: { $0.id == connection.toNodeId }) {
                        Path { path in
                            path.move(to: fromNode.position)
                            path.addLine(to: toNode.position)
                        }
                        .stroke(
                            Color(hex: "#C06C84").opacity(0.5),
                            style: StrokeStyle(lineWidth: 3, lineCap: .round)
                        )

                        // Connection label
                        if !connection.label.isEmpty {
                            Text(connection.label)
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundColor(Color(hex: "#6C5B7B"))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule()
                                        .fill(Color.white.opacity(0.9))
                                )
                                .position(
                                    x: (fromNode.position.x + toNode.position.x) / 2,
                                    y: (fromNode.position.y + toNode.position.y) / 2
                                )
                        }
                    }
                }

                // Nodes
                ForEach(conceptMap.nodes) { node in
                    ConceptNodeView(node: node)
                        .position(node.position)
                }
            }
        }
    }
}

// MARK: - Concept Node View

struct ConceptNodeView: View {
    let node: ConceptMap.ConceptNode

    var body: some View {
        VStack(spacing: 8) {
            Text(node.title)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 15)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(hex: node.color),
                                    Color(hex: node.color).opacity(0.8)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: Color(hex: node.color).opacity(0.5), radius: 10)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(Color.white.opacity(0.5), lineWidth: 2)
                )
        }
    }
}

// MARK: - Key Ideas Tab View

struct KeyIdeasTabView: View {
    let scan: ScanResult?

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                if let scan = scan {
                    // Key Ideas
                    if !scan.keyIdeas.isEmpty {
                        GlassCard {
                            VStack(alignment: .leading, spacing: 16) {
                                HStack {
                                    Image(systemName: "lightbulb.fill")
                                        .foregroundColor(.yellow)

                                    Text("Ideas Clave")
                                        .font(.system(size: 22, weight: .bold, design: .rounded))
                                        .foregroundColor(Color(hex: "#6C5B7B"))
                                }

                                ForEach(Array(scan.keyIdeas.enumerated()), id: \.offset) { index, idea in
                                    HStack(alignment: .top, spacing: 16) {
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
                                                .frame(width: 36, height: 36)

                                            Text("\(index + 1)")
                                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                                .foregroundColor(.white)
                                        }

                                        Text(idea)
                                            .font(.system(size: 16, design: .rounded))
                                            .foregroundColor(Color(hex: "#6C5B7B"))
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }

                    // Pending Items
                    if !scan.pendingItems.isEmpty {
                        GlassCard {
                            VStack(alignment: .leading, spacing: 16) {
                                HStack {
                                    Image(systemName: "checklist")
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [Color.orange, Color.red],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )

                                    Text("Pendientes de Revisar")
                                        .font(.system(size: 22, weight: .bold, design: .rounded))
                                        .foregroundColor(Color(hex: "#6C5B7B"))
                                }

                                ForEach(scan.pendingItems, id: \.self) { item in
                                    HStack(spacing: 12) {
                                        Image(systemName: "square")
                                            .foregroundColor(Color(hex: "#FF6B9D"))

                                        Text(item)
                                            .font(.system(size: 16, design: .rounded))
                                            .foregroundColor(Color(hex: "#6C5B7B"))
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                } else {
                    EmptyStateView()
                }
            }
            .padding()
        }
    }
}

// MARK: - Empty State View

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 80))
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            Color(hex: "#FF6B9D"),
                            Color(hex: "#C06C84")
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Text("No hay resultados disponibles")
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .foregroundColor(Color(hex: "#6C5B7B"))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    ResultsView()
        .environmentObject({
            let vm = ScannerViewModel()
            // Sample data
            vm.currentScan = ScanResult(
                extractedText: "Sample text",
                structuredNotes: StructuredNotes(
                    title: "Matemáticas - Álgebra",
                    sections: [
                        StructuredNotes.NoteSection(
                            heading: "Ecuaciones Lineales",
                            bulletPoints: [
                                "ax + b = 0",
                                "Resolver para x",
                                "x = -b/a"
                            ]
                        )
                    ]
                ),
                keyIdeas: [
                    "Las ecuaciones lineales tienen una única solución",
                    "El coeficiente 'a' no puede ser cero"
                ],
                pendingItems: [
                    "Revisar ejemplos adicionales",
                    "Practicar con problemas complejos"
                ]
            )
            return vm
        }())
}
