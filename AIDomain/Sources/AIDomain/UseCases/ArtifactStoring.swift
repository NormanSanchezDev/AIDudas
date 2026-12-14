import Foundation

public protocol ArtifactStoring: Sendable {
    func saveDocument(_ markdown: String, title: String, id: UUID) throws -> URL
    func saveImage(at source: URL, id: UUID) throws -> URL
}
