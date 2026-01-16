//
//  WorkflowMainView.swift
//  Shared
//
//  Main UI view shared between the standalone app and FCP workflow extension.
//
//  ARCHITECTURE NOTE:
//  This view supports two initialization modes:
//  1. Extension mode: Service is injected from ViewController (showFileButtons: false)
//  2. App mode: Service is created by this view (default init, showFileButtons: true)
//
//  This dual-initialization pattern allows the same UI to work in both contexts
//  while adapting behavior appropriately (file buttons in app, drag-only in extension).
//

import SwiftUI
import UniformTypeIdentifiers

struct WorkflowMainView: View {

    // MARK: - Properties

    /// The service managing FCPXML state and operations
    /// Using @ObservedObject (not @StateObject) because ownership varies by context
    @ObservedObject var service: FCPXMLService

    /// Whether to show file operation buttons (app only)
    let showFileButtons: Bool

    // MARK: - Initialization

    /// Extension mode: Service injected from ViewController
    /// - Parameters:
    ///   - service: The FCPXMLService instance owned by the ViewController
    ///   - showFileButtons: Whether to show file operation buttons (default: false for extension)
    init(service: FCPXMLService, showFileButtons: Bool = false) {
        self.service = service
        self.showFileButtons = showFileButtons
    }

    /// App mode: Creates its own service and shows file buttons
    init() {
        self.service = FCPXMLService()
        self.showFileButtons = true
    }

    // MARK: - Body

    var body: some View {
        VStack(spacing: 20) {
            Text("FCP Workflow Extension POC")
                .font(.title)
                .padding()

            // File operations toolbar (app only)
            if showFileButtons {
                fileOperationsToolbar
            }

            // Drop Zone for receiving FCPXML
            dropZone

            // Display received XML and drag source
            if service.hasXML {
                xmlDisplay
                dragSource
            }

            // Status message
            if let message = service.statusMessage {
                Text(message)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.horizontal)
            }
        }
        .frame(width: 600, height: 500)
        .padding()
        .onReceive(NotificationCenter.default.publisher(for: .fcpxmlFileSelected)) { notification in
            handleFileSelectedNotification(notification)
        }
        .onReceive(NotificationCenter.default.publisher(for: .saveFCPXMLRequested)) { _ in
            handleSaveRequest()
        }
    }

    // MARK: - UI Components

    /// File operations toolbar with Open and Save buttons (app only)
    private var fileOperationsToolbar: some View {
        HStack(spacing: 12) {
            Button(action: handleOpenFile) {
                Label("Open FCPXML", systemImage: "doc.badge.plus")
            }
            .buttonStyle(.bordered)
            .keyboardShortcut("o", modifiers: .command)

            Button(action: handleSaveFile) {
                Label("Save FCPXML", systemImage: "square.and.arrow.down")
            }
            .buttonStyle(.bordered)
            .disabled(!service.hasXML)
            .keyboardShortcut("s", modifiers: .command)
        }
        .padding(.horizontal)
    }

    /// Drop zone for receiving FCPXML from Final Cut Pro or file system
    private var dropZone: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(service.isDragOver ? Color.blue.opacity(0.2) : Color.gray.opacity(0.1))
            .overlay(
                VStack {
                    Image(systemName: "arrow.down.doc")
                        .font(.system(size: 48))
                        .foregroundColor(service.isDragOver ? .blue : .gray)
                    Text("Drop FCPXML from Final Cut Pro")
                        .foregroundColor(service.isDragOver ? .blue : .gray)
                }
            )
            .frame(height: 150)
            .onDrop(of: [.fileURL, .xml], isTargeted: $service.isDragOver) { providers in
                Task {
                    return await service.handleDrop(providers: providers)
                }
                return true
            }
    }

    /// XML content display area
    private var xmlDisplay: some View {
        ScrollView {
            Text(service.receivedXML)
                .font(.system(.caption, design: .monospaced))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
        }
        .frame(height: 200)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
    }

    /// Drag source for sending modified FCPXML back to Final Cut Pro
    private var dragSource: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(Color.green.opacity(0.2))
            .overlay(
                VStack {
                    Image(systemName: "arrow.up.doc")
                        .font(.system(size: 36))
                        .foregroundColor(.green)
                    Text("Drag renamed project to Final Cut Pro")
                        .foregroundColor(.green)
                }
            )
            .frame(height: 100)
            .onDrag {
                service.provideFCPXML()
            }
    }

    // MARK: - Action Handlers

    /// Handle open file button press
    private func handleOpenFile() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.message = "Select an FCPXML file"
        panel.allowedContentTypes = [.xml]

        if panel.runModal() == .OK, let url = panel.url {
            do {
                try service.loadXML(from: url)
            } catch {
                service.statusMessage = "Error loading file: \(error.localizedDescription)"
            }
        }
    }

    /// Handle save file button press
    private func handleSaveFile() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.xml]
        panel.nameFieldStringValue = "export.fcpxml"
        panel.message = "Save modified FCPXML"

        if panel.runModal() == .OK, let url = panel.url {
            do {
                let modifiedXML = service.generateExportXML()
                try modifiedXML.write(to: url, atomically: true, encoding: .utf8)
                service.statusMessage = "Saved to \(url.lastPathComponent)"
            } catch {
                service.statusMessage = "Error saving file: \(error.localizedDescription)"
            }
        }
    }

    /// Handle file selected notification from menu command
    private func handleFileSelectedNotification(_ notification: Notification) {
        if let url = notification.object as? URL {
            do {
                try service.loadXML(from: url)
            } catch {
                service.statusMessage = "Error loading file: \(error.localizedDescription)"
            }
        }
    }

    /// Handle save request notification from menu command
    private func handleSaveRequest() {
        handleSaveFile()
    }
}

// MARK: - Notification Names

extension Notification.Name {
    /// Posted when a file is selected via menu command
    static let fcpxmlFileSelected = Notification.Name("fcpxmlFileSelected")

    /// Posted when save is requested via menu command
    static let saveFCPXMLRequested = Notification.Name("saveFCPXMLRequested")
}

// MARK: - Preview

#Preview {
    WorkflowMainView()
}
