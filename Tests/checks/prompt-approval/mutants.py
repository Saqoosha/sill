"""Mutants of ApprovalIntent (PromptApproval.swift): each must make main.swift fail."""
import os, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__))
SP = os.path.join(HERE, "..", "..", "..", "Sources", "StreamProtocol")
F = os.path.join(SP, "PromptApproval.swift")
MUTANTS = [
    ("asks without settling", "guard now - shownAt >= Self.settle else { return nil }", ""),
    ("asks again and again", "        self = ApprovalIntent()\n        return shown", "        return shown"),
    ("any Mac", "guard mac == current, let shown", "guard let shown"),
    ("not in front", "let shown, front else", "let shown else"),
    ("a new prompt keeps the old wait", "if prompt != shown { prompt = shown; shownAt = now }", "if prompt == nil { shownAt = now }; prompt = shown"),
    ("never expires", "now - openedAt < Self.validFor", "true"),
    ("no number sent", "        guard let prompt else { return d }", "        guard let prompt, false else { return d }"),
    ("a tail of any length", "tail.count == promptMark.count + 4, ", "tail.count >= 4, "),
    ("any mark", ", tail.starts(with: promptMark) else", " else"),
    ("sets' own end read as the number", "d.dropFirst(sets.encoded().count)", "d.suffix(6)"),
    ("a gap keeps the wait", "else { prompt = nil; return nil }", "else { return nil }"),
]
caught = 0
for name, old, new in MUTANTS:
    src = open(F).read()
    if src.count(old) != 1:
        print(f"{name}: NOT APPLIED (pattern found {src.count(old)} times)"); continue
    with tempfile.TemporaryDirectory() as t:
        m = os.path.join(t, "PromptApproval.swift"); open(m, "w").write(src.replace(old, new, 1))
        exe = os.path.join(t, "c")
        c = subprocess.run(["swiftc", "-O", m, os.path.join(SP, "StreamMessage.swift"), os.path.join(HERE, "main.swift"), "-o", exe], capture_output=True, text=True)
        if c.returncode != 0:
            print(f"{name}: did not compile"); continue
        r = subprocess.run([exe], capture_output=True, text=True, timeout=60)
        if r.returncode != 0: caught += 1; print(f"{name}: caught")
        else: print(f"{name}: NOT CAUGHT")
print(f"mutants caught: {caught} of {len(MUTANTS)}")
sys.exit(0 if caught == len(MUTANTS) else 1)
