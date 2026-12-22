import Foundation

/// Device → host (kind 240, this fork's own): the person passed Face ID for the 1Password prompt they
/// were shown, so the host presses its Authorize button. Sent only for the prompt the host's window
/// list named (`WindowList.approvalPrompt`), which no upstream host sends.
public struct ApprovePrompt: Codable, Equatable, Sendable {
    public var window: UInt32
    /// The notification's one-time number, from its link: another app that opens Sill has none.
    public var pass: String
    public init(window: UInt32, pass: String) { self.window = window; self.pass = pass }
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

extension ParameterSets {
    private static let promptMark = Data("1P".utf8)

    /// The parameter sets of the picture that shows `prompt`, its window number after them. Every reader
    /// ignores what follows the sets, so upstream's apps take them as before. The number travels with the
    /// picture itself: the window list can name the next prompt while the last one is still on screen.
    public func encoded(showing prompt: UInt32?) -> Data {
        var d = encoded()
        guard let prompt else { return d }
        d.append(Self.promptMark)
        withUnsafeBytes(of: prompt.bigEndian) { d.append(contentsOf: $0) }
        return d
    }

    /// The prompt these parameter sets' picture shows, nil for any other picture.
    public static func prompt(in d: Data) -> UInt32? {
        guard let sets = ParameterSets(encoded: d) else { return nil }
        let tail = d.dropFirst(sets.encoded().count)
        guard tail.count == promptMark.count + 4, tail.starts(with: promptMark) else { return nil }
        return tail.suffix(4).reduce(0) { $0 << 8 | UInt32($1) }
    }
}
