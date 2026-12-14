//
//  AITheme+Environment.swift
//  AIDudas
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

public extension EnvironmentValues {
    @Entry var aiTheme: AITheme = .adaptive
}

public extension AITheme {
    static let light = AITheme(
        colors: AIColors(
            // Verde vibrante selva iluminada (#228B5A) tomado de las hojas iluminadas del ícono
            primary: Color(red: 0.133, green: 0.545, blue: 0.353),
            // Cyan eléctrico (#00C8E6) del destello IA con contraste legible en fondo claro
            secondary: Color(red: 0.000, green: 0.784, blue: 0.902),
            // Verde menta muy luminoso y cálido (#F4FAF6) inspirado en el resplandor solar de la selva
            background: Color(red: 0.957, green: 0.980, blue: 0.965),
            // Blanco puro para máximo contraste con las tarjetas y burbujas
            surface: Color.white,
            // Tinte verde agua / hoja suave (#E4F3EA) para burbujas y elementos secundarios
            surfaceSubtle: Color(red: 0.894, green: 0.953, blue: 0.918).opacity(0.85),
            // Borde fresco en verde bosque (#1B5E3F)
            border: Color(red: 0.106, green: 0.369, blue: 0.247).opacity(0.18),
            // Verde bosque muy oscuro (#0D281B) para texto nítido con personalidad de marca
            textPrimary: Color(red: 0.051, green: 0.157, blue: 0.106),
            // Verde oliva/bosque medio (#385948) para subtítulos y metadatos
            textSecondary: Color(red: 0.220, green: 0.349, blue: 0.282),
            onPrimary: Color.white
        )
    )

    static let dark = AITheme(
        colors: AIColors(
            // Verde hoja brillante (#34B37A) con alta vibrancia en modo oscuro
            primary: Color(red: 0.204, green: 0.702, blue: 0.478),
            // Cyan eléctrico puro (#00E5FF) del destello del perezoso
            secondary: Color(red: 0.000, green: 0.898, blue: 1.000),
            // Obsidiana selva nocturna (#0C1412) del ícono Dark Mode
            background: Color(red: 0.047, green: 0.078, blue: 0.071),
            // Pizarra bosque oscuro (#13211E) para tarjetas elevadas
            surface: Color(red: 0.075, green: 0.129, blue: 0.118),
            // Verde pino profundo (#1A2E2A) para superficies sutiles
            surfaceSubtle: Color(red: 0.102, green: 0.180, blue: 0.165).opacity(0.85),
            // Borde luminoso sutil con tinte verde-cyan
            border: Color(red: 0.204, green: 0.702, blue: 0.478).opacity(0.24),
            // Blanco menta muy limpio (#F2FAF6)
            textPrimary: Color(red: 0.949, green: 0.980, blue: 0.965),
            // Verde grisáceo claro (#8CA89B)
            textSecondary: Color(red: 0.549, green: 0.659, blue: 0.608),
            onPrimary: Color.white
        )
    )

    /// Automatically adapts theme colors to the active light or dark appearance.
    static let adaptive = AITheme(
        colors: AIColors(
            primary: Color.aiAdaptive(light: AITheme.light.colors.primary, dark: AITheme.dark.colors.primary),
            secondary: Color.aiAdaptive(light: AITheme.light.colors.secondary, dark: AITheme.dark.colors.secondary),
            background: Color.aiAdaptive(light: AITheme.light.colors.background, dark: AITheme.dark.colors.background),
            surface: Color.aiAdaptive(light: AITheme.light.colors.surface, dark: AITheme.dark.colors.surface),
            surfaceSubtle: Color.aiAdaptive(light: AITheme.light.colors.surfaceSubtle, dark: AITheme.dark.colors.surfaceSubtle),
            border: Color.aiAdaptive(light: AITheme.light.colors.border, dark: AITheme.dark.colors.border),
            textPrimary: Color.aiAdaptive(light: AITheme.light.colors.textPrimary, dark: AITheme.dark.colors.textPrimary),
            textSecondary: Color.aiAdaptive(light: AITheme.light.colors.textSecondary, dark: AITheme.dark.colors.textSecondary),
            onPrimary: Color.aiAdaptive(light: AITheme.light.colors.onPrimary, dark: AITheme.dark.colors.onPrimary)
        )
    )
}

private struct AIThemeModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    let lightTheme: AITheme
    let darkTheme: AITheme

    func body(content: Content) -> some View {
        content
            .environment(\.aiTheme, colorScheme == .dark ? darkTheme : lightTheme)
    }
}

public extension View {
    /// Injects an `AITheme` into the environment that reacts to light and dark mode changes.
    func aiTheme(light: AITheme = .light, dark: AITheme = .dark) -> some View {
        modifier(AIThemeModifier(lightTheme: light, darkTheme: dark))
    }
}

private struct AdaptiveColorStyle: ShapeStyle, Hashable {
    let light: Color
    let dark: Color

    func resolve(in environment: EnvironmentValues) -> Color.ResolvedHDR {
        let selected = environment.colorScheme == .dark ? dark : light
        return selected.resolveHDR(in: environment)
    }
}

private extension Color {
    static func aiAdaptive(light: Color, dark: Color) -> Color {
        Color(AdaptiveColorStyle(light: light, dark: dark))
    }
}
