import CoreGraphics
import Foundation

public struct DisplayLayout: Equatable, Sendable {
    public enum Side: String, Sendable { case left, below }
    public var builtIn: CGRect
    public var external: CGRect
    public init(builtIn: CGRect, external: CGRect) { self.builtIn = builtIn; self.external = external }

    public var offset: CGPoint { CGPoint(x: builtIn.minX - external.minX, y: builtIn.minY - external.minY) }
    public var side: Side? {
        if builtIn.minY >= external.maxY { return .below }
        if builtIn.maxX <= external.minX { return .left }
        return nil
    }
    public var nextSide: Side { side == .below ? .left : .below }
    public func defaultOffset(for side: Side) -> CGPoint {
        switch side {
        case .left: return CGPoint(x: -builtIn.width, y: external.height - builtIn.height)
        case .below: return CGPoint(x: ((external.width - builtIn.width) / 2).rounded(), y: external.height)
        }
    }
    public func storageKey(for side: Side) -> String {
        "displayOffset.\(side.rawValue).\(Int(builtIn.width))x\(Int(builtIn.height)).\(Int(external.width))x\(Int(external.height))"
    }
}
