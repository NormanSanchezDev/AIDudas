import AIDomain
import AIDesign
import ImagePlayground
import SwiftUI

/// A generated picture, or the button that creates it with Image Playground.
public struct ImageArtifactView: View {
    @Environment(\.aiTheme) private var theme
    @Environment(\.supportsImagePlayground) private var supportsImagePlayground
    @State private var isPlaygroundPresented = false

    private let artifact: AgentArtifact
    private let onCreate: (URL) -> Void

    public init(artifact: AgentArtifact, onCreate: @escaping (URL) -> Void) {
        self.artifact = artifact
        self.onCreate = onCreate
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(artifact.title, systemImage: "photo")
                .font(theme.typography.headline)
                .foregroundStyle(theme.colors.textPrimary)

            if let url = artifact.fileURL {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .scaledToFit()
                } placeholder: {
                    ProgressView()
                }
                .clipShape(.rect(cornerRadius: 12))
                .accessibilityLabel(Text(artifact.content))
            } else {
                Text(artifact.content)
                    .font(theme.typography.footnote)
                    .foregroundStyle(theme.colors.textSecondary)

                if supportsImagePlayground {
                    Button("chat.action.generateImage", systemImage: "wand.and.sparkles") {
                        isPlaygroundPresented = true
                    }
                    .buttonStyle(.bordered)
                } else {
                    Text("chat.image.unsupported")
                        .font(theme.typography.caption)
                        .foregroundStyle(theme.colors.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .imagePlaygroundSheet(isPresented: $isPlaygroundPresented, concept: artifact.content) { url in
            onCreate(url)
        }
    }
}

/// A generated Markdown document with its share button.
public struct DocumentArtifactView: View {
    @Environment(\.aiTheme) private var theme

    private let artifact: AgentArtifact

    public init(artifact: AgentArtifact) {
        self.artifact = artifact
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(artifact.title, systemImage: "doc.richtext")
                    .font(theme.typography.headline)
                    .foregroundStyle(theme.colors.textPrimary)

                Spacer()

                if let url = artifact.fileURL {
                    ShareLink(item: url)
                        .labelStyle(.iconOnly)
                }
            }

            Divider()

            MarkdownContentView(markdown: artifact.content)
        }
        .padding(14)
        .background(theme.colors.surfaceSubtle, in: .rect(cornerRadius: 16))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(theme.colors.border, lineWidth: 1)
        }
    }
}
