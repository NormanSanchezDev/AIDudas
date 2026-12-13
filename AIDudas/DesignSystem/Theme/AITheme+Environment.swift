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
            primary: Color(red: 0.15, green: 0.35, blue: 0.92),
            secondary: Color(red: 0.36, green: 0.45, blue: 0.65),
            background: Color(red: 0.97, green: 0.98, blue: 1.00),
            surface: Color.white,
            surfaceSubtle: Color(red: 0.92, green: 0.94, blue: 0.98).opacity(0.84),
            border: Color(red: 0.36, green: 0.45, blue: 0.65).opacity(0.18),
            textPrimary: Color(red: 0.08, green: 0.12, blue: 0.20),
            textSecondary: Color(red: 0.40, green: 0.45, blue: 0.55),
            onPrimary: Color.white
        )
    )

    static let dark = AITheme(
        colors: AIColors(
            primary: Color(red: 0.38, green: 0.58, blue: 1.00),
            secondary: Color(red: 0.55, green: 0.65, blue: 0.85),
            background: Color(red: 0.045, green: 0.065, blue: 0.11),
            surface: Color(red: 0.085, green: 0.11, blue: 0.17),
            surfaceSubtle: Color(red: 0.13, green: 0.17, blue: 0.26).opacity(0.80),
            border: Color(red: 0.55, green: 0.65, blue: 0.85).opacity(0.24),
            textPrimary: Color(red: 0.95, green: 0.97, blue: 1.00),
            textSecondary: Color(red: 0.62, green: 0.68, blue: 0.78),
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
