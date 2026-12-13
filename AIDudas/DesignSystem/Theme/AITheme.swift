//
//  AITheme.swift
//  AIDudas
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

public struct AIColors: Sendable {
    public let primary: Color
    public let secondary: Color
    public let background: Color
    public let surface: Color
    public let surfaceSubtle: Color
    public let border: Color
    public let textPrimary: Color
    public let textSecondary: Color
    public let onPrimary: Color

    public init(
        primary: Color,
        secondary: Color,
        background: Color,
        surface: Color,
        surfaceSubtle: Color? = nil,
        border: Color? = nil,
        textPrimary: Color,
        textSecondary: Color,
        onPrimary: Color = .white
    ) {
        self.primary = primary
        self.secondary = secondary
        self.background = background
        self.surface = surface
        self.surfaceSubtle = surfaceSubtle ?? surface.opacity(0.75)
        self.border = border ?? secondary.opacity(0.18)
        self.textPrimary = textPrimary
        self.textSecondary = textSecondary
        self.onPrimary = onPrimary
    }
}

public struct AITypography: Sendable {
    public let largeTitle: Font
    public let title: Font
    public let title2: Font
    public let title3: Font
    public let headline: Font
    public let body: Font
    public let callout: Font
    public let subheadline: Font
    public let footnote: Font
    public let caption: Font

    public init(
        largeTitle: Font = .system(.largeTitle, design: .rounded, weight: .bold),
        title: Font = .system(.title, design: .rounded, weight: .semibold),
        title2: Font = .system(.title2, design: .rounded, weight: .semibold),
        title3: Font = .system(.title3, design: .rounded, weight: .medium),
        headline: Font = .system(.headline, design: .default, weight: .semibold),
        body: Font = .system(.body, design: .default, weight: .regular),
        callout: Font = .system(.callout, design: .default, weight: .regular),
        subheadline: Font = .system(.subheadline, design: .default, weight: .regular),
        footnote: Font = .system(.footnote, design: .default, weight: .regular),
        caption: Font = .system(.caption, design: .default, weight: .medium)
    ) {
        self.largeTitle = largeTitle
        self.title = title
        self.title2 = title2
        self.title3 = title3
        self.headline = headline
        self.body = body
        self.callout = callout
        self.subheadline = subheadline
        self.footnote = footnote
        self.caption = caption
    }
}

public struct AITheme: Sendable {
    public let colors: AIColors
    public let typography: AITypography

    public init(
        colors: AIColors,
        typography: AITypography = .init()
    ) {
        self.colors = colors
        self.typography = typography
    }
}
