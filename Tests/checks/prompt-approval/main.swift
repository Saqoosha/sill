import Foundation

var cases = 0, failures = 0
func check(_ ok: Bool, _ what: String) {
    cases += 1
    if !ok { failures += 1; print("FAIL \(what)") }
}
func opened(_ mac: String = "A", at now: Double = 100) -> ApprovalIntent {
    var i = ApprovalIntent(); i.opened(mac: mac, now: now); return i
}

var i = ApprovalIntent()
check(!i.isWaiting && i.ask(mac: "A", prompt: 1, front: true, now: 0) == nil && i.ask(mac: "A", prompt: 1, front: true, now: 9) == nil,
      "a prompt nobody opened a notification for never asks")
i = opened()
check(i.isWaiting && i.ask(mac: "A", prompt: 1, front: true, now: 101) == nil, "not the moment the prompt shows")
check(i.ask(mac: "A", prompt: 1, front: true, now: 101.6) == nil, "nor before it settled")
check(i.ask(mac: "A", prompt: 1, front: true, now: 101.75) == 1, "asks once it was on screen for 0.7 s")
check(!i.isWaiting && i.ask(mac: "A", prompt: 2, front: true, now: 102) == nil && i.ask(mac: "A", prompt: 2, front: true, now: 110) == nil,
      "one notification asks once: the next prompt waits for a tap")
i = opened()
_ = i.ask(mac: "B", prompt: 1, front: true, now: 101)
check(i.ask(mac: "B", prompt: 1, front: true, now: 105) == nil, "another Mac's prompt never asks")
i = opened()
_ = i.ask(mac: nil, prompt: 1, front: true, now: 101)
check(i.ask(mac: nil, prompt: 1, front: true, now: 105) == nil, "nor one of a Mac without an ID")
i = opened()
_ = i.ask(mac: "A", prompt: 1, front: true, now: 101)
check(i.ask(mac: "A", prompt: 2, front: true, now: 102) == nil, "another prompt starts the wait again")
check(i.ask(mac: "A", prompt: 2, front: true, now: 102.8) == 2, "and is asked for by its own number")
i = opened()
_ = i.ask(mac: "A", prompt: 1, front: true, now: 101); _ = i.ask(mac: "A", prompt: 1, front: false, now: 101.5)
check(i.ask(mac: "A", prompt: 1, front: true, now: 102) == nil, "Sill out of front starts the wait again")
i = opened()
_ = i.ask(mac: "A", prompt: 1, front: true, now: 101); _ = i.ask(mac: "A", prompt: nil, front: true, now: 101.5)
check(i.ask(mac: "A", prompt: 1, front: true, now: 102) == nil, "so does the prompt leaving the screen")
i = opened()
_ = i.ask(mac: "A", prompt: 1, front: true, now: 158)
check(i.ask(mac: "A", prompt: 1, front: true, now: 159.9) == 1, "just inside 60 s")
i = opened()
_ = i.ask(mac: "A", prompt: 1, front: true, now: 158)
check(i.ask(mac: "A", prompt: 1, front: true, now: 160) == nil && !i.isWaiting, "a notification is used up after 60 s")
i = opened(); i.opened(mac: "B", now: 150)
_ = i.ask(mac: "B", prompt: 3, front: true, now: 170)
check(i.ask(mac: "B", prompt: 3, front: true, now: 171) == 3, "a later notification replaces the first")

check(StreamMessageKind(rawValue: 240) == .approvePrompt, "kind 240")
let sent = try! JSONEncoder().encode(ApprovePrompt(window: 7, pass: "9"))
check(Set((try! JSONSerialization.jsonObject(with: sent) as! [String: Any]).keys) == ["window", "pass"], "its payload")

let sets = ParameterSets(nalUnitHeaderLength: 4, sets: [Data([1, 2, 3]), Data(), Data("1P".utf8) + Data([0, 0, 0, 7])])
let marked = sets.encoded(showing: 0x0102_FF04)
check(ParameterSets.prompt(in: marked) == 0x0102_FF04, "a picture names the prompt it shows")
check(ParameterSets(encoded: marked)?.sets == sets.sets && ParameterSets(encoded: marked)?.nalUnitHeaderLength == 4,
      "and an upstream reader takes its parameter sets as before")
check(marked.starts(with: sets.encoded()) && marked.count == sets.encoded().count + 6, "the number comes after the sets")
check(sets.encoded(showing: nil) == sets.encoded(), "any other picture's sets are upstream's, byte for byte")
check(ParameterSets.prompt(in: sets.encoded()) == nil, "sets that end like a mark name no prompt")
check(ParameterSets.prompt(in: marked.dropLast()) == nil && ParameterSets.prompt(in: marked + Data([0])) == nil, "nor does a tail of another length")
check(ParameterSets.prompt(in: sets.encoded() + Data("2P".utf8) + Data([0, 0, 0, 7])) == nil, "nor one with another mark")
check(ParameterSets.prompt(in: Data()) == nil && ParameterSets.prompt(in: Data([4, 9])) == nil, "nor sets that do not decode")
check(ParameterSets.prompt(in: (Data([9]) + marked).dropFirst()) == 0x0102_FF04, "read from a slice too")

print("prompt-approval: \(cases) checks, \(failures) failed")
if failures > 0 { exit(1) }
