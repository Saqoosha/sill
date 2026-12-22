import Foundation

/// Device → host (kind 240, this fork's own): the person passed Face ID for the 1Password prompt they
/// were shown, so the host presses its Authorize button. Sent only for the prompt the host's window
/// list named (`WindowList.approvalPrompt`), which no upstream host sends.
public struct ApprovePrompt: Codable, Equatable, Sendable {
    public var window: UInt32
    public init(window: UInt32) { self.window = window }
}

/// When Face ID may ask by itself: once per notification the person opened, for the Mac it named.
/// Face ID passes at a glance, so a prompt nobody came for must never start it.
public struct ApprovalIntent: Equatable, Sendable {
    /// 1Password closes a prompt after 60 s.
    public static let validFor = 60.0
    /// The prompt is on screen this long first, so the person sees what they approve.
    public static let settle = 0.7

    private var mac: String?
    private var openedAt = 0.0
    private var prompt: UInt32?
    private var shownAt = 0.0

    public init() {}

    public var isWaiting: Bool { mac != nil }

    public mutating func opened(mac: String, now: Double) {
        self.mac = mac
        openedAt = now
        prompt = nil
    }

    /// The prompt to ask Face ID for now, if any; asking uses the notification up. `prompt` is the one
    /// whose picture is on screen, nil while there is none; `front` whether Sill can show Face ID.
    public mutating func ask(mac current: String?, prompt shown: UInt32?, front: Bool, now: Double) -> UInt32? {
        guard let mac else { return nil }
        guard now >= openedAt, now - openedAt < Self.validFor else { self = ApprovalIntent(); return nil }
        guard mac == current, let shown, front else { prompt = nil; return nil }
        if prompt != shown { prompt = shown; shownAt = now }
        guard now - shownAt >= Self.settle else { return nil }
        self = ApprovalIntent()
        return shown
    }
}
