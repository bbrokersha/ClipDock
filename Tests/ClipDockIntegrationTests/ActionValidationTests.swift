import AppKit
import XCTest
import ClipDockCore
@testable import ClipDock
final class ActionValidationTests: XCTestCase {
    @MainActor func testKeepAwakeActionTogglesWithoutBlockingOtherActions() {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let controller = ActionController(directory: directory)
        var action = UserAction(); action.kind = .awake
        controller.run(action)
        XCTAssertTrue(controller.keepingAwake)
        XCTAssertNil(controller.running)
        XCTAssertTrue(controller.enabled.isEmpty)
        controller.run(action)
        XCTAssertFalse(controller.keepingAwake)
    }
    func testImageTextIsRecognizedInEnglishAndRussian() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".png")
        defer { try? FileManager.default.removeItem(at: url) }
        for text in ["Invoice number 4821", "Счёт на оплату 4821"] {
            let image = NSImage(size: NSSize(width: 900, height: 160), flipped: false) { rect in
                NSColor.white.setFill(); rect.fill()
                (text as NSString).draw(at: NSPoint(x: 40, y: 50), withAttributes: [.font: NSFont.systemFont(ofSize: 56), .foregroundColor: NSColor.black])
                return true
            }
            let bitmap = try XCTUnwrap(image.tiffRepresentation.flatMap(NSBitmapImageRep.init(data:)))
            try XCTUnwrap(bitmap.representation(using: .png, properties: [:])).write(to: url)
            XCTAssertEqual(try TextRecognizer.text(inImageAt: url), text)
        }
        try Data("not an image".utf8).write(to: url)
        XCTAssertThrowsError(try TextRecognizer.text(inImageAt: url))
    }
    func testApprovedScriptBytesExecuteWithExitStatus() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let url = root.appendingPathComponent("trusted script.sh")
        let task = ActionController.makeScriptProcess(source: "printf done > result.txt; exit 7", url: url)
        try task.run(); task.waitUntilExit()
        XCTAssertEqual(task.terminationStatus, 7)
        XCTAssertEqual(try String(contentsOf: root.appendingPathComponent("result.txt")), "done")
    }
    func testScriptValidationDoesNotExecuteAndHandlesSpaces() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let file = root.appendingPathComponent("test script.command")
        let source = "#!/bin/bash\nprintf 'test'\n"
        try source.write(to: file, atomically: true, encoding: .utf8)
        XCTAssertEqual(try ActionController.readScript(file), source)
        XCTAssertThrowsError(try ActionController.readScript(root))
        try String(repeating: "a", count: 131073).write(to: file, atomically: true, encoding: .utf8)
        XCTAssertThrowsError(try ActionController.readScript(file))
        try "bad\0script".write(to: file, atomically: true, encoding: .utf8)
        XCTAssertThrowsError(try ActionController.readScript(file))
    }
}
