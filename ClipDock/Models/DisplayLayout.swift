import CoreGraphics
import Foundation

public struct DisplayLayout: Equatable, Sendable {
    public enum Side: String, Codable, CaseIterable, Sendable {
        case left, right, above, below
        public var label: String {
            switch self {
            case .left: return "Left of external display"
            case .right: return "Right of external display"
            case .above: return "Above external display"
            case .below: return "Below external display"
            }
        }
    }
    public var builtIn: CGRect
    public var external: CGRect
    public init(builtIn: CGRect, external: CGRect) { self.builtIn = builtIn; self.external = external }

    public var offset: CGPoint { CGPoint(x: builtIn.minX - external.minX, y: builtIn.minY - external.minY) }
    public var side: Side? {
        if builtIn.minY >= external.maxY { return .below }
        if builtIn.maxY <= external.minY { return .above }
        if builtIn.maxX <= external.minX { return .left }
        if builtIn.minX >= external.maxX { return .right }
        return nil
    }
    public func nextSide(first: Side, second: Side) -> Side { side == second ? first : second }
    public func defaultOffset(for side: Side) -> CGPoint {
        switch side {
        case .left: return CGPoint(x: -builtIn.width, y: external.height - builtIn.height)
        case .right: return CGPoint(x: external.width, y: external.height - builtIn.height)
        case .above: return CGPoint(x: ((external.width - builtIn.width) / 2).rounded(), y: -builtIn.height)
        case .below: return CGPoint(x: ((external.width - builtIn.width) / 2).rounded(), y: external.height)
        }
    }
    public func storageKey(for side: Side) -> String {
        "displayOffset.\(side.rawValue).\(Int(builtIn.width))x\(Int(builtIn.height)).\(Int(external.width))x\(Int(external.height))"
    }
}
