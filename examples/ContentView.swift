import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var receivedXML: String = ""
    @State private var isDragOver = false

    var body: some View {
        VStack(spacing: 20) {
            Text("FCP Workflow Extension POC")
                .font(.title)
                .padding()

            // Drop Zone for receiving FCPXML from Final Cut Pro
            dropZone

            // Display received XML
            if !receivedXML.isEmpty {
                xmlDisplay

                // Drag source to send XML back to Final Cut Pro
                dragSource
            }
        }
        .frame(width: 600, height: 500)
        .padding()
    }

    // MARK: - Drop Zone
    private var dropZone: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(isDragOver ? Color.blue.opacity(0.2) : Color.gray.opacity(0.1))
            .overlay(
                VStack {
                    Image(systemName: "arrow.down.doc")
                        .font(.system(size: 48))
                        .foregroundColor(isDragOver ? .blue : .gray)
                    Text("Drop FCPXML from Final Cut Pro")
                        .foregroundColor(isDragOver ? .blue : .gray)
                }
            )
            .frame(height: 150)
            .onDrop(of: [.fileURL, .xml], isTargeted: $isDragOver) { providers in
                handleDrop(providers: providers)
            }
    }

    // MARK: - XML Display
    private var xmlDisplay: some View {
        ScrollView {
            Text(receivedXML)
                .font(.system(.caption, design: .monospaced))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
        }
        .frame(height: 200)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
    }

    // MARK: - Drag Source
    private var dragSource: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(Color.green.opacity(0.2))
            .overlay(
                VStack {
                    Image(systemName: "arrow.up.doc")
                        .font(.system(size: 36))
                        .foregroundColor(.green)
                    Text("Drag to Final Cut Pro")
                        .foregroundColor(.green)
                }
            )
            .frame(height: 100)
            .onDrag {
                provideFCPXML()
            }
    }

    // MARK: - Drop Handler
    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first else { return false }

        // Try to load as file URL first
        if provider.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) {
            provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, error in
                if let data = item as? Data,
                   let url = URL(dataRepresentation: data, relativeTo: nil) {
                    loadXMLFromURL(url)
                }
            }
            return true
        }

        // Try to load as XML data
        if provider.hasItemConformingToTypeIdentifier(UTType.xml.identifier) {
            provider.loadDataRepresentation(forTypeIdentifier: UTType.xml.identifier) { data, error in
                if let data = data,
                   let xmlString = String(data: data, encoding: .utf8) {
                    DispatchQueue.main.async {
                        self.receivedXML = xmlString
                    }
                }
            }
            return true
        }

        return false
    }

    private func loadXMLFromURL(_ url: URL) {
        do {
            let xmlString = try String(contentsOf: url, encoding: .utf8)
            DispatchQueue.main.async {
                self.receivedXML = xmlString
            }
        } catch {
            print("Error loading XML: \(error)")
        }
    }

    // MARK: - Drag Provider
    private func provideFCPXML() -> NSItemProvider {
        let provider = NSItemProvider()

        // Provide as XML data
        if let data = receivedXML.data(using: .utf8) {
            provider.registerDataRepresentation(
                forTypeIdentifier: UTType.xml.identifier,
                visibility: .all
            ) { completion in
                completion(data, nil)
                return nil
            }
        }

        return provider
    }
}

#Preview {
    ContentView()
}
