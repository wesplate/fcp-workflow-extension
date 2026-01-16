# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Final Cut Pro Workflow Extension proof of concept demonstrating drag-and-drop FCPXML exchange. This is a macOS app with an embedded workflow extension that integrates into Final Cut Pro's toolbar.

## Build & Run

This project requires manual Xcode setup (no `.xcodeproj` committed yet):

1. Create macOS App in Xcode (SwiftUI, Swift)
2. Add target: File > New > Target > "Final Cut Pro Workflow Extension"
3. **Critical Xcode 16.0 fix**: In extension target Build Settings, change "Other Linker Flags" from `-e_ProExtensionMain` to `-e _ProExtensionMain` (add space before underscore)
4. Copy code from `examples/` into the extension target
5. Build and run, then open Final Cut Pro and access via Extensions toolbar button

## Architecture

```
examples/
├── ContentView.swift    # SwiftUI view with drag-drop zones
├── FCPXMLHandler.swift  # XML validation, parsing, generation utilities
└── example.fcpxml       # Sample FCPXML for testing
```

**Key patterns:**
- Drag-in: `.onDrop()` accepting `UTType.fileURL` and `UTType.xml`
- Drag-out: `.onDrag()` providing `NSItemProvider` with `UTType.xml`
- XML parsing: Foundation's `XMLParser` with delegate pattern

## FCPXML Technical Notes

- Time values use rational numbers (e.g., `1001/30000s` for 29.97fps)
- Version 1.11 is current; use `.fcpxmld` bundles for object tracking features
- Validate with: `xmllint --dtdvalid "/path/to/FCPXMLv1_9.dtd" file.fcpxml`

## Documentation Rule

All research findings and learnings must be documented in `knowledge.md`. Update incrementally as discoveries are made.
