import AIDomain
import Foundation

/// Saves generated documents and pictures so they can be shown and shared.
public nonisolated struct ArtifactFileStore: ArtifactStoring {
    private let directory: URL

    public init(directory: URL = URL.cachesDirectory.appending(path: "artifacts")) {
        self.directory = directory
    }

    /// Writes a Markdown document and returns where it was saved.
    public func saveDocument(_ markdown: String, title: String, id: UUID) throws -> URL {
        let url = try fileURL(named: "\(sanitized(title)).md", id: id)
        try Data(markdown.utf8).write(to: url, options: .atomic)
        return url
    }

    /// Copies a picture out of its temporary location and returns the new one.
    public func saveImage(at source: URL, id: UUID) throws -> URL {
        let url = try fileURL(named: "image.\(source.pathExtension.isEmpty ? "png" : source.pathExtension)", id: id)
        try? FileManager.default.removeItem(at: url)
        try FileManager.default.copyItem(at: source, to: url)
        return url
    }

    private func fileURL(named name: String, id: UUID) throws -> URL {
        let folder = directory.appending(path: id.uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appending(path: name)
    }

    private func sanitized(_ title: String) -> String {
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: " -_"))
        let cleaned = String(title.unicodeScalars.filter { allowed.contains($0) })
            .trimmingCharacters(in: .whitespaces)
        return cleaned.isEmpty ? "document" : String(cleaned.prefix(60))
    }
}
