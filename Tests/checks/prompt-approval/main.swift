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

func shows(_ w: Double, _ h: Double) -> Bool { ApprovalIntent.pictureShows(prompt: (400, 325), picture: (w, h)) }
check(shows(400, 326) && shows(800, 650) && shows(1200, 975), "the prompt's own picture at 1x, 2x and 3x")
check(!shows(3840, 2160) && !shows(1512, 982), "the Desktop still on screen is not the prompt")
check(!shows(0, 0), "nor is no picture")
check(!shows(4000, 3250), "nor a large picture of the same shape")
check(!shows(400, 800) && !shows(800, 325), "nor another shape")
check(!shows(200, 162), "nor one smaller than the prompt")
check(ApprovalIntent.pictureShows(prompt: (400, 381), picture: (400, 326)), "a prompt that grew is still the prompt")
check(!ApprovalIntent.pictureShows(prompt: (0, 0), picture: (400, 326)), "a prompt without a size is never shown")

print("prompt-approval: \(cases) checks, \(failures) failed")
if failures > 0 { exit(1) }
