import Foundation

public enum ClipboardFilter: String, CaseIterable, Sendable {
    case all = "All", text = "Text", links = "Links", images = "Images", files = "Files"
    public func includes(_ type: ClipboardItemType) -> Bool {
        switch self {
        case .all: return true
        case .text: return [.text, .json, .color].contains(type)
        case .links: return type == .url
        case .images: return type == .image
        case .files: return type == .file
        }
    }
}
