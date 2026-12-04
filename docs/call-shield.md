# Call Shield auto-cut - decision record (21.1)

_2026-11-25. Status: built, waiting for the owner's read-through and the device matrix (21.14)._

## What the owner asked
Scam calls should be **ended automatically**, not only warned about.

## What Android allows (Android 10-15) - and what we promise
| Possible | How | Limits |
|---|---|---|
| End a normal phone call | `TelecomManager.endCall()` | Needs the runtime permission **ANSWER_PHONE_CALLS** (Android 9+). The user allows it on the Permissions page ("End scam calls automatically"). |
| Decline / hang up a WhatsApp, Telegram, Signal, Skype, IMO, Botim call (Meet / Zoom: unknown video only) | Press the **call notification's own** Decline / Hang up button (notification access, already used for 7.x) | Works only while that app shows a call notification with such a button. Button titles are matched in English + Hindi (decline, reject, hang up, end, अस्वीकार, काटें, कॉल समाप्त). If an app renames its buttons, the call is warned about instead of cut. |
| Know if the caller is a saved contact | Phone call: Contacts + Call log permission. Chat-app call: the notification title is a phone number (unsaved) or a name (saved). | Without Contacts + Call log, **no normal call is ever cut** (warning only) - FraudShield cannot tell family from strangers. |
| **Hear the call** | **Not possible.** Since Android 10 no app outside the system can record or listen to call audio. We do not use accessibility tricks or RECORD_AUDIO. | The app says so plainly ("FraudShield never listens to calls"). |

So Call Shield acts on what the phone **can see**: an OTP arriving, a screen-sharing app opening, an unknown video call, "police / CBI / digital arrest" words in a call notification - and the user's own tap.

## Rules (CallCutLogic.kt, JVM-tested)
| Event during a call from an **unsaved** number | Default | Switch |
|---|---|---|
| OTP SMS / notification arrives (the code is never read, stored or logged) | **End the call** | "OTP arrives during the call" |
| AnyDesk / TeamViewer / RustDesk / ... comes to the front | **End the call** | "Screen-sharing app opened during the call" |
| Banking / UPI app comes to the front | Warning only (the user may really need it) | - |
| Incoming **video** call on a chat app | **Decline** | "Decline unknown video calls" |
| Any incoming chat-app call | Nothing | "Decline ALL unknown internet calls" (OFF: delivery people, new contacts) |
| "digital arrest" / police + arrest-warrant words in the call notification | Decline / end | (with the master switch) |
| User taps **"Scam call? Tap here"** (ongoing notification during every call from an unsaved number) | End + block the number | - |

**A saved contact is never cut or declined** - at most a warning (a code or "police" words on a family call can still be a trick).
Outgoing calls are never cut. **Emergency and helpline numbers are never cut or blocked** (100, 101, 102, 108, 112, 1091,
1098, 1930, 181, 14567, 1800 - `CallCutLogic.PROTECTED`), and neither is a second call while one is already going on
(call waiting: the phone cannot tell which caller is which).

## After every cut (21.10)
1. Alert: "FraudShield ended a call from +9198•••••10 - why" (number masked, never stored).
2. STOP screen variant: OTP / remote app / digital arrest ("Police never arrest anyone on a video call"; call 1930).
3. Threat history: `SCAM_CALL_ENDED`, CRITICAL, detail = the reason name only.
4. Linked guardians (20.2) get their who/when-only push (any CRITICAL threat does this).

## Play policy notes (for the owner)
- ANSWER_PHONE_CALLS is a normal runtime permission (no declaration form), but the store listing must explain it.
- Notification access is already declared for 7.x; ending chat-app calls is part of the same anti-fraud use.
- Nothing here reads call audio, SMS bodies are not uploaded, and no number leaves the phone in clear text.

## Open
- Owner read-through of this page.
- Device matrix 21.14 (second phone needed for WhatsApp / Telegram calls).
