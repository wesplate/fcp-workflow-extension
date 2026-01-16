//
//  FCPWorkflowExtensionApp.swift
//  FCPWorkflowExtension
//
//  Created by Wes on 12/30/25.
//

import SwiftUI
import UniformTypeIdentifiers

@main
struct FCPWorkflowExtensionApp: App {
    var body: some Scene {
        WindowGroup {
            // Use shared view with default init (creates service, shows file buttons)
            WorkflowMainView()
        }
        .commands {
            CommandGroup(after: .newItem) {
                Button("Open FCPXML...") {
                    openFCPXMLFile()
                }
                .keyboardShortcut("O", modifiers: .command)

                Divider()

                Button("Save FCPXML...") {
                    saveFCPXMLFile()
                }
                .keyboardShortcut("S", modifiers: .command)
            }
        }
    }

    // MARK: - Menu Command Handlers

    /// Handle File > Open FCPXML menu command
    private func openFCPXMLFile() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.message = "Select an FCPXML file"
        panel.allowedContentTypes = [.xml]

        if panel.runModal() == .OK, let url = panel.url {
            // Post notification that will be received by WorkflowMainView
            NotificationCenter.default.post(
                name: .fcpxmlFileSelected,
                object: url
            )
        }
    }

    /// Handle File > Save FCPXML menu command
    private func saveFCPXMLFile() {
        // Post notification to trigger save in WorkflowMainView
        NotificationCenter.default.post(
            name: .saveFCPXMLRequested,
            object: nil
        )
    }
}
