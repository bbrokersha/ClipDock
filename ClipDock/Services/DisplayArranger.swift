import CoreGraphics
import Foundation
#if SWIFT_PACKAGE
import ClipDockCore
#endif

struct DisplayArranger {
    enum Failure: LocalizedError {
        case unsupportedDisplays, mirrored, rejected(CGError)
        var errorDescription: String? {
            switch self {
            case .unsupportedDisplays: return "Connect exactly one external display and keep the MacBook lid open."
            case .mirrored: return "Turn off display mirroring first."
            case .rejected(let error): return "macOS rejected the display arrangement (error \(error.rawValue))."
            }
        }
    }
    var defaults = UserDefaults.standard

    func toggle(first: DisplayLayout.Side, second: DisplayLayout.Side) throws -> DisplayLayout.Side {
        var ids = [CGDirectDisplayID](repeating: 0, count: 16)
        var count: UInt32 = 0
        let listed = CGGetActiveDisplayList(UInt32(ids.count), &ids, &count)
        guard listed == .success else { throw Failure.rejected(listed) }
        let displays = ids.prefix(Int(count))
        guard !displays.contains(where: { CGDisplayIsInMirrorSet($0) != 0 }) else { throw Failure.mirrored }
        let externals = displays.filter { CGDisplayIsBuiltin($0) == 0 }
        guard let builtIn = displays.first(where: { CGDisplayIsBuiltin($0) != 0 }), externals.count == 1, let external = externals.first else { throw Failure.unsupportedDisplays }

        let layout = DisplayLayout(builtIn: CGDisplayBounds(builtIn), external: CGDisplayBounds(external))
        let target = layout.nextSide(first: first, second: second)
        let offset = (defaults.array(forKey: layout.storageKey(for: target)) as? [Double]).flatMap { $0.count == 2 ? CGPoint(x: $0[0], y: $0[1]) : nil }
            ?? layout.defaultOffset(for: target)
        if CGDisplayIsMain(builtIn) != 0 { try move(external, to: CGPoint(x: -offset.x, y: -offset.y)) }
        else { try move(builtIn, to: CGPoint(x: layout.external.minX + offset.x, y: layout.external.minY + offset.y)) }
        if let side = layout.side { defaults.set([Double(layout.offset.x), Double(layout.offset.y)], forKey: layout.storageKey(for: side)) }
        return target
    }
    private func move(_ display: CGDirectDisplayID, to origin: CGPoint) throws {
        var config: CGDisplayConfigRef?
        let begun = CGBeginDisplayConfiguration(&config)
        guard begun == .success else { throw Failure.rejected(begun) }
        let configured = CGConfigureDisplayOrigin(config, display, Int32(origin.x), Int32(origin.y))
        guard configured == .success else { CGCancelDisplayConfiguration(config); throw Failure.rejected(configured) }
        let completed = CGCompleteDisplayConfiguration(config, .permanently)
        guard completed == .success else { throw Failure.rejected(completed) }
    }
}
