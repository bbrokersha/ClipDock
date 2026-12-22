import XCTest
@testable import ClipDockCore
final class ActionLibraryTests: XCTestCase {
    func testShortcutLabelsUseArrowAndDigitNames() {
        XCTAssertEqual(HotKey(keyCode: 123, modifiers: 768, label: "bad glyph").displayLabel, "⇧⌘ ←")
        XCTAssertEqual(HotKey(keyCode: 19, modifiers: 768, label: "⇧⌘ @").displayLabel, "⇧⌘ 2")
    }

    func testDisplayLayoutAlternatesBetweenAnyTwoSides() {
        for origin in [CGPoint.zero, CGPoint(x: 1470, y: -124)] {
            let external = CGRect(origin: origin, size: CGSize(width: 1920, height: 1080))
            func layout(_ offset: CGPoint) -> DisplayLayout {
                DisplayLayout(builtIn: CGRect(x: origin.x + offset.x, y: origin.y + offset.y, width: 1470, height: 956), external: external)
            }
            let start = layout(CGPoint(x: 325, y: 1080))
            XCTAssertEqual(start.offset, CGPoint(x: 325, y: 1080))
            for first in DisplayLayout.Side.allCases {
                XCTAssertEqual(layout(start.defaultOffset(for: first)).side, first)
                for second in DisplayLayout.Side.allCases where second != first {
                    for current in DisplayLayout.Side.allCases {
                        let next = layout(start.defaultOffset(for: current)).nextSide(first: first, second: second)
                        XCTAssertEqual(next, current == second ? first : second)
                    }
                }
            }
        }
    }
    func testDisplaySidesDefaultForOldFilesPersistAndNeverMatch() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let file = root.appendingPathComponent("actions.json")
        let old = "{\"version\":1,\"actions\":[{\"id\":\"\(UUID().uuidString)\",\"name\":\"Displays\",\"detail\":\"\",\"kind\":\"Move MacBook display (left / below)\",\"path\":\"\",\"offPath\":\"\"}]}"
        try Data(old.utf8).write(to: file)
        var library = try ActionLibrary.load(from: file)
        XCTAssertEqual(library.actions[0].kind, .displays)
        XCTAssertEqual(library.actions[0].firstSide, .left)
        XCTAssertEqual(library.actions[0].secondSide, .below)
        library.actions[0].firstSide = .below
        XCTAssertEqual(library.actions[0].secondSide, .left)
        library.actions[0].secondSide = .above
        library.actions[0].firstSide = .right
        try library.save(to: file)
        let saved = try ActionLibrary.load(from: file).actions[0]
        XCTAssertEqual(saved.firstSide, .right)
        XCTAssertEqual(saved.secondSide, .above)
    }
    func testBuiltInActionsNeedNoFile() {
        XCTAssertEqual(ActionKind.allCases.filter { !$0.needsFile }, [.displays, .awake])
    }

    func testActionsRoundTripAndEditDelete() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let file = root.appendingPathComponent("actions.json")
        var library = ActionLibrary()
        var action = UserAction(); action.name = "Game helper"; action.kind = .toggle
        action.path = "/tmp/on.sh"; action.offPath = "/tmp/off.command"; action.shortcut = HotKey()
        library.actions = [action]; library.gameShortcut = HotKey(keyCode: 5, modifiers: 256, label: "⌘G")
        try library.save(to: file)
        XCTAssertEqual(try ActionLibrary.load(from: file), library)
        library.actions[0].detail = "Edited"; try library.save(to: file)
        XCTAssertEqual(try ActionLibrary.load(from: file).actions[0].detail, "Edited")
        library.actions.removeAll(); try library.save(to: file)
        XCTAssertTrue(try ActionLibrary.load(from: file).actions.isEmpty)
    }
    func testCorruptOrFutureLibraryIsNotOverwritten() throws {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: file) }
        for content in ["not json", "{\"version\":2,\"actions\":[]}"] {
            let data = Data(content.utf8); try data.write(to: file)
            XCTAssertThrowsError(try ActionLibrary.load(from: file))
            XCTAssertEqual(try Data(contentsOf: file), data)
        }
    }
    func testDuplicateIDsRejected() throws {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: file) }
        let action = UserAction(); var library = ActionLibrary(); library.actions = [action, action]
        try library.save(to: file)
        XCTAssertThrowsError(try ActionLibrary.load(from: file))
    }
}
