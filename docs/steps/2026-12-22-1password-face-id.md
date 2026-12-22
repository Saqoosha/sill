**1Password Face ID: Face ID presses Authorize (2026-12-22, branch `1password-face-id` from `sill-0.6.2`).** After a 1Password notification is opened, Sill 1P asks Face ID as soon as the prompt shows, and the Mac presses Authorize. No password is stored or sent.

- The window list names the streamed prompt (`approvalPrompt`), and the device answers with kind 240 (`approvePrompt`). Both are this fork's own; 240 stays clear of upstream's numbers.
- Face ID asks by itself once per notification, for the Mac it named, within 60 s, and after the prompt's own picture was on screen for 0.7 s (`ApprovalIntent`). It passes at a glance, so a prompt nobody opened a notification for still needs a tap.
- Any app can open the notification's link, so each notification has a one-time number (`ApprovalPass`). Sill sets it as the Darwin notification's state, `1p-approval-page.sh` adds it to the link as `pass`, and the Mac presses nothing without it. A link without it only connects.
- Biometrics only, no passcode. A failure or a cancel presses nothing, and the prompt can still be tapped.
- The Mac presses through Accessibility, only when that prompt still streams to that device, the Mac is unlocked, and the prompt has exactly one enabled button titled "Authorize" and no text field. A prompt that asks for the password is left to the person.
- A locked 1Password on Mac Studio takes an Apple Watch or the password after Authorize (`current_policy: WatchOnly` in its log), so away from the Mac Face ID alone does not unlock it.
- Untested: the press on a real prompt.
