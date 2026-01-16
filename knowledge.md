# Final Cut Pro Workflow Extension Knowledge Base

## Project Overview
Building a Final Cut Pro workflow extension to integrate custom functionality within the Final Cut Pro interface.

## Key Technologies

### Workflow Extensions
- Framework that allows third-party apps to integrate directly into Final Cut Pro's interface
- Built using Swift and SwiftUI
- Use the "Final Cut Pro Workflow Extension" template in Xcode
- Accessed via the Extensions button on the left side of Final Cut Pro's toolbar
- Eliminate need to switch between applications during editing

### FCPXML Format
- Specialized XML format for exchanging data between Final Cut Pro and third-party applications
- Current version: 1.10+ (required for object tracking and Cinematic mode features)
- Two formats:
  - `.fcpxml` - Plain text XML files
  - `.fcpxmld` - Bundle/package format (version 1.10+) for complex data like tracking information

### Professional Video Applications Framework
- Apple's framework for integrating with Final Cut Pro
- Enables data exchange and workflow extension creation
- Provides APIs for effects plug-ins for Final Cut Pro and Motion

## FCPXML Details

### Import/Export in Final Cut Pro
**Import:**
- File > Import > XML
- Double-click XML files in Finder
- Drag XML files onto Final Cut Pro icon
- Automatically generates clips, events, projects, and libraries

**Export:**
- File > Export XML
- Select library, events, projects, or clips
- Choose metadata view (controls exported information)
- Select XML version (current recommended unless legacy compatibility needed)

### Version History
- **FCPXML**: Modern format for Final Cut Pro X and later (organized by FCPX internal data structure)
- **XMEML**: Legacy format for Final Cut Pro 7 and earlier
- **Version 1.10+**: Required for advanced features (object tracking, Cinematic mode)

## Development Resources

### Official Documentation
- [Workflow Extensions](https://developer.apple.com/documentation/professional-video-applications/workflow-extensions)
- [Building a Workflow Extension](https://developer.apple.com/documentation/professional_video_applications/workflow_extensions/building_a_workflow_extension)
- [FCPXML Reference](https://developer.apple.com/documentation/professional-video-applications/fcpxml-reference)
- [Professional Video Applications](https://developer.apple.com/documentation/professional_video_applications)
- [Apple Support: Use XML to transfer projects](https://support.apple.com/guide/final-cut-pro/use-xml-to-transfer-projects-verdbd66ae/mac)
- [Apple Support: Use workflow extensions](https://support.apple.com/en-us/101630)
- [FCP Cafe: Workflow Extensions](https://fcp.cafe/developers/workflowextensions/)
- [FCP Cafe: FCPXML](https://fcp.cafe/developers/fcpxml/)

### GitHub Resources
- [CommandPost/FinalCutProFrameworks](https://github.com/CommandPost/FinalCutProFrameworks) - Unofficial framework documentation
- [reuelk/pipeline](https://github.com/reuelk/pipeline) - Swift framework for FCPXML
- GitHub Topics: [finalcutpro](https://github.com/topics/finalcutpro), [fcpxml](https://github.com/topics/fcpxml)

### Example Extensions
- **Frame.io**: Collaboration and review
- **Shutterstock**: Stock media integration
- **Simon Says**: Transcription and captioning
- **CatDV**: Asset management
- **Marker Data**: Open-source Swift/SwiftUI example

## FCPXML Technical Details

### Structure
FCPXML documents have two main sections:
```xml
<fcpxml version="1.11">
    <resources/>  <!-- Media assets, formats, etc. -->
    <project/>    <!-- Timeline and sequence data -->
</fcpxml>
```

### Time Representation
- All time values use rational numbers (fractions) for precision
- 64-bit numerator and 32-bit denominator
- Example: 29.97 fps = `1001/30000s` (NTSC frame rate)
- Based on Apple's Core Media framework (CMTime)

### Validation
Use macOS `xmllint` to validate FCPXML:
```bash
xmllint --dtdvalid "/path/to/FCPXMLv1_9.dtd" "/path/to/file.fcpxml"
```

### Swift Frameworks for FCPXML
- **DAWFileKit**: Comprehensive framework for reading and processing FCPXML
- **Pipeline Neo**: Extends Foundation's XML classes with FCPXML-specific utilities
- **Pipeline**: Original Swift framework for working with FCPXML files

## Development Workflow

### Getting Started
1. Open Xcode
2. Create new Target using "Final Cut Pro Workflow Extension" template
3. Develop using Swift and SwiftUI
4. Use FCPXML for data exchange with Final Cut Pro
5. Test integration via Extensions button in Final Cut Pro

### Xcode 16.0 / macOS Sequoia Fix
**Important:** Xcode 16.0 requires a space in the linker flags:
- **Old format:** `-e_ProExtensionMain`
- **New format:** `-e _ProExtensionMain`
- Update in **Other Linker Flags** build setting

### Best Practices
- Use current FCPXML version for maximum compatibility
- Select appropriate metadata views for exports
- Leverage incremental updates with compatible MAM applications
- Support both `.fcpxml` and `.fcpxmld` formats if using advanced features
- Use greyscale icons for extension UI (Apple recommendation)

### Drag-and-Drop Support
- Workflow extensions support drag-and-drop functionality
- Can drag items from extension window to Final Cut Pro events/timeline
- Can receive FCPXML data from Final Cut Pro via drag-in
- Can provide FCPXML data back to Final Cut Pro via drag-out

## Technical Limitations Encountered

### Apple Documentation Access
- Many Apple Developer documentation pages require JavaScript to load content
- Direct web scraping is limited for dynamic documentation
- Need to access rendered pages directly or use alternative research methods

## Proof of Concept Implementation

### Goal
Create a minimal workflow extension demonstrating drag-and-drop FCPXML exchange:
1. Receive FCPXML from Final Cut Pro (drag-in)
2. Store XML temporarily without processing
3. Allow dragging XML back to Final Cut Pro (drag-out)

### Implementation Details

**Project Structure:**
```
FCPWorkflowExtension/
├── FCPWorkflowExtension/          # Main app (container)
├── WorkflowExtension/             # Extension target
│   ├── ContentView.swift          # UI with drag-and-drop
│   └── FCPXMLHandler.swift        # XML validation/parsing
└── examples/
    └── example.fcpxml             # Sample for testing
```

**Key Components:**
- **ContentView**: SwiftUI view with drop zone and drag source
- **FCPXMLHandler**: Utilities for validation and basic parsing
- **UTType**: Uses `.xml` and `.fileURL` for drag-and-drop

**Drag-In Implementation:**
- Uses SwiftUI `.onDrop()` modifier
- Accepts `UTType.fileURL` and `UTType.xml`
- Loads XML content and displays in UI

**Drag-Out Implementation:**
- Uses SwiftUI `.onDrag()` modifier
- Provides XML via `NSItemProvider`
- Registers as `UTType.xml` for Final Cut Pro

### Testing Workflow
1. Export XML from Final Cut Pro (File > Export > XML)
2. Drag exported XML into extension drop zone
3. Extension displays XML content
4. Drag from extension back to Final Cut Pro event/timeline

## Session Progress Log

### Session 1 - 2025-12-29
**Focus:** Research and POC code development

**Completed:**
- [x] Research Workflow Extension framework and documentation
- [x] Study FCPXML format and structure
- [x] Identify Swift frameworks (DAWFileKit, Pipeline Neo)
- [x] Create complete POC code examples
- [x] Write comprehensive documentation
- [x] Create detailed setup and next steps guides

**Files Created:**
- `knowledge.md` - Technical documentation
- `Claude.md` - Project rules
- `README.md` - Project overview
- `SETUP.md` - Step-by-step Xcode guide
- `NEXT_STEPS.md` - Tomorrow's action plan
- `examples/ContentView.swift` - Main UI with drag-and-drop
- `examples/FCPXMLHandler.swift` - XML utilities
- `examples/example.fcpxml` - Sample FCPXML file

**Key Findings:**
- Xcode 16.0 requires space in linker flags: `-e _ProExtensionMain`
- Drag-and-drop uses `UTType.xml` and `UTType.fileURL`
- FCPXML uses rational numbers (fractions) for time values
- Workflow extensions appear in FCP's Extensions button (toolbar)

**Ready for Next Session:**
- All research complete
- Code examples ready to integrate
- Step-by-step guide prepared
- Example FCPXML file for testing

### Session 2 - 2025-12-30
**Focus:** Xcode project setup and working POC

**Completed:**
- [x] Set up actual Xcode project
- [x] Add Workflow Extension target
- [x] Discovered Xcode 16.2 SDK has updated linker flags (no fix needed)
- [x] Integrate example code into extension
- [x] Configure Hardened Runtime with Disable Library Validation
- [x] Build and run in Final Cut Pro
- [x] Test drag-in functionality (working)
- [x] Test drag-out functionality (working)
- [x] Verify round-trip XML exchange with modification
- [x] Committed and pushed to GitHub

**Key Discoveries:**

1. **Workflow Extensions SDK must be downloaded separately**
   - Not bundled with Xcode by default
   - Download from Apple Developer Downloads
   - Template appears under macOS tab after SDK installation

2. **Xcode 16.2 SDK has new linker flags**
   - Old: `-e_ProExtensionMain` (broken in Xcode 16.0)
   - New SDK uses: `-fapplication-extension -lProExtension`
   - No manual fix required with updated SDK

3. **Extension loading requires Hardened Runtime**
   - Add "Hardened Runtime" capability to extension target
   - Enable "Disable Library Validation" for development
   - Without this, extension shows "Loading..." indefinitely

4. **Drag-out requires temp file approach**
   - FCP doesn't accept raw XML data via NSItemProvider
   - Must write XML to temp file with `.fcpxml` extension
   - Use `NSItemProvider(contentsOf: tempFileURL)` for drag

5. **Template creates Swift files (not Objective-C)**
   - `WorkflowExtensionViewController.swift` hosts the view
   - Use `NSHostingView` to embed SwiftUI ContentView
   - Bridging header included for Swift/ObjC interop

**Files Created/Modified:**
- `FCPWorkflowExtension/` - Complete Xcode project
- `WorkflowExtension/ContentView.swift` - SwiftUI UI with drag-drop
- `WorkflowExtension/FCPXMLHandler.swift` - XML utilities
- `WorkflowExtension/WorkflowExtensionViewController.swift` - Hosts SwiftUI
- `XCODE_WALKTHROUGH.md` - Beginner-friendly setup guide
- `examples/Untitled Project.fcpxmld/` - Sample FCPXML bundle

**Working Features:**
- Drag FCPXML files into extension from Finder
- Display XML content in scrollable view
- Modify XML (append timestamp to project name)
- Drag modified XML back to FCP Events
- Round-trip proves data exchange works

**Architecture:**
```
FCPWorkflowExtension.app
├── Main App (container, minimal)
└── PlugIns/
    └── WorkflowExtension.appex
        ├── WorkflowExtensionViewController (NSViewController)
        │   └── NSHostingView
        │       └── ContentView (SwiftUI)
        └── FCPXMLHandler (utilities)
```

## Future Enhancements
- [ ] Parse and display project metadata (clips, duration, etc.)
- [ ] Add more sophisticated XML transformations
- [ ] Implement proper error handling and user feedback
- [ ] Support both `.fcpxml` and `.fcpxmld` bundle formats
- [ ] Add preferences/settings persistence
- [ ] Create custom app icon
- [ ] Prepare for distribution (signing, notarization)

## Technical Notes

### Drag-and-Drop Implementation
```swift
// Drag IN - accept files
.onDrop(of: [.fileURL, .xml], isTargeted: $isDragOver) { providers in
    // Load from NSItemProvider
}

// Drag OUT - provide temp file
.onDrag {
    let tempFile = FileManager.default.temporaryDirectory
        .appendingPathComponent("export.fcpxml")
    try xml.write(to: tempFile, atomically: true, encoding: .utf8)
    return NSItemProvider(contentsOf: tempFile) ?? NSItemProvider()
}
```

### XML Modification Pattern
```swift
// Regex to modify project name
let pattern = #"(<project\s[^>]*name=")([^"]+)(")"#
// Replace with: $1$2_TIMESTAMP$3
```

## Template Usage

This project serves as a template for creating new FCP Workflow Extensions.

### Creating New Projects

Use the included script to create new extension projects:

```bash
./create-extension.sh "Extension Name" /path/to/destination
```

**Example:**
```bash
./create-extension.sh "Marker Exporter" ~/dev/marker-exporter
```

**What the script does:**
- Copies the Xcode project structure
- Renames project, targets, and bundle identifiers
- Updates class names and file references
- Updates UI title in ContentView
- Copies CLAUDE.md for project continuity
- Creates fresh knowledge.md for new project

**After running:**
1. Open the new `.xcodeproj` in Xcode
2. Update Team signing in both targets
3. Add Hardened Runtime + Disable Library Validation
4. Build and run (⌘R)

### Files Copied to New Projects

| File | Purpose |
|------|---------|
| `CLAUDE.md` | Project rules for Claude Code |
| `knowledge.md` | Fresh template for documenting new project |
| `FCPWorkflowExtension/` | Complete Xcode project |

### Customization Points

When creating a new extension, typically modify:
1. `ContentView.swift` - UI and drag-drop behavior
2. `addTimestampToProjectName()` - XML transformation logic
3. App icons in Assets.xcassets
4. Info.plist display name

---
*Last updated: 2025-12-30*
