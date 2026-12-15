//
//  ErrorView.swift
//  AIDudas
//
//  Created by Norman Sánchez on 13/12/26.
//

import AIDesign
import SwiftUI

public struct ErrorView<Content: View>: View {
    @Environment(\.aiTheme) private var theme

    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        VStack(spacing: 24) {
            headerError
            content
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            theme.colors.background
                .ignoresSafeArea()
        }
    }

    @ViewBuilder
    private var headerError: some View {
        VStack(spacing: 16) {
            Image(systemName: "ladybug")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 88, maxHeight: 88)
                .foregroundStyle(theme.colors.primary)

            Text(LocalizedStringKey("common.error.title"))
                .font(Font.system(size: 36).bold())
                .multilineTextAlignment(.center)
                .fontDesign(.serif)
                .foregroundStyle(theme.colors.textPrimary)
        }
        .padding(24)
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(theme.colors.surface)
                .glassEffect()
        }
    }
}

#if DEBUG
#Preview {
    ErrorView {
        Text("Preview error details")
    }
    .aiTheme()
}
#endif
