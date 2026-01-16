import Foundation

/// Handler for FCPXML data exchange with Final Cut Pro
struct FCPXMLHandler {

    // MARK: - Validation

    /// Validates if the XML string is valid FCPXML
    static func isValidFCPXML(_ xmlString: String) -> Bool {
        guard xmlString.contains("<fcpxml") else { return false }

        // Basic validation - could be expanded with XMLParser
        return true
    }

    /// Extracts the FCPXML version from the XML string
    static func extractVersion(_ xmlString: String) -> String? {
        // Simple regex to extract version attribute
        // Example: <fcpxml version="1.11">
        if let range = xmlString.range(of: #"version="([0-9.]+)""#, options: .regularExpression) {
            let versionString = String(xmlString[range])
            return versionString.replacingOccurrences(of: "version=", with: "")
                .replacingOccurrences(of: "\"", with: "")
        }
        return nil
    }

    // MARK: - Parsing

    /// Parse FCPXML and extract basic information
    static func parseBasicInfo(_ xmlString: String) -> FCPXMLInfo? {
        guard let data = xmlString.data(using: .utf8) else { return nil }

        let parser = XMLParser(data: data)
        let delegate = FCPXMLParserDelegate()
        parser.delegate = delegate

        if parser.parse() {
            return delegate.info
        }

        return nil
    }

    // MARK: - Generation

    /// Creates a minimal valid FCPXML document (for testing)
    static func createMinimalFCPXML() -> String {
        return """
        <?xml version="1.0" encoding="UTF-8"?>
        <!DOCTYPE fcpxml>
        <fcpxml version="1.11">
            <resources>
                <format id="r1" name="FFVideoFormat1080p25" frameDuration="100/2500s" width="1920" height="1080"/>
            </resources>
            <library>
                <event name="Test Event">
                    <project name="Test Project">
                        <sequence format="r1" tcStart="0s" tcFormat="NDF" audioLayout="stereo" audioRate="48k">
                            <spine>
                            </spine>
                        </sequence>
                    </project>
                </event>
            </library>
        </fcpxml>
        """
    }
}

// MARK: - Data Models

struct FCPXMLInfo {
    var version: String?
    var hasResources: Bool = false
    var hasLibrary: Bool = false
    var hasProject: Bool = false
    var projectName: String?
}

// MARK: - XML Parser Delegate

class FCPXMLParserDelegate: NSObject, XMLParserDelegate {
    var info = FCPXMLInfo()

    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String : String] = [:]) {

        switch elementName {
        case "fcpxml":
            info.version = attributeDict["version"]
        case "resources":
            info.hasResources = true
        case "library":
            info.hasLibrary = true
        case "project":
            info.hasProject = true
            info.projectName = attributeDict["name"]
        default:
            break
        }
    }
}

// MARK: - Extensions

extension FCPXMLInfo: CustomStringConvertible {
    var description: String {
        var parts: [String] = []

        if let version = version {
            parts.append("Version: \(version)")
        }
        if hasProject, let name = projectName {
            parts.append("Project: \(name)")
        }
        parts.append("Resources: \(hasResources ? "Yes" : "No")")
        parts.append("Library: \(hasLibrary ? "Yes" : "No")")

        return parts.joined(separator: " | ")
    }
}
