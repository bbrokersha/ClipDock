import XCTest
@testable import ClipDockCore
final class ActionLibraryTests: XCTestCase {
    func testShortcutLabelsUseArrowAndDigitNames() {
        XCTAssertEqual(HotKey(keyCode: 123, modifiers: 768, label: "bad glyph").displayLabel, "⇧⌘ ←")
        XCTAssertEqual(HotKey(keyCode: 19, modifiers: 768, label: "⇧⌘ @").displayLabel, "⇧⌘ 2")
    }

    func testDisplayLayoutAlternatesBetweenLeftAndBelow() {
        for origin in [CGPoint.zero, CGPoint(x: 1470, y: -124)] {
            let external = CGRect(origin: origin, size: CGSize(width: 1920, height: 1080))
            func layout(_ offset: CGPoint) -> DisplayLayout {
                DisplayLayout(builtIn: CGRect(x: origin.x + offset.x, y: origin.y + offset.y, width: 1470, height: 956), external: external)
            }
            let below = layout(CGPoint(x: 325, y: 1080))
            XCTAssertEqual(below.side, .below)
            XCTAssertEqual(below.nextSide, .left)
            XCTAssertEqual(below.offset, CGPoint(x: 325, y: 1080))
            XCTAssertEqual(below.defaultOffset(for: .left), CGPoint(x: -1470, y: 124))
            let left = layout(below.defaultOffset(for: .left))
            XCTAssertEqual(left.side, .left)
            XCTAssertEqual(left.nextSide, .below)
            XCTAssertEqual(layout(left.defaultOffset(for: .below)).side, .below)
            let right = layout(CGPoint(x: 1920, y: 0))
            XCTAssertNil(right.side)
            XCTAssertEqual(right.nextSide, .below)
        }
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
