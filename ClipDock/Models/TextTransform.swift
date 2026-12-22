import Foundation

public enum TextTransform: String, CaseIterable, Sendable {
    case uppercase = "UPPERCASE", lowercase = "lowercase", singleLine = "Single Line"
    case cleanLink = "Link Without Tracking", formattedJSON = "Formatted JSON"

    public static func available(for type: ClipboardItemType) -> [TextTransform] {
        switch type {
        case .text: return [.uppercase, .lowercase, .singleLine]
        case .url: return [.cleanLink]
        case .json: return [.formattedJSON]
        case .file, .image, .color: return []
        }
    }
    public func apply(to text: String) -> String {
        switch self {
        case .uppercase: return text.localizedUppercase
        case .lowercase: return text.localizedLowercase
        case .singleLine:
            return text.split(whereSeparator: \.isNewline).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }.joined(separator: " ")
        case .cleanLink: return Self.removingTracking(from: text)
        case .formattedJSON: return Self.indentingJSON(text)
        }
    }

    private static let trackingNames: Set<String> = ["fbclid", "gclid", "dclid", "gbraid", "wbraid", "yclid", "ysclid", "msclkid", "twclid", "ttclid", "igsh", "igshid", "mc_cid", "mc_eid", "_openstat"]
    private static func removingTracking(from text: String) -> String {
        let value = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard var components = URLComponents(string: value), let items = components.percentEncodedQueryItems else { return value }
        let kept = items.filter { !$0.name.lowercased().hasPrefix("utm_") && !trackingNames.contains($0.name.lowercased()) }
        guard kept.count != items.count else { return value }
        components.percentEncodedQueryItems = kept.isEmpty ? nil : kept
        return components.string ?? value
    }

    private static func indentingJSON(_ text: String) -> String {
        var result = "", depth = 0, inString = false, escaped = false, justOpened = false
        func newline() -> String { "\n" + String(repeating: "  ", count: max(0, depth)) }
        for scalar in text.unicodeScalars {
            if inString {
                result.unicodeScalars.append(scalar)
                if escaped { escaped = false } else if scalar == "\\" { escaped = true } else if scalar == "\"" { inString = false }
                continue
            }
            if [" ", "\t", "\n", "\r"].contains(scalar) { continue }
            if scalar == "}" || scalar == "]" {
                depth -= 1
                if !justOpened { result += newline() }
                justOpened = false
                result.unicodeScalars.append(scalar)
                continue
            }
            if justOpened { result += newline(); justOpened = false }
            result.unicodeScalars.append(scalar)
            switch scalar {
            case "\"": inString = true
            case "{", "[": depth += 1; justOpened = true
            case ",": result += newline()
            case ":": result += " "
            default: break
            }
        }
        return result
    }
}
