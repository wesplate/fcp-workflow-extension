//
//  WorkflowExtensionViewController.swift
//  WorkflowExtension
//
//  Created by Wes on 12/30/25.
//

import FCPExtensionKit
import SwiftUI
import Combine

/// ViewController that hosts the SwiftUI WorkflowMainView in a Final Cut Pro workflow extension.
///
/// Subclasses FCPWorkflowExtensionViewController from FCPExtensionKit so the binary
/// links a shared framework rather than duplicating scaffolding code (satisfies Guideline 4.3a).
///
/// CRITICAL ARCHITECTURE NOTE:
/// The FCPXMLService instance MUST be created at the ViewController level, not the SwiftUI view level.
/// Final Cut Pro's extension lifecycle frequently destroys and recreates views (especially after operations
/// complete), which would reset a @StateObject service and lose all state. By keeping the service here,
/// it persists across the extension's lifecycle, maintaining XML content and UI state even when FCP
/// hides/shows the extension.
///
/// NUCLEAR OPTION:
/// We override loadView() and viewDidLoad() entirely to keep the Combine-driven NSHostingView
/// recreation pattern. The base class sets NSHostingView directly as self.view, but we need a
/// plain NSView container so we can remove/re-add the hosting view as a subview on each change.
@MainActor
class WorkflowExtensionViewController: FCPWorkflowExtensionViewController<WorkflowMainView> {

    // MARK: - Properties

    // Service instance persists for the lifetime of the ViewController (entire extension session)
    // This prevents state loss when FCP destroys/recreates the SwiftUI view hierarchy
    private let fcpxmlService = FCPXMLService()

    // Hold reference to hosting view to prevent premature deallocation
    private var hostingView: NSHostingView<WorkflowMainView>?

    // Combine cancellables for service observation
    private var cancellables = Set<AnyCancellable>()

    // MARK: - FCPWorkflowExtensionViewController Overrides

    override func loadView() {
        // Don't use base class loadView() — it would set NSHostingView as self.view directly,
        // which prevents the nuclear option (remove/re-add hosting view as subview).
        // We need a plain container NSView instead.
        self.view = NSView()
    }

    override func viewDidLoad() {
        // super.viewDidLoad() calls configureServices() — no-op for this POC (no logging/analytics)
        super.viewDidLoad()

        print("🔧 WorkflowExtensionViewController: viewDidLoad - creating hosting view")

        setupHostingView()
        setupServiceObservation()
    }

    override func viewWillAppear() {
        super.viewWillAppear()
        print("🔧 Extension view will appear - Service has XML: \(fcpxmlService.hasXML)")
    }

    // MARK: - Setup

    /// Create and configure the NSHostingView with the SwiftUI view
    private func setupHostingView() {
        // Inject the persistent service into the SwiftUI view
        // showFileButtons: false because extension uses drag-drop only
        let contentView = WorkflowMainView(service: fcpxmlService, showFileButtons: false)
        let hosting = NSHostingView(rootView: contentView)

        hosting.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(hosting)

        // Pin hosting view to fill entire container
        NSLayoutConstraint.activate([
            hosting.topAnchor.constraint(equalTo: view.topAnchor),
            hosting.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            hosting.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hosting.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        hostingView = hosting
    }

    /// Set up service observation for the nuclear option workaround
    private func setupServiceObservation() {
        // CRITICAL WORKAROUND FOR FCP EXTENSION RENDERING:
        // SwiftUI's reactive rendering can fail in FCP extension context.
        // NUCLEAR OPTION: Destroy and recreate the entire NSHostingView when service changes.
        // This ensures UI updates are reliably reflected, even when SwiftUI's normal
        // reactive mechanisms fail in the FCP extension environment.
        // Debounce collapses multiple objectWillChange firings within the same run loop turn
        // into a single recreation. A single drop sets both receivedXML and statusMessage,
        // which would otherwise cause two back-to-back recreations.
        fcpxmlService.objectWillChange
            .debounce(for: .zero, scheduler: RunLoop.main)
            .sink { [weak self] _ in
                guard let self = self else { return }
                print("🔄 WorkflowExtensionViewController: Recreating entire hosting view")
                self.recreateHostingView()
            }
            .store(in: &cancellables)
    }

    /// Recreate the entire hosting view (nuclear option for FCP rendering issues)
    private func recreateHostingView() {
        // Remove old hosting view
        hostingView?.removeFromSuperview()

        // Create fresh hosting view with updated service state
        let newContentView = WorkflowMainView(service: fcpxmlService, showFileButtons: false)
        let newHosting = NSHostingView(rootView: newContentView)

        newHosting.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(newHosting)

        NSLayoutConstraint.activate([
            newHosting.topAnchor.constraint(equalTo: view.topAnchor),
            newHosting.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            newHosting.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            newHosting.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        hostingView = newHosting
    }
}
