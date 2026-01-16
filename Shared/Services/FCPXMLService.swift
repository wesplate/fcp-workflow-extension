//
//  FCPXMLService.swift
//  Shared
//
//  Service for managing FCPXML state and operations.
//
//  ARCHITECTURE NOTE:
//  This service follows a specific ownership pattern:
//  - In the app: Service is created by the SwiftUI view (default init)
//  - In the extension: Service is created and owned by ViewController and injected
//
//  The extension pattern is critical because FCP frequently destroys/recreates
//  SwiftUI views, which would lose state if the service was a @StateObject.
//  By keeping the service at the ViewController level, state persists across
//  the extension's entire lifecycle.
//

import Foundation
import SwiftUI
import Combine
import UniformTypeIdentifiers

/// Service for managing FCPXML operations and state.
/// Marked with @MainActor to ensure all UI updates happen on the main thread.
@MainActor
class FCPXMLService: ObservableObject {

    // MARK: - Published State

    /// The currently loaded FCPXML content
    @Published var receivedXML: String = ""

    /// Whether a drag operation is currently hovering over the drop zone
    @Published var isDragOver: Bool = false

    /// Optional status message for user feedback
    @Published var statusMessage: String?

    // MARK: - Computed Properties

    /// Whether valid XML content is loaded
    var hasXML: Bool {
        !receivedXML.isEmpty
    }

    // MARK: - Public Methods

    /// Load FCPXML from a file URL
    /// - Parameter url: URL of the FCPXML file to load
    /// - Throws: File reading errors
    func loadXML(from url: URL) throws {
        let xmlString = try String(contentsOf: url, encoding: .utf8)
        self.receivedXML = xmlString
        self.statusMessage = "Loaded FCPXML from \(url.lastPathComponent)"
    }

    /// Handle dropped items from drag-and-drop operation
    /// - Parameter providers: Array of NSItemProviders from the drop
    /// - Returns: True if the drop was accepted and processed
    func handleDrop(providers: [NSItemProvider]) async -> Bool {
        guard let provider = providers.first else { return false }

        // Try to load as file URL first
        if provider.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) {
            do {
                if let data = try await provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier) as? Data,
                   let url = URL(dataRepresentation: data, relativeTo: nil) {
                    try await loadXMLFromURL(url)
                    return true
                }
            } catch {
                print("Error loading file URL: \(error)")
                await MainActor.run {
                    self.statusMessage = "Error loading file: \(error.localizedDescription)"
                }
            }
        }

        // Try to load as direct XML data
        if provider.hasItemConformingToTypeIdentifier(UTType.xml.identifier) {
            do {
                let data = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Data, Error>) in
                    provider.loadDataRepresentation(forTypeIdentifier: UTType.xml.identifier) { data, error in
                        if let error = error {
                            continuation.resume(throwing: error)
                        } else if let data = data {
                            continuation.resume(returning: data)
                        } else {
                            continuation.resume(throwing: NSError(domain: "FCPXMLService", code: -1, userInfo: [NSLocalizedDescriptionKey: "No data returned"]))
                        }
                    }
                }

                if let xmlString = String(data: data, encoding: .utf8) {
                    self.receivedXML = xmlString
                    self.statusMessage = "Loaded FCPXML from drag-and-drop"
                    return true
                }
            } catch {
                print("Error loading XML data: \(error)")
                await MainActor.run {
                    self.statusMessage = "Error loading XML: \(error.localizedDescription)"
                }
            }
        }

        return false
    }

    /// Generate modified FCPXML for export (adds timestamp to project name)
    /// - Returns: Modified XML string with timestamp
    func generateExportXML() -> String {
        return addTimestampToProjectName(receivedXML)
    }

    /// Provide NSItemProvider for drag-out operations
    /// - Returns: NSItemProvider containing the modified FCPXML as a temp file
    func provideFCPXML() -> NSItemProvider {
        // Write XML to a temporary file with .fcpxml extension
        let tempDir = FileManager.default.temporaryDirectory
        let tempFile = tempDir.appendingPathComponent("export.fcpxml")

        do {
            // Modify the XML to add timestamp to project name
            let modifiedXML = generateExportXML()
            try modifiedXML.write(to: tempFile, atomically: true, encoding: .utf8)

            // Provide the file URL directly
            let provider = NSItemProvider(contentsOf: tempFile)
            return provider ?? NSItemProvider()
        } catch {
            print("Error writing temp file: \(error)")
            self.statusMessage = "Error creating export file: \(error.localizedDescription)"
            return NSItemProvider()
        }
    }

    /// Reset the service to initial state
    func reset() {
        receivedXML = ""
        isDragOver = false
        statusMessage = nil
    }

    // MARK: - Private Methods

    /// Load XML from a URL (async version for use in async contexts)
    private func loadXMLFromURL(_ url: URL) async throws {
        let xmlString = try String(contentsOf: url, encoding: .utf8)
        self.receivedXML = xmlString
        self.statusMessage = "Loaded FCPXML from \(url.lastPathComponent)"
    }

    /// Add timestamp to the project name in FCPXML
    /// - Parameter xml: Original XML string
    /// - Returns: Modified XML with timestamped project name
    private func addTimestampToProjectName(_ xml: String) -> String {
        // Generate timestamp suffix
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        let timestamp = formatter.string(from: Date())

        // Find and modify project name attribute in <project name="..."> tag
        var modifiedXML = xml

        // Pattern: <project ...name="ProjectName"...>
        // Captures: $1 = everything before the name value, $2 = the name value, $3 = closing quote
        let pattern = #"(<project\s[^>]*name=")([^"]+)(")"#
        if let regex = try? NSRegularExpression(pattern: pattern, options: []) {
            let range = NSRange(modifiedXML.startIndex..., in: modifiedXML)
            modifiedXML = regex.stringByReplacingMatches(
                in: modifiedXML,
                options: [],
                range: range,
                withTemplate: "$1$2_\(timestamp)$3"
            )
        }

        return modifiedXML
    }
}
