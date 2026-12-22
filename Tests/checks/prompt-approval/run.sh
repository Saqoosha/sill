#!/bin/bash
# ApprovalIntent (Sources/StreamProtocol/PromptApproval.swift): when Face ID may ask by itself.
#   Tests/checks/prompt-approval/run.sh             compile and run
#   Tests/checks/prompt-approval/run.sh --mutants   one-line mutants; each must fail it
here="$(cd "$(dirname "$0")" && pwd)"
source "$here/../common.sh"
if [ "${1:-}" = "--mutants" ]; then run_mutants python3 "$here/mutants.py"; exit; fi
swiftc -O Sources/StreamProtocol/PromptApproval.swift Sources/StreamProtocol/StreamMessage.swift "$here/main.swift" -o "$out/check"
"$out/check"
