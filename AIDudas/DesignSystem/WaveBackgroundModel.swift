//
//  EnsembleBackgroundModel.swift
//  AIDudas
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

/// A value that describes the animated mesh behind an Ensemble background.
public struct WaveBackgroundModel: Equatable, Sendable {
    /// The number of animated lines in the mesh.
    public let lineCount: Int
    /// The global animation speed multiplier.
    public let baseSpeed: Double
    /// The frequency of the waveforms.
    public let waveComplexity: Double
    /// The relative height of the waves as a fraction of the canvas.
    public let amplitudeFactor: Double

    /// Creates a background model.
    ///
    /// - Parameters:
    ///   - lineCount: The number of animated lines in the mesh.
    ///   - baseSpeed: The global animation speed multiplier.
    ///   - waveComplexity: The frequency of the waveforms.
    ///   - amplitudeFactor: The relative height of the waves as a fraction of the canvas.
    public init(
        lineCount: Int = 45,
        baseSpeed: Double = 0.25,
        waveComplexity: Double = 1.8,
        amplitudeFactor: Double = 0.35
    ) {
        self.lineCount = lineCount
        self.baseSpeed = baseSpeed
        self.waveComplexity = waveComplexity
        self.amplitudeFactor = amplitudeFactor
    }
}

/// EnsembleBackground
///
/// A high-performance, animated background for Ensemble apps that renders a subtle,
/// technical mesh of flowing lines behind your content. It uses SwiftUI's `TimelineView`
/// and `Canvas` to draw continuous, low-overhead wave interference patterns that adapt
/// to light and dark mode and respect your app theme.
///
/// Use this view as a container to place your interface on top of a dynamic, premium-looking
/// background that enhances depth and focus without distracting from the content.
///
/// - Design goals:
///   - Minimal visual noise with a refined, "pro" aesthetic.
///   - Infinite-feeling motion with smooth continuity across screen edges.
///   - Subtle depth via per-line amplitude and opacity modulation.
///
/// - Performance:
///   - Drawn using `Canvas` for GPU-friendly rendering.
///   - Animation driven by `TimelineView(.animation)` for efficient updates.
///   - Tunable step count and line count to balance fidelity and performance.
///
/// - Parameters:
///   - lineCount: Total number of lines in the mesh. Higher values increase visual density.
///   - baseSpeed: Global animation speed multiplier. Lower values feel calmer and more elegant.
///   - waveComplexity: Controls the frequency of the waveforms. Use subtle values for a premium feel.
///   - amplitudeFactor: Scales line height relative to the available canvas height.
///   - content: A view builder closure that produces the content displayed above the background.
///
/// - Usage:
/// ```swift
/// EnsembleBackground(lineCount: 50, baseSpeed: 0.3, waveComplexity: 1.8, amplitudeFactor: 0.35) {
///     VStack(alignment: .leading, spacing: 16) {
///         EnsembleLabel("Dashboard", typography: .title1)
///         // Your content here
///     }
///     .padding()
/// }
/// ```
public struct WaveBackground<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.aiTheme) private var theme

    // MARK: - Parámetros de Configuración
    var lineCount: Int = 45
    var baseSpeed: Double = 0.25 // Velocidad más lenta para un look más elegante y "pro"
    var waveComplexity: Double = 1.8 // Frecuencia de las curvas
    var amplitudeFactor: Double = 0.35 // Qué tan altas son las olas con respecto a la pantalla

    /// The foreground content rendered on top of the animated background.
    let content: () -> Content

    /// Creates an animated Ensemble background container from a model.
    ///
    /// - Parameters:
    ///   - model: The value that describes the animated mesh.
    ///   - content: Content to display above the animated background.
    public init(
        _ model: WaveBackgroundModel,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.lineCount = model.lineCount
        self.baseSpeed = model.baseSpeed
        self.waveComplexity = model.waveComplexity
        self.amplitudeFactor = model.amplitudeFactor
        self.content = content
    }

    /// Creates an animated Ensemble background container.
    ///
    /// - Parameters:
    ///   - lineCount: Number of animated lines that form the mesh (default: 45).
    ///   - baseSpeed: Global animation speed multiplier (default: 0.25).
    ///   - waveComplexity: Frequency of the waveforms (default: 1.8).
    ///   - amplitudeFactor: Relative height of the waves as a fraction of the canvas (default: 0.35).
    ///   - content: Content to display above the animated background.
    public init(
        lineCount: Int = 45,
        baseSpeed: Double = 0.25,
        waveComplexity: Double = 1.8,
        amplitudeFactor: Double = 0.35,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.lineCount = lineCount
        self.baseSpeed = baseSpeed
        self.waveComplexity = waveComplexity
        self.amplitudeFactor = amplitudeFactor
        self.content = content
    }

    /// Renders the animated background (Canvas) and overlays the provided content.
    public var body: some View {
        ZStack {
            TimelineView(.animation) { timeline in
                Canvas { context, size in
                    let time = timeline.date.timeIntervalSinceReferenceDate * baseSpeed
                    let isDark = colorScheme == .dark
                    let lineColor = isDark ? theme.colors.primary : theme.colors.secondary
                    
                    let steps = 80
                    let width = size.width
                    let height = size.height
                    let centerY = height * 0.5
                    let pi = Double.pi

                    for i in 0..<lineCount {
                        var path = Path()
                        let progress = Double(i) / Double(lineCount)
                        
                        let lineCenterY = centerY + (progress - 0.5) * (height * 0.2)
                        let phaseOffset = progress * pi * 3.5

                        let firstWave1 = sin(0.0 + time + phaseOffset)
                        let firstWave2 = cos(0.0 - time * 0.7 + phaseOffset * 0.3)
                        let firstY = lineCenterY + (firstWave1 + firstWave2) * (height * amplitudeFactor * 0.5)
                        path.move(to: CGPoint(x: -10, y: firstY))

                        for step in 0...steps {
                            let xProgress = Double(step) / Double(steps)
                            let x = (xProgress * 1.1 - 0.05) * width

                            let wave1Arg = (xProgress * pi * waveComplexity) + time + phaseOffset
                            let wave2Arg = (xProgress * pi * (waveComplexity * 1.4)) - (time * 0.6) + (phaseOffset * 0.7)

                            let wave1 = sin(wave1Arg)
                            let wave2 = cos(wave2Arg)

                            let lineAmplitude = height * amplitudeFactor * (0.3 + (progress * 0.7))

                            let yOffset = (wave1 + wave2 * 0.5) * lineAmplitude * 0.4
                            let y = lineCenterY + yOffset

                            path.addLine(to: CGPoint(x: x, y: y))
                        }

                        let depthOpacity = sin(progress * pi)
                        let finalOpacity = (isDark ? 0.18 : 0.09) * depthOpacity

                        context.stroke(
                            path,
                            with: .color(lineColor.opacity(finalOpacity)),
                            lineWidth: 0.8
                        )
                    }
                }
            }
            .background(theme.colors.background)
            .ignoresSafeArea()
            content()
        }
    }
}

#if DEBUG
#Preview {
    DashboardView()
}

struct DashboardView: View {
    var body: some View {
        WaveBackground(lineCount: 50, baseSpeed: 0.4) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Example Title")

                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.primary.opacity(0.05))
                        .frame(height: 150)
                        .overlay(Text("Contenido Pro").foregroundColor(.secondary))
                }
                .padding()
            }
        }
    }
}
#endif
