# Tippi

**Mark text · Hit ⌥⌘T · AI fixes it · Right where you are.**

A system-wide AI writing assistant for macOS that doesn't pull you out of whatever app you're in. Open-source, MIT, no telemetry.

![Tippi mascot](mascot.png)

---

## The 30-second pitch

You're writing in Mail. Slack. Notes. Safari. Anywhere. You select your text, press **⌥⌘T**, pick "Improve" — and the AI's rewrite appears right where your cursor was. No copy-paste, no switching to ChatGPT, no losing flow.

That's it. That's the product.

---

## Why Tippi

| Most AI assistants | Tippi |
|---|---|
| Open a new tab, paste your text, copy the answer back | Works in every app, right at your cursor |
| Locked to one provider | **8 providers** — pick what works for you |
| Cloud-only, your data leaves your Mac | **Three local engines** (MLX, Ollama, Apple Intelligence) — fully offline option |
| Subscription | **Free, open-source (MIT)**, bring your own key |
| Telemetry, analytics, "anonymized" data | **Zero telemetry**, no analytics, no crash reports |
| One utility per menu-bar icon | **One app instead of eight** — see below |

---

## One app instead of eight

Most Macs accumulate a row of small utilities that each do one thing. Tippi now
covers that whole row:

| What you want | Usually a separate app | In Tippi |
|---|---|---|
| Emoji without the system palette | Rocket | **⌥⌘E picker + `:name:` shortcodes** |
| Text shortcuts while typing | Espanso · TextExpander | **Text Snippets** (imports Espanso files) |
| Search snippets from any app, rewritten if you like | TextExpander search · Raycast snippets | **Snippet Search** (⌥⌘B): by name, trigger or text; “more formal” / “more casual” shown before inserting |
| Silence the helpers for a while | quitting each helper app | **Pause** (⌃⌥⌘P or menu bar), timed or until you resume |
| Action bar at your text selection | PopClip | **Selection action bar** |
| On-device dictation | Superwhisper · Wispr Flow (cloud, subscription) | **Dictation mode** (Whisper / Parakeet) — on your Mac, no account, audio stays local; a second hot key lays out emails |
| Quick translation window | DeepL app | **Translate Quick Panel** (5 languages) |
| Quick notes synced across Macs | Apple Notes, a separate notes app | **Notes window** (⌥⌘N), iCloud-synced `.txt`, favorites |
| Voice note into one inbox | Apple Notes + system dictation | **Voice note** (⌃⌥⌘N): floating quick notes, dictation straight into “Inbox” |
| Insert the last dictation again | EnviousWispr | **Last dictation again** (⌃⌥⌘V): once more at the cursor; memory only, 30 minutes |
| Answer a message by voice | Blip · Wispr Flow (cloud) | **Reply by voice** (⌃⌥⌘A, Labs): local model drafts the reply, preview before insert |
| Pull text off the screen | TextSniper · CleanShot X | **Screen OCR** (⌥⌘2), local, freezes the screen — captures pop-ups too |
| AI rewriting, grammar, tone | Grammarly · the copy-paste round trip into a chat app | **26 prompts + your own**, 8 providers — in place, no app switch |
| Text case/formatting one-offs | TextSoap, a word-count widget | **Local Quick Actions** — instant, offline, no AI call |

Several of those are cheap or free — the saving isn't mainly money. It's eight
sets of Accessibility and Input Monitoring permissions to grant and re-grant
after every macOS update, eight background processes, eight update mechanisms,
and eight chances for a hotkey collision. Tippi is one process, one permission
set, one update path — and BYOK, so no vendor sits between you and your text
for anything that touches AI.

---

## What's in the box

- **Recording start in History (v2.58)** — when a dictation is missing its first word, History now shows why: how long it took until the first sound, how long the start was silent and which microphone recorded. No spoken text, and History stays off until you turn it on.
- **Whisper Large v3 Turbo (v2.57)** — an optional, more accurate local speech model next to Whisper Small (874 MB, slower). Parakeet stays the default and the fastest. With several models downloaded, you pick the one that runs.
- **Question marks in dictation (v2.56)** — when you speak freely your voice rarely rises at the end of a question. Tippi adds the “?” when a German sentence is clearly built as a question, and a colon after announcements or before a list. Punctuation only, never words. Every shortcut feature is now also in the menu, with the key you set.
- **Math in notes (v2.55)** — type a calculation in a note and end it with =, Tippi writes the result after it. German-style numbers and percent work, and a line like “Rent = 1.200” defines a name that later lines can use.
- **Stream Deck profiles from the settings (v2.54)** — Settings → General → Stream Deck → Install Profile hands the ready-made profile for the MK.2, Stream Deck + or Neo to Stream Deck; no digging in the plugin folder.
- **Prompts for everyday work (v2.53)** — Lead with the point, Follow up, Decline politely and Meeting notes; Improve now fixes spelling and grammar and leaves out typical AI tells, sentences that are already fine stay untouched.
- **Note folders shared with TippAI (v2.52)** — folders as collapsible groups in the notes sidebar; select several notes and drag them onto a folder, right-click acts on all selected notes. Same folders as in TippAI, in both directions; deleting a folder never deletes notes.
- **Snippet Search with ⌥⌘B (v2.50)** — a small window over any app with all your snippets, imported Espanso ones included. Type to search by name, trigger or text, Return inserts at the cursor. “More formal” (⌘1) and “more casual” (⌘2) rewrite a snippet with your AI first, and you see the result before it goes in.
- **Every dictation in History (v2.49)** — with History on, short dictations and ones where AI cleanup was off or failed are kept too, labelled with the reason. Shows what the speech recognition really heard. Encrypted, opt-in as before.
- **Sound after a dictation (v2.48)** — if you like, a short Tippi sound as soon as your dictation is in the text field. Off by default; no sound when the text only lands on the clipboard. Comes with the new app family icon.
- **Search in the Notes window (v2.47)** — finds every note that contains all the words you type, in any order; case and accents don't matter, matches in bold.
- **Stream Deck key “Last dictation” (v2.46)** — a key that writes your last dictation at the cursor once more, like ⌃⌥⌘V. The plugin sends only the command, never sees the text.
- **Last dictation again (v2.45)** — ⌃⌥⌘V writes your last dictation at the cursor once more, if it landed in the wrong place. Memory only, 30 minutes at most, never into a password field.
- **Desk gadget (v2.44)** — Tippi’s ESP32 desk gadget shows the dictation state on its face: listening, thinking, done. Only the signed state word goes into your home network, never text or audio. Off by default.
- **Stuck uploads show (v2.43)** — if a note has been on this Mac only for over a minute, the notes editor footer says “Not in iCloud” in orange, same rule as TippAI on iPhone.
- **Reply by voice (v2.42)** — ⌃⌥⌘A or “Hey Tippi …” (Labs): Tippi reads the message and drafts the reply with its local model only; preview before insert, pick area, Stream Deck key.
- **Stream Deck (v2.41)** — an own plugin for Elgato Stream Deck: dictation (start/stop or hold, with modes), prompts on the selection, translate, emoji, notes, quick note, screen text, password, last dictation again, pause, autocomplete, language. Dials on the Stream Deck + pick the dictation mode and browse prompts. Profiles for Stream Deck +, Neo and (since v2.52.1) the Stream Deck MK.2 with five topic pages. Off by default; only Tippi's own signed plugin started by Stream Deck is accepted.
- **One look (v2.40)** — popup, emoji, selection bar, toast and recording pill share one calm design. Keys unchanged.
- **Voice note (v2.39)** — ⌃⌥⌘N: quick notes float above everything and dictation starts; the text lands with a timestamp in the note “Inbox”. Transparency slider.
- **File tasks from Porter (v2.38)** — open tasks you attached to files in Porter, listed in the Notes window; a click opens the file in Porter. Read-only.
- **Calmer, livelier controls (v2.37)** — a soft hover shadow glides across the selection bar; quick notes tabs are a gliding pill.
- **Open quick notes from other apps (v2.36)** — `tippi://schnellnotiz` opens the quick notes panel, for example from a button in Porter. Nothing else, no parameters.
- **Remember dictation corrections (v2.35)** — confirm how Tippi should write a phrase it keeps mishearing, such as “Google Fonds” → “Google Fonts”. The optional rules stay on this Mac.
- **Quick notes in the menu bar (v2.34)** — mark up to three notes and the Tippi menu bar icon opens them as tabs, ready to type; right-click the icon for the usual menu. On macOS 27 permission hints use the list's new name, "Device Control and Data Access".
- **Paste that checks it arrived (v2.33)** — Apple Mail won't let Tippi replace text directly, so Tippi pastes there. It now waits for the text field before ⌘V and checks the text got in; if it didn't, the text stays on the clipboard and Tippi says so. Also new: the update window lists what's new, "Increase contrast" gets stronger colors, and icon buttons have VoiceOver names.
- **Dictation modes (v2.32)** — hold an extra key with the dictation key: ⇧ Improve, control Defuse, ⌘ Add emojis, the other ⌥ your own prompt. Local MLX dictation is prepared while you speak (cleanup 0.6 s instead of 3.1 s), dictation fits the text at the cursor, and Apple Intelligence joins as an on-device provider.
- **Sort notes (v2.31)** — sort the note list by modified, created or name, optionally reversed. macOS reset the creation date on every save, so Tippi now keeps it in a hidden file it shares with TippAI.
- **Dictation in the notch with Gnotchi (v2.30)** — with the free notch app [Gnotchi](https://github.com/miwixyz/Gnotchi) running, the notch shows recording, voice level and “transcribing”, and with live text the last two lines; Tippi hides its own pill. Text only travels over a local socket to the verified, Developer-ID-signed Gnotchi.
- **Pause Tippi, url-style slugs (v2.29)** — pause what Tippi does on its own (selection popup, autocomplete, snippets) from the menu bar for 15 minutes, an hour, until tomorrow morning or until you resume, or toggle with ⌃⌥⌘P; hotkeys keep working. New quick action a-b turns `Bob Trevino likes it` into `bob-trevino-likes-it`.
- **Capitalized + underscores, safer Refine (v2.28)** — new quick action A_B turns `all of this` into `All_Of_This`. Only the first letters change, so acronyms stay. Refine used to hand back your own one-word wish: with Gemma 4 E2B, “cooler” came back as “Cooler” in 3 of 3 runs. Now you get an error instead of that suggestion.
- **Autocomplete inside Tippi, with alternatives (v2.27)** — optional in-process engine (MLX Swift, Gemma 4 E4B): mid-word 13/20 instead of 9/20 in a head-to-head test, no server hang; ↓ shows three alternatives
- **Autocomplete finishes the word you started (v2.26)** — mid-word suggestions went from 0 to 20–22 correct out of 40 (measured, German text, Gemma 4 locally); a new suggestion follows 0.2 s after a mismatching letter
- **Screen OCR, faster and clearer (v2.25)** — the selection is ready in 0.3–0.5 s (measured, two monitors), the screen dims noticeably with an immediate crosshair and a hint, and the overlay follows the macOS screenshot tool: white frame, corner marks, dimensions in a glass capsule
- **Quiet when idle (v2.24)** — no lasting CPU load after dictating anymore; Claude Haiku 5.5 selectable; 7 providers after removing Kimi, Scaleway, Groq and Nebius
- **Lists in notes (v2.23)** — bulleted, checklist and numbered lists: buttons at the bottom, Return continues the list, a click on `[ ]` checks it off; the counter now also shows lines
- **26 curated built-in prompts** — Improve · Fix grammar · Shorten · Lengthen · Make formal · Make casual · Simplify · Humanize · Add emojis · Defuse · Lead with the point · Follow up · Decline politely · Summarize · TL;DR · Bullet points · Meeting notes · Action items · Email reply · Adapt for App · LinkedIn / Instagram / Facebook post · Translate (DE/EN/ES)
- **Type or speak a free-form instruction** — select text, then type ("reply to this email", "translate to Spanish") or speak it; Tippi applies it via AI directly
- **Live text while dictating (v2.22)** — the recording window shows your words as you speak, from the same on-device model that writes the final text; three text sizes, six positions for the indicator. Off by default, Parakeet only.
- **Dictation for emails (v2.21)** — a second dictation hotkey (⌃⌥⌘B) writes like an email: greeting on its own line, one sentence per line, the sign-off set apart. Your normal dictation stays plain for chats.
- **New look (v2.20)** — slate-blue accent and the typeface Plus Jakarta Sans. The selection bar and popups sit on tinted glass, so they no longer take on the colors of the app underneath, and highlighted buttons stay readable in dark mode.
- **Currency converter and password generator (v2.19)** — select an amount (23 €, 62,700 円, USD 1,100) and pick a favorite currency: Tippi shows the result and copies it (since v2.21; appending it to the text stays an option), rates by Exchange Rate API, your text stays on the Mac. Generate a 12-character password at the cursor; the clipboard copy stays on this Mac for 60 s. Plus highlight, bullet list, quotation marks and brackets in a two-row selection bar.
- **Permissions at a glance, snippets in the “:” list (v2.18)** — one settings page shows every macOS permission Tippi uses, whether it is granted and a button to grant it; your own snippets appear in the “:” suggestion list with a short preview (shell snippets stay out and only run on the full trigger).
- **Your prompts, your order, your keys (v2.17)** — edit any built-in prompt and reset it anytime, drag all prompts into the order you want (the number keys follow), edit imported snippets, and pick both autocomplete keys: one for the next word, one for the whole suggestion.
- **Return after dictation, per app (v2.16)** — pick the apps where a dictation goes out right away, like the Claude app. Terminals and code editors only get Return for text AI cleanup left unchanged, so a command there never comes from the AI.
- **Autocomplete while you type, Labs, off by default (v2.15)**: pause for a moment and your local model suggests the rest of the sentence in grey at the cursor (based only on the current line, never after a finished question), in Apple Mail, in Obsidian (since v2.18) and in any app with a regular text field. ⇥ takes it word by word, or just keep typing. Only the MLX server Tippi started itself ever sees what you type; password fields are never read, nothing is stored. A free, open-source take on what Cotypist sells as a subscription.
- **Pronunciation variants, light/dark switch, Notes from the Dock (v2.14)** — tell Tippi that a heard word means your spelling (`Tipi → Tippi`), pick light or dark for Tippi alone, and open Notes with one click on its pinned Dock icon.
- **Faster, cheaper OpenAI default (v2.13)** — GPT-6 Luna at half the price of its predecessor, with reasoning switched off so short rewrites return without a thinking pause.
- **Text from a screen selection (v2.12)** — drag a rectangle over anything that cannot be copied (a screenshot, an image-only PDF, a video still) and the text lands in the clipboard. Recognition runs on the Mac, the captured image never touches disk, and there is no history. It ships off, because the Screen Recording permission is permanent once granted — and the result is deliberately kept off Handoff, since a selection may contain a password
- **Settings sync (v2.11)** — custom words and custom prompts follow you to your other Macs over iCloud, with nothing to configure. What stays put is as deliberate as what travels: API keys remain in the Keychain, shell-snippet approvals remain bound to the device that granted them, and hardware-bound choices like the local model stay local
- **Custom words (v2.10)**: a list of terms that must keep the spelling you give them: brands, product and proper names, jargon. Tippi enforces exactly that spelling wherever a term appears, and never inserts a term that was not spoken or bends other words to match. Models hear a name correctly but normalise its capitalisation to whatever looks like an ordinary word (iPhone becomes Iphone), and no model can guess a house spelling
- **Import Espanso snippets (v2.10)** — take them over into Tippi's own store instead of reading the file in place, so they survive path changes. Snippets without shell commands are active immediately; one with a shell command asks once, per snippet, showing the exact command — and that approval is cryptographically bound to that command and re-checked before every expansion, so an edited command asks again
- **Local models, measured (v2.10)** — the local MLX models offered in Settings were measured against real German dictations using Tippi's own cleanup prompt, and the list shows the result and the real download size instead of adjectives
- **Text Snippets (v2.0)**: type a trigger anywhere and it expands instantly, no hotkey; import existing Espanso match files (since v2.10), or create simple ones in Settings. Dynamic date/weekday values via a picker, no shell syntax. Espanso's `$|$` cursor marker is honoured: it is stripped on insertion and the caret lands exactly there
- **Auto-popup on text selection (v2.0)** — PopClip-style quick-actions bar that appears next to any selection, position configurable, off by default
- **Hot keys you can verify (v2.9)** — every hot key (main trigger, Translate, Emoji, Notes) shows whether it is actually registered, and says why if it is not — including when another app already owns the combination. Reset to default and "Test trigger" sit next to each one, so a hot key can be checked without a keyboard at all. Changing a combination now takes effect immediately instead of on the next launch, and granting a missing permission is a single button away rather than a sentence pointing at System Settings
- **Emoji picker + shortcodes (v2.1)**: ⌥⌘E opens a Spotlight-style picker (type to filter, arrows to move, Return inserts at your cursor, recents first), or type `:rakete:` and get 🚀 instantly without any hotkey. German *and* English names (`:rakete:` works as well as `:rocket:`, `:daumen:` gives 👍) from pinned Unicode data, plus 135 curated everyday shortcuts. From `:e` onwards a live suggestion list appears next to the cursor: Space takes the top match, a click takes any. Classic text emoticons (`:-)`, `<3`, `XD`) convert too, on a separate toggle. Unknown names are never guessed at
- **Translate Quick Panel** — press ⌥⌘L anywhere: pre-fills with your current selection if there is one, otherwise type/paste/speak. Source/target language pickers (DE/EN/ES/FR/JA) with a swap button, natural voice read-aloud, and **Replace (⌘⏎)** to write the translation back over your selection. Voice input runs on-device; speech output is offline
- **Streaming preview & iterative refine** — the result streams in token by token, then refine it in place ("shorter", "more formal") before replacing
- **Custom prompts** with `{clipboard}`, `{app_name}`, `{language}`, `{selected_text}` variables that adapt to context at trigger time
- **Notes window (v2.3)** — **favorite notes (v2.8)** via a star on the row or its context menu, sorted into their own section. ⌥⌘N opens a resizable window: note list on the left, editor on the right, a solid window body with a translucent sidebar (v2.9). **Pin it (v2.4)** to float above every other app across switches/Spaces/full-screen. **Appears in ⌘Tab while open (v2.6)** — temporary Dock icon, since Tippi is normally menu-bar-only and invisible to the switcher. **AI titles (v2.5)**: a sparkles button inserts a short AI-generated title above your text, never replacing anything — file names in Finder now show that title too (v2.6). **Choosable font + size (v2.6)**, persisted across sessions, via the standard Font Panel. **Export as `.txt` (v2.7)** via a toolbar button. **Hide the note list (v2.21)** with the sidebar button or ⌃⌘S. Each note is its own plain `.txt` file, visible in Finder as **iCloud Drive → Tippi → Notes (v2.4.1)** — synced across your Macs via iCloud (local fallback when signed out). Pasting anything with formatting lands as clean text automatically, with a quiet toast confirming it (no longer sticks on screen, v2.7) — plus native spell check and a live word/character/line counter with comfortable padding (v2.7)
- **Liquid Glass where it belongs (v2.5, scoped in v2.9)**: the floating panels (cursor popup, selection bar, emoji picker, Translate panel, preview, toast, recording indicator) use Apple's Liquid Glass on macOS 26+ and render exactly as before below it. Window bodies deliberately do not: a fully translucent window blurs the wallpaper down to its average colour and reads as fog rather than glass. Settings, Notes and Welcome keep a solid body with a translucent sidebar, the same split Finder, Mail and Notes.app use
- **Dictation on a single key (v2.2)** — double-tap one modifier key to toggle recording, or hold it to record only while it is down; the classic key combination remains the default and is untouched by the update. The key is recorded by pressing it, not picked from a list of names. A running m:ss timer in the recording pill shows how long you have been speaking, and the indicator can sit at the bottom or the top of the screen. Whisper or Parakeet run fully on-device (no audio leaves your Mac); optionally mutes your Mac's system audio for the duration of the recording
- **7 AI providers** — OpenAI · Anthropic Claude · Google Gemini · Mistral · OpenRouter (300+ models, one key) · Ollama (local) · MLX (local, Apple-Silicon-native, ~1.5–2× faster than Ollama)
- **One-click MLX setup** from Settings — no Terminal needed
- **Auto-updates** via Sparkle 2
- **DE + EN UI**
- Native Swift / SwiftUI / AppKit, signed and notarized

---

## Privacy by design

- API keys live in the macOS Keychain only
- No request history by default; an optional encrypted local history (AES-GCM, key in the Keychain) stays off until you turn it on
- Voice transcription runs locally (whisper.cpp as a bundled binary, or Parakeet)
- MLX and Ollama backends run 100% on your Mac — no cloud round-trip
- App container excluded from Spotlight indexing
- Audit the source: every line is on GitHub

---

## Try it in 60 seconds

1. Download the latest DMG from [GitHub Releases](https://github.com/miwixyz/Tippi/releases)
2. Drag **Tippi.app** to `/Applications`
3. Launch — the setup wizard takes 30 seconds (grant Device Control and Data Access, called Accessibility before macOS 27; add one API key OR install MLX with one click). For dictation on a single key, macOS also asks for Input Monitoring
4. Select any text, press **⌥⌘T**

---

## Requirements

- macOS 15 Sequoia or later
- Apple Silicon (M1 / M2 / M3 / M4 / M5)
- At least one AI provider — bring your own key for cloud, or run fully locally with MLX / Ollama
- Device Control and Data Access permission (Accessibility before macOS 27); Microphone access for dictation; additionally Input Monitoring if you use the single-key dictation hot key — without it the key is ignored silently

---

**Open source · MIT · [github.com/miwixyz/Tippi](https://github.com/miwixyz/Tippi)**

Made by [Michael Wlr](https://github.com/miwixyz). No analytics. No upsell. Just a tool.
