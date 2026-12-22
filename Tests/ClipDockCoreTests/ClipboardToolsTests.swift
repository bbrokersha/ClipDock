import XCTest
@testable import ClipDockCore

final class ClipboardToolsTests: XCTestCase {
    func testEveryTypeAppearsInAllAndExactlyOneOtherFilter() {
        for type in ClipboardItemType.allCases {
            XCTAssertTrue(ClipboardFilter.all.includes(type))
            XCTAssertEqual(ClipboardFilter.allCases.filter { $0 != .all && $0.includes(type) }.count, 1, type.rawValue)
        }
    }
    func testTextTransforms() {
        XCTAssertEqual(TextTransform.uppercase.apply(to: "Привет, world"), "ПРИВЕТ, WORLD")
        XCTAssertEqual(TextTransform.lowercase.apply(to: "Привет, World"), "привет, world")
        XCTAssertEqual(TextTransform.singleLine.apply(to: "  one\n\n two \r\nthree"), "one two three")
    }
    func testCleanLinkRemovesOnlyTracking() {
        let clean = TextTransform.cleanLink
        XCTAssertEqual(clean.apply(to: "https://example.com/a?utm_source=x&id=5&FBCLID=y#part"), "https://example.com/a?id=5#part")
        XCTAssertEqual(clean.apply(to: "https://example.com/?utm_source=x&gclid=1"), "https://example.com/")
        XCTAssertEqual(clean.apply(to: "https://example.com/?q=a%2Bb%26c&utm_medium=z"), "https://example.com/?q=a%2Bb%26c")
        XCTAssertEqual(clean.apply(to: "https://example.com/?q=a+b"), "https://example.com/?q=a+b")
    }
    func testFormattedJSONKeepsOrderNumbersAndStrings() throws {
        let source = "{\"z\":1.10,\"a\":[12345678901234567890,true],\"s\":\"x, {y}: \\\"q\\\" \\\\\",\"e\":{ },\"l\":[]}"
        let expected = """
        {
          "z": 1.10,
          "a": [
            12345678901234567890,
            true
          ],
          "s": "x, {y}: \\"q\\" \\\\",
          "e": {},
          "l": []
        }
        """
        let formatted = TextTransform.formattedJSON.apply(to: source)
        XCTAssertEqual(formatted, expected)
        XCTAssertEqual(TextTransform.formattedJSON.apply(to: formatted), expected)
        XCTAssertNoThrow(try JSONSerialization.jsonObject(with: Data(formatted.utf8)))
    }
}
