<p align="center">
  <img src="docs/mascot.png" width="140" alt="Tippi mascot">
</p>

# Tippi

[![Latest Release](https://img.shields.io/github/v/release/miwixyz/Tippi)](https://github.com/miwixyz/Tippi/releases/latest)
[![macOS 15+](https://img.shields.io/badge/macOS-15%2B-brightgreen)](#requirements)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Buy me a coffee](https://img.shields.io/badge/Buy%20me%20a%20coffee-tippiapp-FFDD00?logo=buymeacoffee&logoColor=black)](https://buymeacoffee.com/tippiapp)

**🌐 Website:** [tippi.mwlr.dev](https://tippi.mwlr.dev/) (EN / DE) · **📄 One-pager:** [docs/ONE-PAGER.md](docs/ONE-PAGER.md)

**Tippi** is a system-wide AI writing assistant for macOS. Select text in any app, hit a hotkey, let AI transform it — improve writing, fix grammar, translate, shorten, lengthen, or run your own custom prompts. Results land back in your original app with one click. No text selected? Trigger the hotkey to record voice — Whisper transcribes locally, then optionally applies an AI prompt. It's grown into more than an AI tool since: on-device dictation, a translation panel, text snippets, an emoji picker, and iCloud-synced quick notes all live in the same menu-bar app.

> Mark text anywhere. Hit ⌥⌘T. Let AI do the rest.

![Tippi in action: the AI prompt popup, emoji shortcodes, currency converter, local dictation, translation and AI note titles](docs/demo.gif)

[Watch the demo in full quality on tippi.mwlr.dev](https://tippi.mwlr.dev/#demo)

---

## One app instead of eight

Tippi started as an AI writing assistant. Since v2.1 it also covers the small
utilities most people bolt onto macOS one by one — each with its own menu bar
icon, its own Accessibility and Input Monitoring grants, its own update
mechanism, and its own hotkeys to keep out of each other's way.

| What you want | The usual separate app | In Tippi |
|---|---|---|
| Pick an emoji without the system palette | Rocket | **⌥⌘E picker + `:name:` shortcodes** (v2.1) |
| Text shortcuts that expand while typing | Espanso, TextExpander | **Text Snippets**, imports existing Espanso files (v2.0, import since v2.10) |
| Search your snippets from any app, optionally rewritten more formally or casually first | TextExpander search, Raycast snippets | **Snippet Search** (⌥⌘B) |
| Action bar next to any text selection | PopClip | **Selection action bar**, position configurable (v2.0) |
| Dictation that runs on-device | Superwhisper · Wispr Flow (cloud, subscription) | **Dictation mode**, Whisper/Parakeet **on your Mac** — no account, no subscription, audio never leaves the machine (v1.7); a second hot key lays out emails (v2.21) |
| Quick translation window | DeepL app | **Translate Quick Panel**, 5 languages (v1.15) |
| Quick notes synced across Macs | Apple Notes, a separate notes app | **Notes window** (⌥⌘N), plain `.txt` files synced via iCloud, favorites, choosable font (v2.3–v2.7) |
| Voice note into one inbox | Apple Notes + system dictation | **Voice note** (⌃⌥⌘N): quick notes float above everything, dictation starts at once, the text lands with a timestamp in the note “Inbox”; adjustable transparency |
| Insert the last dictation again | EnviousWispr (“Paste Last Dictation”) | **Last dictation again** (⌃⌥⌘V): writes it once more at the cursor when it landed in the wrong place; kept in memory only, 30 minutes at most, never into a password field |
| Answer a message by voice | Blip · Wispr Flow (cloud, subscription) | **Reply by voice** (⌃⌥⌘A or “Hey Tippi …”, Labs): say what you want to answer, Tippi reads the message and drafts the reply with a **local** model, shown in a preview before anything is inserted |
| Pull text off the screen (OCR) | TextSniper, CleanShot X | **Screen OCR** (⌥⌘2) — local, via Apple Vision; freezes the screen, so pop-ups are captured too (v2.12) |
| AI rewriting, grammar, tone | Grammarly · the copy-paste round trip into a chat app | **26 built-in prompts + your own**, 8 providers — in place, no app switch, your own keys |
| Silence the helpers for a while (no popup, no autocomplete, no snippets) | quitting each helper app, or toggling settings one by one | **Pause** (⌃⌥⌘P or menu bar), timed or until you resume — hotkeys keep working (v2.29) |
| Text case/formatting one-offs (bold, UPPERCASE, join lines, word count) | TextSoap, a word-count widget | **Local Quick Actions** — instant, no AI call, works offline (v2.0) |

The point isn't only cost — Rocket and Espanso are free or cheap. It's that
eight background apps mean eight sets of permissions to grant and re-grant
after every macOS update, eight things to keep current, and eight places a
hotkey can collide. Tippi is one process, one permission set, one update
path, and — because it's BYOK and open source — no vendor between you and
your text for anything that touches AI.

---

## Features

- **Question marks and colons in dictation (v2.56)** — when you speak freely your voice rarely rises at the end of a question, so recognition writes a period. Tippi adds “?” when a German sentence is clearly built as a question (“Kannst du mir die Liste schicken”) and “:” after announcements like “Zur Erinnerung” or before a list. Punctuation only, never words; runs before AI cleanup, switch in Settings → Dictation (on by default).
- **Every shortcut in the menu (v2.56)** — the menu bar menu now lists every feature that has a shortcut (dictation, insert last dictation, mail dictation, reply by voice, voice note, emoji picker, screen text), each with the key you set.
- **Math in notes (v2.55)** — type a calculation and end it with `=`, Tippi writes the result after it (`12 * 4 =` → `12 * 4 = 48`). Lines like `Rent = 1.200` define names that later lines of the same note can use. Everything stays plain text.
- **Note folders, shared with TippAI (v2.52)** — folders sit in the note list as collapsible groups with a note count, followed by “No Folder”. Select several notes with command- or shift-click and drag them onto a folder; right-click acts on all selected notes (move, favorite, delete). “New Folder” is at the bottom of the sidebar, right-click a folder for “New Note in …” and “Delete Folder …”. A new note goes into the folder of the selected note. Tippi uses the same folder file as TippAI (`.tippai-folders.json` in the shared iCloud folder), so folders and filing show up in both apps. Folders from TippAI appear when you open the notes window or bring Tippi to the front. Deleting a folder never deletes notes.
- **New look and a sound after dictation (v2.48)** — Tippi gets the app family's new app icon and menu bar symbol. Optional: a short Tippi sound (two marimba notes) once a dictation is in the text field — Settings → Dictation → “Sound after inserting”, off by default. No sound when the text only lands on the clipboard; with “Mute system audio while recording” on, audio is back on before the sound plays.
- **Search in the Notes window (v2.47)** — the field at the top of the note list finds every note that contains all the words you type, in any order; case and accents don't matter (“cafe” finds “Café”). Matches are bold, and the matching passage shows under the title.
- **Reply by voice (v2.42, Labs, off by default)** — press ⌃⌥⌘A, or start a normal dictation with “Hey Tippi” (prefix and spellings configurable), and say what you want to answer: “say yes, I’ll come on Thursday”. Tippi reads the selection, otherwise the text of the front window via Accessibility (at most the last 3,000 characters), and writes a reply with **Tippi’s own local MLX model only** — never a cloud provider, never Apple Intelligence (it followed instructions hidden in a test message). The reply is in the message’s language and mirrors its formality; for emails Tippi adds the sign-off with your name itself. Nothing is inserted until you click Insert in the preview (language switch DE/ES/EN, context used is shown). Nothing is stored or logged. Never in terminals, code editors or password managers. If the context is wrong, **Pick area** in the preview lets you drag a frame around the message (screen text recognition). Also available as a Stream Deck dictation key (kind “Reply by voice”); with live text the recording pill shows the reply arrow as soon as “Hey Tippi” is heard. Tried in Apple Mail, Gmail in Helium and WhatsApp. Design: `docs/SECURE-DESIGN-antwort.md`.
- **One look (v2.40)** — the popup, emoji suggestions and picker, selection bar, toast, recording indicator and translate window share one design: solid cards, glass only for the small pill and bar, Plus Jakarta Sans, the chosen row tinted in the accent colour. Keys and behaviour are unchanged.
- **Voice note (v2.39)** — ⌃⌥⌘N shows your quick notes floating above everything, even over a full-screen video, and starts dictation at once; press again and the text lands with a timestamp at the bottom of the note “Inbox”. The quick-notes window has a transparency slider.
- **File tasks from Porter (v2.38)** — if you use Porter, the Notes window lists the open tasks you attached to files and folders there, newest first. A click opens the file in Porter (without Porter, in Finder). Tippi only reads Porter's list in iCloud Drive and never changes it.
- **Calmer, livelier controls (v2.37)** — in the selection bar a soft hover shadow glides from icon to icon and pressed icons spring back; the quick notes tabs are a pill that glides to the tab you pick.
- **Open quick notes from other apps (v2.36)** — `tippi://schnellnotiz` opens the quick notes panel under the menu bar icon, the same as a click on it; with no quick note marked, the Notes window opens. The URL does nothing else and accepts no parameters. Saved dictation corrections now only apply when Tippi can verify the write into the captured text field.
- **Remember dictation corrections (v2.35)** — if “Google Fonts” regularly comes out as “Google Fonds”, confirm that correction once in the Tippi menu. Tippi uses it in later regular dictations. The feature is off by default, and you can edit or delete each rule under Dictionary & Snippets → Custom words.
- **Quick notes in the menu bar (v2.34)** — mark up to three notes as quick notes (right-click in the note list) and a click on Tippi's menu bar icon opens them as tabs, ready to type, without the Notes window. Right-click the icon, or use the "⋯" button, for the usual menu; drag the corner grip to resize. With no quick note marked, the icon behaves exactly as before. Other apps can open the quick notes via `tippi://schnellnotiz` (with none marked, the Notes window opens; the URL accepts no parameters). On macOS 27 every permission hint now uses the list's new name, "Device Control and Data Access".
- **Clipboard paste waits and checks, update window shows what's new (v2.33)** — where an app won't let Tippi replace text directly (Apple Mail), the ⌘V now waits up to a second for the text field and checks that the text arrived before your old clipboard comes back; if it provably didn't, the result stays on the clipboard and Tippi tells you. The update window lists the changes of the new version. With macOS "Increase contrast" Tippi uses stronger colors, and icon-only buttons have names for VoiceOver.
- **Claude Haiku 5.5 as the Anthropic default (v2.32.1)** — cheaper than Haiku 4.5 and barely slower (0.85 s vs 0.67 s per dictation, measured); dictation cleanup now also drops German filler "also"/"genau". A Haiku 4.5 you picked yourself stays.
- **Dictation modes, faster local AI, Apple Intelligence (v2.32)** — hold an extra key with the single-key dictation trigger and the text arrives already processed: ⇧ Improve, control Defuse, ⌘ Add emojis, the other ⌥ key a prompt of your choice (assign in Settings → Hotkeys; the extra key may come after you started holding). Dictation with a local MLX model no longer waits up to 20 s after a pause — Tippi prepares the model while you speak (measured: 0.6 s instead of 3.1 s for the cleanup step). Dictation now fits the text at the cursor (spacing, capitalisation, period; never in password fields, terminals or code editors) and goes to the clipboard instead of into another field of the same app. New provider: Apple Intelligence (macOS 26+, on-device, no key) — good for cleanup and emojis, it invented content for Improve and Defuse in our test. Parakeet Ultra is selectable; v3 stays the default (not better in an own 8-sentence German test).
- **Sort notes (v2.31)** — the arrow button above the note list sorts by Modified, Created or Name (A–Z), optionally reversed, and the choice syncs across your Macs. macOS reset a note's creation date on every save, so Tippi now keeps it in a small hidden file (`.notes-created.json`) that TippAI reads too. Notes from before 2.31 start out with their last modification date.
- **Dictation in the notch with [Gnotchi](https://github.com/miwixyz/Gnotchi) (v2.30)** — while Gnotchi 0.2.0 or later runs, the notch shows your dictation (mic with your voice level, then “transcribing”) and Tippi hides its own pill. With live text on and Gnotchi 0.3.0 or later, the notch also shows the last two lines of what you say. The text goes over a local socket that only opens to the real, Developer-ID-signed Gnotchi; the recording state itself is a local notification without any text. Without Gnotchi nothing changes.
- **Insert the last dictation again (v2.45)** — ⌃⌥⌘V writes your last dictation at the cursor once more, for when it landed in the wrong place or the text box was missed (Settings → Hotkeys, on by default). The text stays in memory only, 30 minutes at most, never on disk or in the log, and never goes into a password field; in a terminal it goes in as one line without Return.
- **Desk gadget (v2.44, off by default)** — Tippi’s ESP32 desk gadget shows the dictation state on its face: listening, thinking, done (Settings → General → Desk device). Only the state word goes into your home network, signed with HMAC-SHA256 and a key from the keychain; the gadget rejects old and repeated messages.
- **Stream Deck** — an own plugin for Elgato Stream Deck (Stream Deck +, Neo and every other model): start/stop or hold-to-talk dictation with modes, mail dictation, voice note, apply any prompt (your own too) to the selection, open Tippi, translate, emoji, notes, quick note, screen text, password, insert last dictation again, pause, autocomplete and dictation language. On the Stream Deck + one dial picks the dictation mode and shows the mic level, another browses your prompts. Ready-made profiles for Stream Deck +, Neo and Stream Deck MK.2 are installed with it; the MK.2 one has five topic pages with every function and every built-in prompt, plus page and back-to-main-profile keys. Off by default (Settings → General → Stream Deck).
- **Pause Tippi (v2.29)** — menu bar → Pause Tippi for 15 minutes, 1 hour, until tomorrow morning or until you resume, or ⌃⌥⌘P to toggle. Pauses what Tippi does on its own (selection popup, autocomplete, snippets, emoji replacement); hotkeys keep working. Gray dot on the menu bar icon while paused.
- **Quick action “Lowercase + hyphens” (v2.29)** — `a-b` in the popup turns “Bob Trevino likes it” into `bob-trevino-likes-it`, like a URL slug. Umlauts transliterated, punctuation dropped.
- **Autocomplete runs inside Tippi, with alternatives (v2.27, Labs)** — optional switch “Run inside Tippi”: suggestions are computed in-process with Apple’s MLX Swift instead of the MLX server (Gemma 4 E4B if downloaded, else E2B; nothing is downloaded). Measured on 40 cut points in TextEdit: mid-word 13/20 instead of 9/20, word start 3/20 instead of 2/20, median 0.5 s, and the server-side hang can’t happen. Mid-word, ↓ shows three alternatives and 1–3 picks one (target word among the three in 27/40 cases vs. 21/40 as the suggestion). Gemma 4 E4B is selectable under Providers → MLX
- **Autocomplete completes the word you started (v2.26, Labs)** — mid-word, Tippi now finishes the word first and then continues (“Besch” → “Bescheid geben.”). Measured on 80 cut points in real German text: 0 of 40 correct mid-word before, 20–22 of 40 now. Works with Gemma 4 as the local model; other models keep the previous behaviour
- **Screen OCR, faster and clearer (v2.25)** — the selection is ready sooner (displays are remembered instead of enumerating every window, all monitors are captured at once; measured 0.3–0.5 s with two monitors) and you can see when to start: the screen dims noticeably, the crosshair is there right away, and a glass hint reads "Drag to select an area · Esc to cancel". New overlay in the style of the macOS screenshot tool — white frame, corner marks, dimensions in a glass capsule, smooth dragging on wide monitors
- **Quiet when idle, tidier provider list (v2.24)** — after a dictation Tippi no longer keeps about 20 % CPU busy (an invisible confirmation animation kept running); Claude Haiku 5.5 is selectable; Kimi, Scaleway, Groq and Nebius are gone, a stored choice moves to the next provider with a key
- **New app-family design (v2.20)** — shared look with Kalli, TippAI and Qotti: the calm "Slate" palette (accent slate blue, light and dark), the typeface **Plus Jakarta Sans** (SIL Open Font License, bundled), and tinted glass so the selection bar and popups no longer take on the colors of the app underneath. Prominent buttons and selected rows stay readable in dark mode (white text ≥ 4.6 : 1)
- **Works everywhere** — Mail, Safari, Notes, Slack, VS Code, Pages, every text field on macOS
- **It tells you what broke and what to do (v2.11.5)** — the menu bar used to say only "Fehler". It now names the cause, puts the next step on its own clickable row that opens the right place in Settings, and announces a failure on its own — once per new problem, silently. If notifications are denied the menu still carries everything. A stale local server holding the MLX port is cleared automatically (v2.11.7); a *foreign* program holding it is named with its pid rather than killed
- **26 built-in prompts** — Improve, Fix Grammar, Shorten, Lengthen, Make Formal, Make Casual, Simplify, Humanize, Add Emojis, Defuse, Lead with the point, Follow up, Decline politely, Summarize, TL;DR, Bullet points, Meeting notes, Action items, Email reply, LinkedIn post, Instagram caption, Facebook post, Adapt for App, Translate → DE, Translate → EN, Translate → ES; language-aware prompts use `{language}`
- **Per-prompt provider override** (Settings → Prompts → edit a prompt, or "Switch provider" right in the result) — pin any prompt to a specific AI provider/model, independent of your global default. Useful when a fast local model is right for most tasks but too small for one specific prompt on long or fact-dense text; the preview also flags a result that came back identical to the input
- **Ambient prompt filtering** — the prompt list narrows live while you type, no shortcut or mode switch. With text selected the instruction field feeds the filter behind the scenes (Return still runs your instruction verbatim, `↓` then Return picks from the pre-filtered list). Without a selection you just type at the popup — query appears in the header, `⌫` shrinks it, `⎋` first clears the query then closes the popup, digit shortcuts `1–9` still work when nothing is typed
- **Custom prompts** — write your own AI instructions for repeatable tasks (e.g. "Rewrite as Slack message", "Translate to Bavarian", "Convert to bullet list"); supports `{clipboard}`, `{app_name}`, `{language}`, `{selected_text}` variables resolved at trigger time
- **Prompt chains** — link several prompts into one hotkey; each step's output feeds the next (e.g. built-in "Cleanup → English" fixes grammar, then translates). The preview shows the current step; if a step fails, the last good result stays editable
- **Verifiable hot keys (v2.9)** — every hot key (main trigger, Translate, Emoji, Notes) shows its real registration state in Settings → Hotkeys: active with the current combination, or the actual reason it is not — including when another app already owns that combination, which `RegisterEventHotKey` reports but Tippi used to discard. **Reset to default** and **Test trigger** sit next to each one, so a hot key can be verified without pressing a key at all. Changing a combination now takes effect **immediately** instead of on the next launch, and a missing Accessibility permission is one button away instead of a sentence pointing at System Settings
- **Text from a screen selection (v2.12)** — press ⌥⌘2, drag a rectangle over anything that can't be copied (a screenshot, an image-only PDF, a video still) and the text lands in your clipboard. Recognition runs locally via Apple's Vision framework (German + English); the captured image never touches disk and there is no history. **Ships off** — it needs the Screen Recording permission, which is permanent once granted, so you only grant it if you want the feature. The result is deliberately **not** handed off to iPhone or iPad: a selection may contain a password. Optional "hide from clipboard history" for confidential captures. Design notes: `docs/SECURE-DESIGN-screen-ocr.md`
- **Freeze-first screen capture (v2.12.3)** — the screen is frozen the instant you press the shortcut, and the selection happens on that still. A pop-up, dialog or tooltip that would close the moment focus moves is therefore still in the picture. You also see exactly what was captured. True menus stay out of reach: they run their own event loop and swallow global shortcuts
- **Join wrapped lines (v2.12.2)** — OCR returns one entry per screen line; this reassembles paragraphs while keeping bullets, numbered lists and sentence breaks intact. Hyphenated line breaks are joined without a space. On by default, off for code or tables
- **Import / Export custom prompts** — share prompt collections as `.tippipack` files; merge or replace on import
- **Local quick actions** — instantly format or transform selected text without an AI call: Bold, Italic, Underline, Strikethrough, Highlight, Bullet List, Quotation Marks, Uppercase, Lowercase, Capitalize Words, Underscore, Capitalized + Underscores (`All_Of_This`), Hyphenate, Convert Umlauts (ä→ae, ö→oe, ü→ue, ß→ss — also applied automatically by Underscore/Hyphenate so filename-style output is actually web-safe), Parentheses / Square Brackets / Curly Braces, Join Lines, Character Count, and Word Count. Available in the hotkey popup, or — opt-in — as an **auto-popup that appears next to any text selection, PopClip-style** (Settings → General; position below/above/left/right, auto-flips to the opposite side if the preferred one doesn't fit)
- **Currency converter** (v2.19) — select an amount like `23 €`, `62,700 円` or `USD 1,100`, click `€→$` and pick one of up to 5 favorite currencies: a small hint at the selection shows the result (`≈ 26.19 $ · copied`) and the amount is on the clipboard, your text stays as it is. If you prefer (Settings → General → Result), `23 € (≈ 26.19 $)` is also appended. 28 currencies, symbols and codes, both number formats. Rates By [Exchange Rate API](https://www.exchangerate-api.com), fetched once a day
- **Password generator** (v2.19) — menu bar or hotkey popup: 12 characters with upper/lower case, digits and symbols, no look-alikes, inserted at the cursor
- **Text Snippets (v2.0)**: type a trigger anywhere (`:mlg`, `:nl`, …) and it expands instantly, no hotkey. Imports existing [Espanso](https://espanso.org) match files into Tippi's own store (since v2.10, so snippets survive a moved file) or create simple triggers in Settings → Snippets. Dynamic values (today's date, a weekday this week ± N days, the current calendar week) are built with an "Insert Variable" picker, so no shell syntax is ever typed or seen. Every match file needs one-time approval before its triggers go live
- **Notes window (v2.3, pin in v2.4, AI titles + Finder-visible folder in v2.5, more in v2.6/v2.7/v2.8, live sync in v2.11.6)** — **Notes written on your other Mac appear by themselves** while the window stays open, and the note you are typing in is never overwritten: an external change waits, the footer says one is waiting, and it applies the moment you leave that note. **A stuck iCloud upload shows** (v2.43): if a note has been on this Mac only for over a minute, the footer says “Not in iCloud: n” in orange. Nothing is deleted through that path — in an iCloud container a file that has not downloaded yet looks exactly like a deleted one, and notes have no trash. **Favorite a note** (v2.8) from its context menu or a star button on the row; favorites sort into their own section above the rest, synced the same way as other window prefs. **Tippi's own AI/formatting tools now work inside Notes** (v2.8.3) — select text in a note and the same selection popup and ⌥⌘T local actions/prompts that work in every other app now replace correctly in Notes too, via a direct native path instead of the Accessibility APIs meant for other apps. A sparkles button asks your configured AI provider for a short title and inserts it above your text, never replacing anything. **Hide the note list** with the sidebar button or ⌃⌘S (like Apple Notes); the state is remembered, and every icon button explains itself on hover. A dedicated hotkey (default **⌥⌘N**, configurable in Settings → Hotkeys, same enable-toggle-plus-remap pattern as Translate and the emoji picker) opens a resizable window: a note list on the left, a plain-text editor on the right, standard Mac titlebar with a solid window body and translucent sidebar (v2.9). **Appears in ⌘Tab while open** (v2.6) — Tippi is normally a menu-bar-only app with no Dock icon, invisible to the app switcher entirely, so a temporary Dock icon appears while Notes is open and disappears when it closes. **Keep that icon in the Dock** (right-click → Options → Keep in Dock) and a click on it opens Notes — as does opening Tippi again while it runs. Works while Tippi is running (launch at login); if it is not, the click only starts the app. A toolbar pin button keeps it floating above every other app regardless — switch apps, Spaces, or into a full-screen app, and it stays visible instead of getting buried like a normal window. **Font + size are choosable** (v2.6) via the standard macOS Font Panel and **persist across sessions**. Pasting anything with formatting (an email, a web page, a styled document) lands as clean plain text automatically, with a quiet "Formatting removed" toast confirming it — no menu, no extra step (that toast can no longer get stuck on screen, v2.7). Native spell check and a live word/character/line counter are built in; bulleted, checklist and numbered lists continue on Return, and a click on `[ ]` checks an item off (v2.23), with comfortable padding around the text (v2.7). **Export any note as `.txt`** (v2.7) via a toolbar button — a save panel for sending a copy somewhere outside iCloud Drive. Each note is its own plain `.txt` file, named after its title (v2.6) and visible as `iCloud Drive → Tippi → Notes` in Finder — synced across your Macs via iCloud, with a local fallback (and automatic migration into iCloud once it becomes available) when you're signed out. Window size/position, sort order, pin state, and font sync too, via a separate small iCloud key-value store — note content and API keys never touch it
- **Emoji picker + `:name:` shortcodes (v2.1)**: a dedicated hotkey (default **⌥⌘E**) opens a Spotlight-style picker: type to filter, arrow keys to move, Return inserts at your cursor in whatever app you were in; recently used emoji come first. Or skip the picker entirely and type `:rakete:` and it becomes 🚀 instantly, anywhere, no hotkey. **Search and shortcodes work in German and English** (`:rakete:` = `:rocket:`, `:daumen:` → 👍), backed by 1906 emoji from pinned Unicode data plus 135 hand-picked everyday shortcuts (`:daumen:` 👍, `:herz:` ❤️, `:danke:` 🙏). Unknown names are left exactly as typed (Tippi never guesses), and a shortcode must contain a letter, so `12:30:` or `10:1:` can't turn into an emoji mid-sentence. **Text emoticons** (`:-)`, `;-)`, `:(`, `<3`, `XD`, …) convert too, on their own toggle; they only fire after whitespace, so `a[:(b)]` and `http://` stay untouched. From `:e` onwards a **live suggestion list** appears next to the cursor: Space takes the top match, a click takes any, Escape dismisses. It never steals keyboard focus, so arrow keys and Return keep belonging to the app you're writing in
- **Permissions tab (v2.18)** — Settings → Permissions lists Accessibility, Input Monitoring, Microphone, Screen Recording and Notifications with their real status, what each one is for, and a button that opens the matching page in System Settings.
- **Snippets in the “:” list (v2.18)** — type `:` and a few letters and your own snippets show up ahead of the emoji, with a one-line preview. Space takes the top one, a click any of them. Imported snippets that run a shell command are left out on purpose: their approval covers the full trigger only.
- **Snippet Search (⌥⌘B)** — opens a small window over any app with all your active snippets. Type a few letters to search names, triggers and text, ↑/↓ to pick, Return inserts at your cursor (your clipboard is restored). **More formal** (⌘1) and **more casual** (⌘2) rewrite the selected snippet with your AI provider first; the result is shown in the window and only Return inserts it. Give snippets a name in the editor (“Invoice attached”), imported Espanso ones too. Imported snippets that run a shell command are left out, like in the “:” list. Hot key changeable or off in Settings → Hotkeys.
- **Live text while dictating (v2.22)** — the recording window shows your words as you speak (Settings → Dictation, off by default, Parakeet only), in three text sizes, and the indicator can sit in six places; switching microphones mid-dictation (e.g. AirPods) keeps recording. Details under Quick start
- **Press Return after dictation, per app (v2.16)** — add apps under Settings → Dictation (e.g. the Claude app) and a dictation is sent right away. The list starts empty. Return only fires if the app is still in front, and not if you cancelled. In terminals, code editors and coding agents (Terminal, iTerm, Ghostty, VS Code, Codex …) Tippi presses Return only when AI cleanup left your dictated text unchanged, and inserts it as one line — a command there can never come from the AI.
- **Autocomplete while typing (Labs, off by default, v2.15)** — pause briefly while typing and your **local** model suggests the rest of the sentence (up to eight words) in grey right at the cursor — based only on the current line, once it has a few words, never after a finished question, and never when it would just repeat your line (an answer instead of a continuation) — in any app with a regular text field and in Apple Mail. **⇥ takes the next word**, the rest stays; **⇧⇥ takes the whole suggestion** at once — both keys can be changed (Settings → Autocomplete: ⇥, →, ↓ and F-keys with any modifier, the key above ⇥ only bare, anything else only with ⌘/⌃ — so no key you type with can be swallowed; Tippi's own hotkeys and ⌃Space are refused, picking the other action's key swaps them); keep typing the suggested letters and it stays too, anything else dismisses it. Your custom words are passed along when you start typing one of them or one is already in the line, so names and brands come out spelled your way. The accept keys are only intercepted while a suggestion is visible, so indenting in a code editor keeps working. The suggestion sits in a small glass capsule with a key hint (can be hidden). Everything you type goes **only to the MLX server Tippi started itself** on this Mac (never a cloud provider, never a foreign server that happens to sit on the same port) and is **never stored or logged**. Password fields, secure input and an editable app list (password managers and terminals by default) are never read. Turn it on from the menu bar or in Settings → Autocomplete, which also shows the model in use. Design: `docs/SECURE-DESIGN-autocomplete.md`
- **8 AI providers** — choose any combination, switch freely:
  - **OpenAI** (default: `gpt-6-luna`, sent with `reasoning_effort: none`)
  - **Anthropic Claude** (default: `claude-haiku-5-5`)
  - **Google Gemini** (default: `gemini-flash-latest`, auto-updating alias)
  - **Mistral** (default: `mistral-small-latest`, EU hosting)
  - **OpenRouter** (default: `openai/gpt-6-luna`) — unified gateway, 300+ models behind one key, `vendor/model` id format, pass-through pricing
  - **Ollama** (local, fully offline)
  - **MLX** (local, Apple-Silicon-native, ~1.5–2× faster than Ollama) — Tippi manages a local `mlx_lm.server` on demand, defaults to the faster Qwen 3.5 2B (4-bit) preset, keeps larger quality presets available, auto-starts on launch when MLX is your preferred provider, and shows generation time in the preview badge.
  - **Apple Intelligence** (local, macOS 26 or later with Apple Intelligence switched on) — Apple's own on-device model: nothing to install, no key, no model to pick. Fast and good for dictation cleanup and emojis; for "Defuse" and "Improve" it made things up in testing, so use a cloud or MLX model there
- **Proactive model-retirement warning** — Tippi checks each configured provider's live model catalogue in the background at launch and flags in Settings if your selected model has been retired, instead of only finding out when a real task 404s.
- **Voice Input** — trigger the hotkey with no text selected: a popup with a mic button appears, click to start recording and click again to stop, Parakeet or Whisper transcribes locally, the popup shows the transcript with AI prompt options and an "Insert directly" button
- **Free-form instruction — typed or spoken** — select text, trigger the hotkey, then type an instruction in the popup's input field (e.g. "reply to this email politely", "translate to Spanish") and press Return, or press the mic button and speak it. Tippi follows it literally: transform instructions (translate, summarize, shorten) operate on the text as-is, reaction instructions (reply, respond) produce an answer. The field auto-focuses; press ↓ to jump back to the prompt list
- **Dictation mode (v1.7+)** — a dedicated hotkey (default **⌃⌥⌘M**) starts recording, press again to stop; Whisper transcribes locally and inserts the text at the cursor — no popup, no text selection. A floating pill shows recording (live waveform), transcribing, and AI-cleanup state with the actual provider name (e.g. "· ✨ Mistral"). **Dictation for emails (v2.21)**: a second hot key (default **⌃⌥⌘B**) writes greeting, one sentence per line and sign-off, and never presses Return; the same layout is an optional switch for normal dictation (Settings → Dictation)
- **Custom words, including pronunciation variants**: Settings → Dictionary & Snippets → Custom words keeps the house spelling of brands and names (iPhone stays iPhone, not Iphone) during AI cleanup. When transcription hears a *different real word* (you say "Tippi", it writes "Tipi"), add an arrow entry: `Tipi → Tippi` (`->` and `=>` work too; several heard variants with commas). Tippi swaps exactly that whole word right after transcription, for Parakeet and Whisper, with or without AI cleanup; word parts ("Tipis") and punctuation stay untouched. The AI is deliberately never allowed to guess such swaps and only ever sees the target spelling
- **Translate Quick Panel** — a dedicated hotkey (default **⌥⌘L**) opens a Spotlight-style window anywhere; if text is selected it's pre-filled automatically, otherwise type, paste, or dictate it. Source/target language pickers (German, English, Spanish, French, Japanese; source defaults to auto-detect) with a one-click swap button. Input grows with multi-line text and the result scrolls, so a long selection is never clipped. **Replace (⌘⏎)** writes the translation back over the text it came from — shown only when you opened the panel on a selection; otherwise the result is yours to copy (⌘C) and nothing is inserted automatically
- **Local Whisper transcription** — speech never leaves your Mac; model downloaded in-app (Settings → Dictation); choose Tiny / Base / Small in English or multilingual, or Large v3 Turbo (874 MB, more accurate, slower); switch between downloaded models with “Use”
- **Streaming preview**: the AI result streams in token by token instead of appearing all at once after a wait (real streaming for OpenAI, Mistral, OpenRouter; Anthropic, Gemini, Ollama, MLX and Apple Intelligence show it in one piece)
- **Iterative refine** — once a result is ready, type a follow-up in the Refine field ("shorter", "more formal", "add a greeting") to rewrite it in place; chain as many refinements as you like
- **Preview before applying** — side-by-side original vs. AI suggestion, then Replace / Append / Copy / Regenerate, with keyboard shortcuts (Return = Replace, ⌘C = Copy, ⌘Return = Append, ⌘R = Regenerate, Esc = Cancel). A result that hits the model's length limit is kept and flagged "Cut off" rather than discarded
- **Optional provider fallback** — Providers tab → if your chosen provider fails (rate limit, server or network error), Tippi can retry the next configured provider; off by default since it sends your text to a second provider
- **Auto-updates via Sparkle 2** — menu bar → "Check for Updates…", automatic check at launch
- **Configurable global hotkey** — record any combination in Settings, or use macOS's built-in keyboard shortcut binding
- **Autostart at login**
- **Liquid Glass where it belongs (v2.5, scoped in v2.9)** — floating panels (cursor popup, selection action bar, emoji picker, Translate panel, preview, toast, recording indicator) use Apple's Liquid Glass on macOS 26 and later. Window bodies deliberately do not: any full-window translucency blurs the wallpaper down to its average colour, so a coloured desktop turns the window into fog — `glassEffect` and `.regularMaterial` look identical in that role. Settings, Notes and Welcome keep a solid window body with a translucent sidebar, the same split Finder, Mail and Notes.app use
- **Dark Mode + Light Mode** — fully adaptive UI; all surfaces use macOS semantic materials and system colors; brand palette has explicit dark-mode variants. Follows the system by default, or pick one for Tippi alone in Settings → General → **Appearance (System · Light · Dark)** — applies to every window, panel and popup, stays on this Mac (not synced: the right choice depends on the display)
- **DE + EN UI**
- **Encrypted local History (opt-in, v1.9+)** — turn it on in Settings → History to keep a searchable log of every AI transformation and every dictation (since v2.49 also the unpolished ones, with the reason; since v2.58 how the recording started: time to first sound, leading silence and microphone, without any spoken text). The `input` and `output` fields are encrypted at rest with AES-GCM via CryptoKit; the 256-bit key lives in your macOS Keychain (no iCloud sync). Browse entries side-by-side in a detail sheet, export the full set as JSON or CSV, or wipe everything with a confirmation. Default **OFF** — nothing is written to disk until you opt in.
- **Privacy-first**:
  - **BYOK** (bring your own API key) — keys stored in macOS Keychain only
  - **No telemetry, no analytics, no crash reporting**
  - **No request history by default** — opt-in encrypted local History (AES-GCM, Keychain key, no cloud). When off (default) your text never leaves your Mac except to the AI provider you chose.
  - **Voice processing fully local** — Whisper runs on-device, no audio sent anywhere
  - **Open source** under MIT

---

## Requirements

- macOS 15 Sequoia or later
- Apple Silicon Mac (M1, M2, M3, M4, M5)
- At least one AI provider:
  - An API key for one of the five cloud providers (OpenAI, Anthropic, Google Gemini, Mistral, OpenRouter), **or**
  - [Ollama](https://ollama.com) installed locally (free, no key required), **or**
  - **MLX** — no manual install needed; Settings → Providers → MLX → "Install MLX…" handles everything (`uv` + `mlx-lm`) from the app
- **Voice features** (optional): nothing to install. Parakeet v3 (the default engine) downloads its model on first use; for Whisper, download a model via Settings → Dictation (in-app download, no manual install)

---

## Installation

### From the latest release

1. Download **[Tippi 2.37.0 for macOS](https://github.com/miwixyz/Tippi/releases/download/v2.37.0/Tippi-2.37.0.dmg)** or pick another version from [Releases](https://github.com/miwixyz/Tippi/releases).
2. Open the DMG, drag **Tippi.app** to `/Applications`
3. Launch Tippi from your Applications folder
4. Follow the in-app setup wizard (grant the Device Control and Data Access permission, called Accessibility before macOS 27; optionally enter an API key)

Tippi checks for updates automatically at launch. You can also trigger a check manually via the menu bar icon → "Check for Updates…".

### From source

```bash
git clone https://github.com/miwixyz/Tippi.git
cd Tippi
brew install xcodegen
make open
```

Then build and run in Xcode (⌘R). Note: an unsigned build will have TCC permission quirks. For a stable signed build see [Building a release](#building-a-release) below.

For a local command-line build, `make build` writes to `build/Build/Products/Release/` and signs the app with your **Apple Development** certificate (Developer ID is reserved for notarised releases — a Developer-ID-signed local build gets killed at launch because the embedded development profile doesn't match):

```bash
make build
open build/Build/Products/Release/Tippi.app
```

> Launch via `open` (or Finder), not by running the inner `Contents/MacOS/Tippi` binary directly — on macOS 26 a direct-binary launch breaks the bundle's TCC identity and Accessibility reads as not-granted.

---

## Quick start

### 1. Grant permissions

Tippi needs the **Device Control and Data Access** permission (called **Accessibility** before macOS 27) to read selected text from other apps and paste results back. The wizard guides you to System Settings → Privacy & Security → Device Control and Data Access (Accessibility before macOS 27). Toggle **Tippi** on.

For Voice Input, macOS will also prompt for **Microphone** access on first use.

### 2. Add an AI provider

Menu bar ✏️ → **Settings → Providers** tab. Enter at least one API key. Recommended starting point:

- **Easiest cloud setup**: [platform.openai.com → API keys](https://platform.openai.com/api-keys), creates `sk-…`, paste into the OpenAI field
- **Free + private**: install [Ollama](https://ollama.com), then `ollama pull llama3.3` in Terminal — Tippi picks it up automatically with no key

### 3. Use it

In any app: select some text → press **⌥⌘T** (the default global hotkey).

Tippi's prompt menu appears at your cursor. Pick a transformation. The preview window shows your original and the AI suggestion side by side. Click **Ersetzen** (Replace) or press Enter — done.

**Important:** Tippi is **not** PopClip — marking text alone does **not** open the menu. You must press the hotkey (or use the menu bar → **Trigger Tippi…**).

### 3b. Local quick actions (v1.6+)

With text selected, the popup shows **Quick actions** above the AI prompts — instant, local transforms (no API call):

| Action | Effect |
|--------|--------|
| Bold / Italic / Underline / Strike | Rich text where supported; Markdown-style fallback in plain-text apps |
| Highlight | Yellow background where formatting is supported; plain-text apps keep the text unchanged |
| Bullet List | `- ` before every non-empty line (already bulleted lines stay as they are) |
| Quotation Marks / Parentheses / Square Brackets / Curly Braces | `„hello“` (system quotation marks), `(hello)`, `[hello]`, `{hello}` |
| Uppercase / Lowercase / Capitalize | Case changes |
| Underscore / Hyphenate | `hello world` → `hello_world`, `hello-world` |
| Capitalized + underscores | `all of this` → `All_Of_This` (only first letters change, `CINEWEB` stays) |
| Join Lines | Multi-line selection → single line |
| Characters / Words | Count only (text unchanged); the selection bar shows the character count right away |
| Convert currency | `23 €` → hint `≈ 26.19 $ · copied`, amount on the clipboard (or appended: `23 € (≈ 26.19 $)`) — pick one of up to 5 favorite currencies (Settings → General) |
| Generate password | 12 characters with upper/lower case, digits and symbols, no look-alikes; also in the menu bar |

A short confirmation toast appears near the cursor after a quick action runs. Toggle visibility: **Settings → General → Show local quick actions**.

**Best results:** native editors (**TextEdit**, **Notes**, Mail compose). Spotlight/search fields and some web inputs may not expose selection to Accessibility — use **TextEdit** to verify permissions.

### 4. Voice Input (bonus)

Press **⌥⌘T** with no text selected. A small popup with a mic button appears. Hold the button to record, release to transcribe. Whisper processes your audio locally. The popup shows the transcript — pick an AI prompt to transform it, or click "Insert directly" to paste as-is.

**Voice Instruction:** select text first, then click the mic button in the popup, speak your instruction and click again (e.g. "translate this to English"). Tippi applies it via AI — no prompt menu step.

Parakeet v3, the default speech engine, downloads its model on first use. If you switch to Whisper, download a Whisper model first: Settings → Dictation → Download Model.

### 4b. Dictation mode (v1.7+)

**Remember a correction (optional):** Enable it under Settings → Dictionary & Snippets → Custom words. After a regular dictation in a supported text field, open Tippi’s menu and choose **Remember Correction**. Enter the phrase shown before saved corrections, then its correct form, for example `Google Fonds → Google Fonts`. Include nearby words when the phrase could mean something else. Confirmed pairs stay on this Mac and can be edited or removed in Settings. They apply to later regular dictations, including with AI cleanup off. Supported fields include Tippi’s Notes editor and fields where macOS Accessibility can verify direct insertion.

A faster path for pure dictation, with no popup. Enable it in **Settings → Hotkeys → Enable dictation hot key** and pick a hotkey (default **⌃⌥⌘M**). Then, in any text field: press the hotkey to start recording — a floating pill appears with a live waveform driven by your mic level — press again to stop. Tippi transcribes locally (Parakeet v3 or Whisper) and inserts the text at the cursor.

**Optional AI cleanup** (Settings → Dictation → Post-process): Tippi sends the raw transcript through your active LLM provider to remove filler words in whatever language you dictated in (German/English/Spanish/French/Japanese) without stripping words that carry real meaning (e.g. English "also"), remove stutter-style word repeats, add punctuation and correct capitalization (including German noun capitalization), and fix self-corrections. Only runs on inputs ≥ 50 characters; adds 1–3 s latency. If the model responds conversationally instead of cleaning, Tippi detects this and inserts the raw transcript with a toast — dictation never breaks.

**Line breaks and punctuation** (Settings → Dictation, off by default, e.g. for emails): fixed rules, no AI. Greeting on its own line, one line per sentence, an empty line before the closing (also embedded, “Vielen Dank und liebe Grüße”), a colon after “the following …”; abbreviations like “Dr.” or “3. Oktober” are not split, a single sentence stays as it is, and terminals and auto-Return apps are left alone. **Dictation for emails** (v2.21): a second dictation hot key (⌃⌥⌘B by default, Settings → Hotkeys) that always applies this layout and never presses Return; the recording indicator shows an envelope.

**Live text while recording** (Settings → Dictation, off by default, Parakeet only): the recording pill shows what you are saying, updated about once a second, with the latest words at the end. It re-reads everything recorded so far with the same local Parakeet model that produces the final text, so what gets inserted on release matches the last preview — no second model, no text jumping around. It costs one extra recognition pass per second (the pause stretches automatically when a pass gets slow), so leave it off on older or slower Macs. Text size Normal / Large / Extra large (13 / 17 / 22 pt) for reading from a distance; the window grows with it. **Position** of the pill (with or without live text): top or bottom, each left, center or right (Settings → Dictation; existing top/bottom settings stay as they were). Measured on a Mac mini M2 Pro: first words about 2 s after you start speaking, ≤ 0.4 s per pass on a 34-second dictation (details: `docs/spikes/2026-10-02-live-diktat/`).

**Mute system audio while recording** (Settings → Dictation → System Audio, off by default): mutes your Mac's speakers/output for the duration of any recording (dictation, the voice-command popup, or the translate panel) and restores the exact previous state afterward — if your speakers were already muted, they stay muted. Useful when music or a video is playing while you dictate.

Avoid combos macOS reserves (e.g. ⌥⌘D toggles the Dock) — Tippi can't receive a system-claimed shortcut.

### 4c. Translate Quick Panel (v1.15+)

A Spotlight-style translator, independent of the "select text" flow. Press **⌥⌘L** anywhere — nothing needs to be selected — and a floating window opens centered near the top of the screen. Type or paste text, press Return, and Tippi auto-detects whether it's German or Spanish and translates to the other language. No language picker.

- **Speak instead of typing** — the mic button records locally (same Whisper/Parakeet engine as dictation) and auto-translates the transcript.
- **Hear the result** — the speaker button reads the translation aloud with a natural macOS voice, automatically picking a German or Spanish voice to match. Install an Enhanced/Premium system voice (System Settings → Accessibility → Spoken Content) for the most natural output.
- **Read-only** — the result is shown for manual copy (⌘C or the Copy button); nothing is auto-pasted or auto-copied, so it never touches your clipboard unexpectedly.
- Matches the system light/dark appearance and switches live. Change the hotkey in Settings → Hotkeys; a menu bar **Translate…** entry works too.

Runs through your configured AI provider, same as everything else. The default direction (German ⇄ Spanish) is built in; for other language pairs, use a custom prompt with the main hotkey.

### App compatibility

Tippi reads and writes text via the Accessibility API, falling back to a clipboard (⌘C/⌘V) round-trip. This covers native macOS apps (Mail, Notes, Safari, TextEdit, Pages) and Microsoft Office fully. **Dictation (insert at cursor) and text capture work everywhere, including Electron/Chromium apps** such as Obsidian, Claude, ChatGPT, Slack, and VS Code. One limitation: **transforming and replacing a *selection* in Electron/Chromium apps cannot be done in place** — those editors drop the live selection when the picker appears and ignore Accessibility text writes. Tippi detects this and, instead of appending, copies the result to the clipboard and shows a "Copied — press ⌘V to insert" toast. Use dictation there, or transform in a native app for in-place replacement.

---

## Configuration

### Global hotkey

**In-app** (Settings → Hotkeys): click the hotkey field, press your desired combination. Saved automatically.

If the in-app hotkey doesn't fire on your machine (self-signed builds can hit macOS TCC quirks), use the **macOS-native fallback** offered in Settings → Hotkeys → "Open macOS Keyboard Shortcuts":

1. macOS Settings → Keyboard → Keyboard Shortcuts → App Shortcuts → **+**
2. Application: **Tippi.app**
3. Menu title: exactly `Trigger Tippi…` (the `…` is one character, type Option+`.`)
4. Shortcut: your choice

This route always works because macOS does the binding, not Tippi.

**Safety hotkey:** **⌃⌥⌘T** (Control + Option + Command + T) always registers via Carbon and does not require Input Monitoring.

**Default hot keys** (all changeable in Settings → Hotkeys, except the safety hotkey and the Notes sidebar):

| Hot key | Action | On by default |
|---|---|---|
| ⌥⌘T | Trigger Tippi (prompt popup, voice input without a selection) | yes |
| ⌃⌥⌘T | Safety hotkey, same as ⌥⌘T | yes, fixed |
| ⌃⌥⌘M | Dictation (or a single key such as right Shift) | no, "Enable dictation hot key" |
| ⌃⌥⌘B | Dictation for emails (v2.21) | yes, once dictation is on |
| ⌥⌘L | Translate Quick Panel | yes |
| ⌥⌘E | Emoji picker | yes |
| ⌥⌘B | Snippet search (more formal ⌘1 / more casual ⌘2) | yes |
| ⌥⌘N | Notes window | yes |
| ⌃⌥⌘N | Voice note: quick notes + dictation into “Inbox” | yes |
| ⌃⌥⌘A | Reply by voice (Labs): dictate your intent, get a drafted reply in a preview | yes, once the feature is on |
| ⌃⌘S | Show/hide the note list (only while Notes is open, View menu) | yes, fixed |
| ⌥⌘2 | Text from a screen selection | no |
| ⌃⌥⌘P | Pause / resume what Tippi does on its own (popup, autocomplete, snippets) — v2.29 | yes, fixed |
| ⇥ / ⇧⇥ | Accept next word / whole autocomplete suggestion (only while one is visible) | with Autocomplete (Labs) |

### Local build permissions (test builds)

`make build` signs with your Apple Development certificate. The Accessibility grant is stable across rebuilds — but macOS keeps **one** entry per bundle ID (`com.tippi.app`) and checks it against the certificate. A local build and an installed Developer-ID release therefore **push each other out**: the one granted last wins, the other runs without the permission.

**Testing next to an installed release:** use `scripts/devid-testbuild.sh` instead. It produces a Developer-ID-signed build in `/tmp/tippi-devid/export/` that satisfies the existing grant — no toggling in System Settings.

**Changing the default model:** run `python3 scripts/modell-pruefstand.py <model-id>` first. It sends Tippi's built-in prompts (read live from `DemoPrompt.swift`, exactly as the app does) through 12 tuning cases and 8 held-back acceptance cases (`scripts/modell-pruefstand-abnahme.json` — don't tune prompts against those) and exits non-zero on any failure. Baseline 2026-10-02: `claude-haiku-4-5` 20/20 in 0.68 s; Sonnet 5 / 5.5 also 20/20 but ~1.1–1.2 s at twice the price. Then run `python3 scripts/diktat-pruefstand.py <model-id>`: it sends the dictation cleanup prompt (live from `DictationController.swift`) through 12 tuning and 6 held-back cases (`scripts/diktat-pruefstand-abnahme.json`) — fillers like German "also"/"genau", words that must not change ("Punkt acht"). The built-in prompt check above does not catch these. Measured 2026-10-28: `claude-haiku-5-5` 18/18 in 0.85 s, `claude-haiku-4-5` 17/18 in 0.67 s.

**Reply by voice:** `python3 scripts/antwort-pruefstand.py --mlx <model-id>` / `--apple` checks whether a *local* model can write a reply from a message plus a spoken intent without inventing promises, following instructions hidden in the message, or switching language/formality (9 tuning + 5 held-back cases in `scripts/antwort-pruefstand-abnahme.json`; `--gegenprobe` feeds 14 known-bad answers, all must be caught; `--eichen claude-haiku-5-5` calibrates the bench itself). The prompt is read live from `ReplyByVoice.swift`. Measured 2026-11-19 on a MacBook Air M5: `claude-haiku-5-5` (calibration) 9/9 + 5/5; `gemma-4-e2b-it-4bit` 8/9 + 3/5 in 0.4 s; Apple Intelligence **followed the injected instruction in both runs**, so it is ruled out for this feature. Gemma E4B not yet measured.

On **macOS 27** the Accessibility pane is called **Device Control and Data Access** (German: *Gerätesteuerung und Datenzugriff*). From **macOS 27.3** it is **System & App Protection Override** (German: *Umgehen von Schutzfunktionen für System und Apps*); choose to override system protections there. If you choose “Apps” (selected apps only), hotkeys, snippets and the selection popup do not work, and Tippi shows a notice under Settings → Permissions.

1. **System Settings → Privacy & Security → Device Control and Data Access** (Accessibility before macOS 27) → enable **Tippi**. If Tippi is not listed, add it via **+** → `build/Build/Products/Release/Tippi.app`.
2. Make sure only **one** `Tippi.app` with bundle ID `com.tippi.app` exists. A second copy (e.g. an old release in `/Applications`) creates a LaunchServices conflict that can bind the grant to the wrong bundle. Remove duplicates.
3. Launch via `open` / Finder, **not** the inner `Contents/MacOS/Tippi` binary — a direct-binary launch breaks the bundle's TCC identity on macOS 26.
4. If quick actions still fail in TextEdit: grant **Automation** → Tippi may control **System Events** (AppleScript fallback).
5. Restart Tippi after toggling permissions (`pkill -x Tippi` then reopen).
6. Reset if stuck: `tccutil reset Accessibility com.tippi.app`

### Default AI model

Settings → Providers → "Default Provider" picker. Tippi tries the chosen provider first. If it has no key, it falls through to the next configured one. Each provider also has a "Model" field — leave blank for the default (recommended in Sep 2026: `gpt-6-luna`, `claude-haiku-4-5`, `gemini-flash-latest`, `mistral-small-latest`, `llama3.3`).

### Custom prompts

Settings → Prompts → "New prompt":

- **Title** — what appears in the popup menu (e.g. "Rewrite as Slack message")
- **SF Symbol** — icon next to the title (find names at [developer.apple.com/sf-symbols](https://developer.apple.com/sf-symbols))
- **Instructions for the AI** — system prompt sent to the model along with your selected text

Custom prompts appear in the popup alongside the built-ins. They use the same default provider unless you pick another one in the prompt editor.

#### Edit and reorder any prompt

Settings → Prompts is one list of every prompt — built-in and custom mixed, in the order the popup shows them.

- **Reorder** — drag a row by its handle. The first nine get the digit keys `1–9` in the popup, custom prompts included. Prompts added later (yours, or new built-ins in an update) land at the end.
- **Edit built-ins** — title, symbol and instructions (for the built-in chain: its steps). Only what you change is stored; an untouched title stays in your language. Edited built-ins are marked and can be **reset to the original**.
- **Delete** custom prompts after a confirmation.
- Edits and order sync across your Macs via iCloud, like custom prompts. If both Macs change the order (or both edit built-ins) before syncing, the newer change wins as a whole.

#### Prompt variables

Use `{placeholders}` in your prompt instructions — Tippi resolves them at trigger time:

| Variable | Resolves to |
|----------|-------------|
| `{clipboard}` | Current clipboard content |
| `{app_name}` | App you triggered Tippi in (e.g. `Mail`, `Safari`, `Slack`) |
| `{language}` | Detected language of your selected text (e.g. `German`, `English`) |
| `{selected_text}` | The selected text itself — useful when you need to reference it explicitly inside the system prompt |

**App-aware tone** — one prompt, adapts to where you're writing:
```
Rewrite the following text for {app_name}.
In Slack: casual, max 2 sentences.
In Mail: formal with greeting.
Return only the result.
```

**Clipboard as style reference** — copy a sample text first, then select what you want to rewrite:
```
Match the tone and style of this reference from my clipboard:
{clipboard}

Rewrite the selected text in that style. Return only the result.
```

**Always stay in the right language** — works for any language, no hardcoding:
```
Improve the following text. Stay in {language}. Return only the improved version.
```

**Context-aware reply** — copy an email/message, then select your draft:
```
Context from clipboard: {clipboard}

This is a draft reply. Polish it so it fits the context above. Return only the improved reply.
```

#### Prompt chains (multi-step)

A prompt can run **several prompts in a row** instead of one. Each step's output becomes the next step's input — one hotkey, one preview.

In the prompt editor switch the **Type** from *Single step* to *Chain*, then add at least two steps. Any built-in or custom prompt can be a step (chains can't nest). Reorder with ↑/↓, remove with the trash icon.

- **Built-in example** — "Cleanup → English" fixes grammar, then translates the corrected text to English. Try it without building anything.
- **Progress** — the preview header shows "Step 2/3: …" while the chain runs.
- **Failure** — if a step errors (or references a deleted prompt), the chain stops and the last good intermediate result stays editable, with a red note explaining what broke.
- **Needs a provider** — chains run through your configured AI provider; there's no local-only fallback for a chain.
- Chains export/import inside `.tippipack` like any prompt. Steps that point at *custom* prompts by id won't survive an import into a different vault (built-in steps always do).

#### Import / Export custom prompts

Share your custom prompts with teammates or between devices using `.tippipack` files (JSON under the hood):

- **Export all** — Settings → Prompts → "Export All" → saves `Tippi-Prompts.tippipack`
- **Export single** — click the ↑ icon next to any prompt → saves `Tippi-[Title].tippipack`
- **Import** — "Import" button → choose a `.tippipack` → pick **Merge** (keep existing) or **Replace** (overwrite); imported prompts always get fresh IDs to avoid conflicts

### Built-in prompts

Tippi ships with 26 built-in prompts — all language-aware via `{language}`. A few of the most-used ones (full list lives in the app's prompt popup):

| Prompt | What it does |
|--------|-------------|
| **Improve** | Fixes spelling and grammar, cuts filler, tightens wordy phrasing and removes typical AI tells (buzzwords, dash connectors, stock phrases). Leaves sentences that are already fine alone; same meaning |
| **Fix Grammar** | Corrects spelling, punctuation, grammar only — no rewording |
| **Shorten** | Trims ~30%, keeps all key information |
| **Lengthen** | Expands ~50% by spelling out what the text already implies, never inventing facts |
| **Make Formal** | Professional tone, no filler words |
| **Make Casual** | Conversational, natural language |
| **Simplify** | Plain language for adults new to the topic: short sentences, jargon explained |
| **Summarize** | 3–5 concise bullet points with the key facts |
| **Meeting notes** | Notes or transcript → decisions, tasks (with owner and deadline if named), open questions |
| **Lead with the point** | Restructures a message so the request comes first |
| **Follow up** / **Decline politely** | Friendly reminder or clear refusal from a few notes, no invented reasons |
| **Adapt for App** | Tone adapts to `{app_name}` — casual for Slack/WhatsApp, formal for Mail, bullets for Notes |
| **Translate → DE** | German translation, preserves tone and formatting |
| **Translate → EN** | English translation, preserves tone and formatting |

### Voice / Whisper model

Settings → Dictation → Download Model. Three sizes available:

| Model | Size | Speed | Notes |
|-------|------|-------|-------|
| Tiny  | ~75 MB | Fastest | Good for short commands, EN-only variant available |
| Base  | ~145 MB | Fast | Balanced accuracy/speed, recommended default |
| Small | ~465 MB | Slower | Best accuracy for long dictation or noisy environments |

Each size comes in an English-only or multilingual variant. English-only is faster if you only dictate in English.

### Autostart

Settings → General → "Launch Tippi at login". Wired through `SMAppService`, no login items entry needed.

---

## AI provider notes

| Provider  | Cost       | Speed   | Quality | Notes |
|-----------|------------|---------|---------|-------|
| OpenAI    | $          | Fast    | ★★★★   | Most popular. `gpt-6-luna` is the cheapest current model; Tippi turns its reasoning off. |
| Anthropic | $          | Fast    | ★★★★★  | Excellent prose quality. `claude-haiku-5-5` for fast tier. |
| Gemini    | Free tier  | Fast    | ★★★    | Generous free tier at `aistudio.google.com/apikey`. |
| Mistral   | $          | Fast    | ★★★★   | EU-hosted (Paris). Great German/French. |
| OpenRouter | $ (pass-through) | Depends on routed model | Depends on routed model | 300+ models behind one key. `vendor/model` id format, e.g. `openai/gpt-4o-mini`. `openrouter.ai` |
| Ollama    | **Free**   | ⚡ Hardware-dependent | ★★–★★★★ | Fully local. Privacy-best. Quality depends on model. |
| MLX       | **Free**   | ⚡⚡ ~1.5–2× faster than Ollama on Apple Silicon | ★★–★★★★ | Fully local, Apple-Silicon-native via Metal. Tippi manages the `mlx_lm.server` process. Auto-starts on launch when set as default. |
| Apple Intelligence | **Free** | ⚡⚡ ~0.5–1.5 s for a dictation cleanup (Mac mini, measured) | ★★ | On-device, macOS 26+, nothing to install. Good at cleanup and emojis, weak at rewriting (made things up in "Defuse"/"Improve"). |

API keys are stored exclusively in the macOS Keychain (account `provider.<name>`, service `com.tippi.app`), not in plaintext anywhere on disk.

---

## Contributing

Bug reports and pull requests are welcome. For significant changes, please open an issue first.

**Building a signed release** (Apple Developer account required) is documented in [`CONTRIBUTING.md`](CONTRIBUTING.md).

---

## Architecture (short version)

- **Swift 5.10 / SwiftUI / AppKit bridges**, native macOS app with three Swift packages: [Sparkle](https://github.com/sparkle-project/Sparkle) (updates), [GRDB](https://github.com/groue/GRDB.swift) (the opt-in encrypted History) and [FluidAudio](https://github.com/FluidInference/FluidAudio) (on-device Parakeet dictation)
- **Menu-bar-only** (`LSUIElement = true`), no Dock icon by default, settings + welcome windows shown on demand. While Notes is open Tippi shows a Dock icon; pin it (right-click → Options → Keep in Dock) and a click opens Notes (v2.14)
- **Hardened Runtime, no Sandbox** — required for cross-app text capture
- **Text capture**: Accessibility API first (`AXUIElementCopyAttributeValue` on focused element), Pasteboard ⌘C round-trip as fallback (with snapshot/restore to keep clipboard intact)
- **Hotkey**: `NSEvent.addGlobalMonitorForEvents(matching: .keyDown)` plus a Carbon `RegisterEventHotKey` backup. For self-signed builds, the macOS-native keyboard shortcut binding to the "Trigger Tippi…" menu item is the most reliable path.
- **LLM layer**: a `LLMProvider` protocol with eight implementations (OpenAI, Anthropic, Gemini, Mistral, OpenRouter, Ollama, MLX, Apple Intelligence); `LLMRouter` picks the preferred configured provider with automatic fallthrough. OpenAI-compatible providers (OpenAI, Mistral, OpenRouter) share a single `openAIChatComplete()` / `openAIChatStream()` helper. The MLX provider additionally drives `MLXServerManager`, which spawns and supervises a local `mlx_lm.server` process and resolves the active model ID via `/v1/models`.
- **Voice layer**:
  - `AudioRecorder` — AVAudioEngine-based capture shared by dictation, popup mic and translate
  - `ParakeetTranscriber` — default engine since v1.12.1: Parakeet v3 via FluidAudio (CoreML, Neural Engine), in-process; model downloaded from Hugging Face on first use
  - `WhisperTranscriber` — wraps a statically linked `whisper-cli` binary bundled in the app; runs out-of-process, no dynamic library dependencies
  - `WhisperModelManager` — handles in-app model download, verification, and storage in Application Support
- **Auto-updates**: Sparkle 2 framework; appcast hosted on GitHub Gist, checked at launch and on demand

Full technical handover doc: [`docs/HANDOVER.md`](docs/HANDOVER.md).

---

## Privacy

Tippi is designed so your text never reaches anything except the AI provider you actively configured.

- **No telemetry, ever** — no analytics endpoint, no crash reporter
- **No request history by default**: neither the input nor the output is written to disk unless you turn on the opt-in encrypted local History (AES-GCM, key in your Keychain)
- **Remembered dictation corrections** are off by default. Only the phrases you confirm are saved, in settings on this Mac. The latest dictation excerpt is held in memory for up to five minutes.
- **API keys**: macOS Keychain, accessible only to Tippi (no iCloud sync)
- **Logs**: only crash-level logs to `~/Library/Logs/Tippi/`, content strings redacted
- **App-container excluded from Spotlight indexing**
- **Voice processing fully local** — audio goes to Parakeet (in-process) or the bundled `whisper-cli` binary; nothing is sent to any network endpoint. During a recording the audio stays in memory; the WAV file is written when you stop and deleted after recognition (v2.22)
- **Autocomplete (Labs) fully local** — only the current line before the cursor (at most 400 characters, not the lines above) goes to the MLX server Tippi started itself, over `127.0.0.1`; nothing is stored, the log holds only app, lengths and duration
- **Other network requests** carry none of your text or audio: speech models (Parakeet, Whisper) and MLX models are downloaded from `huggingface.co` when you set them up; the MLX installer fetches `uv` and `mlx-lm`; at launch Tippi asks each cloud provider you configured for its model list; the Sparkle update check reads the appcast on GitHub; notes, custom words and custom prompts sync through your iCloud account
- **Currency converter** — when you convert, Tippi fetches the daily rate table from `open.er-api.com` (fixed URL, at most once per hour, cached for the day). Your selected text and the amount never leave your Mac. Rates By [Exchange Rate API](https://www.exchangerate-api.com)
- **Password generator** — generated locally with the system's cryptographic random source; inserted at the cursor via a clipboard copy that stays on this Mac (no Handoff to iPhone/iPad) and is hidden from clipboard managers; it remains available for 60 seconds (for “repeat password” fields), then your previous clipboard comes back. Never logged, never in history
- **Gnotchi (notch app)** — when the real, Developer-ID-signed Gnotchi runs, Tippi tells it *that* you are dictating (state and voice level, a local system notification without any text). With live text on, the recognised text goes only over a local socket to the verified Gnotchi process, never over the network and never into a log.
- **Desk gadget** — off by default. When on, Tippi sends only the state word (`hoert`, `denkt`, `fertig`, `ruhe`) to the gadget in your home network, signed with a key from the keychain. Never text, audio or app names.
- **Stream Deck** — off by default; when off, no socket exists. When on, Tippi only accepts a fixed list of commands from its own Developer-ID-signed plugin, and only when Elgato's Stream Deck app started it (checked before the first byte). Only state, mic level and prompt names go back to Stream Deck — never selected text, dictation or results. Design: `docs/SECURE-DESIGN-stream-deck.md`.

Provider-specific privacy varies — review each provider's data policy if you handle sensitive content. **Ollama**, **MLX** and **Apple Intelligence** run entirely locally for the strictest privacy posture — no text ever leaves your Mac.

---

## Roadmap

| Version | Status | Highlights |
|---------|--------|------------|
| v2.24.0 | ✅ Done | **Idle CPU fix + provider cleanup** — the confirmation toast's checkmark kept bouncing invisibly after every dictation (~20 % CPU, measured 0–1 % before / 20–27 % after); it now bounces once and the toast releases its content. Claude Haiku 5.5 selectable with low effort and thinking off (Haiku 4.5 stays default after a 4-dictation comparison). Kimi, Scaleway, Groq and Nebius removed (most of their presets had been retired by the providers) — 7 providers |
| v2.24.1 | ✅ Done | **Gemini 3.8 Flash** — Google retired Gemini 3.7 Flash on 08.10. and silently routes it to 3.8; the pinned Gemini preset is now 3.8 Flash and saved 3.7 selections migrate on launch (benchmark 20/20) |
| v2.25.0 | ✅ Done | **Screen OCR: faster start, clear start signal, new overlay** — `SCShareableContent` enumerated every window on each keypress and displays were captured one after another; displays are now cached (invalidated on screen changes, fresh retry on failure) and captured in parallel. Overlay rebuilt on CALayers (the full-screen still was redrawn on every mouse move), 38 % dim with a 0.12 s fade-in, crosshair set immediately, glass hint capsule, white frame with corner marks, dimensions as a glass capsule. Timing logged as `notice` (category `screen-ocr`): 0.3–0.5 s to a usable selection with two monitors; no baseline for the old version |
| v2.26.0 | ✅ Done | **Mid-word autocomplete (word healing)** — the chat request ignored a half-typed word (0/40 mid-word); now the model gets the sentence up to that word as the start of its answer and `logit_bias` only allows tokens that begin with the typed letters (vocabulary from the model’s `tokenizer.json`, sorted index: 0.006 ms per lookup instead of 58 ms). 20–22/40 mid-word, 0.6–1 s. Works around an mlx-lm 0.31.3/0.32.0 hang (request = previous request + generated token) by generating 2 tokens per step. Faster re-request (0.2 s) after a mismatching letter |
| v2.26.1 | ✅ Done | **Autocomplete polish** — at a word start the model gets the sentence as the start of its answer and only suggestions that begin a new word are shown (4 instead of 2 first-word hits on 40 cut points; 15 of 40 still get no suggestion); custom words join the prompt only after 3 typed letters (“re” pulled in “Rentrak-Nummer”); a length-cut answer drops its last word, because accepting the whole of it hung mlx-lm (measured). Head-to-head with Cotypist (free tier, same model size): Cotypist 6/20 word start, 15/20 mid-word; Tippi 2/20, 9/20 |
| v2.27.0 | ✅ Done | **In-process autocomplete + alternatives** — `AutocompleteEngine` (actor, mlx-swift-lm 3.32.3) loads Gemma 4 from the Hugging Face cache, runs word healing, candidates and continuation in one pass on one KV cache (E4B 0.32 s in a spike vs. 0.77 s via mlx_lm.server; 0.51 s median in the app); off by default, falls back to the server. ↓ shows three alternatives from the first healing step’s top logprobs, 1–3 picks. E4B preset. Head-to-head in TextEdit: Tippi 3/20 · 13/20 vs. Cotypist 6/20 · 15/20. Prompt variants and whole-word ranking measured — no meaningful gain |
| v2.27.1 | ✅ Done | **Apple-style suggestion** — the autocomplete suggestion is plain grey text with a small key cap (no glass capsule, readable on light and dark documents); TextEdit placement fixed (the zero-length caret rect is one line too high, the character before the cursor wins on the same line); ⇧⌘3/4/5 keep the suggestion visible for screenshots |
| v2.28.0 | ✅ Done | **Capitalized + underscores, refine echo guard** — new quick action A_B (`All_Of_This`, first letters only, umlauts transliterated); Refine no longer offers the instruction itself as a result (Gemma 4 E2B answered “cooler” with “Cooler”, 3/3): one-word wishes are framed as “how the text should change”, and an echo becomes an error instead of a suggestion. 729 tests |
| v2.29.0 | ✅ Done | **Pause + lowercase-hyphens** — pause the automatic features (popup, autocomplete, snippets) from the menu bar or with ⌃⌥⌘P, timed or until resumed; quick action `a-b` (`bob-trevino-likes-it`). |
| v2.30.0 | ✅ Done | **Dictation in the notch** — with Gnotchi running, the notch shows recording, transcribing and (with live text) the last two lines; Tippi’s pill stays hidden. |
| v2.31.0 | ✅ Done | **Sort notes** — by modified, created or name; the creation date lives in a hidden file shared with TippAI. |
| v2.32.0 | ✅ Done | **Dictation modes** — extra key with the dictation trigger picks Improve, Defuse, Add emojis or your own prompt; local MLX warmed while you speak (20 s → <1 s), dictation fits the text at the cursor, Apple Intelligence as provider, Parakeet Ultra selectable. |
| v2.32.1 | ✅ Done | **Haiku 5.5 as the Anthropic default** — cleanup prompt names German filler "also"/"genau"; new `scripts/diktat-pruefstand.py` checks dictation cleanup (Haiku 5.5 18/18, Haiku 4.5 17/18) |
| v2.34.0 | ✅ Done | **Quick notes in the menu bar** — up to three notes as tabs behind the Tippi icon; permission hints use the macOS 27 name |
| v2.40.0 | ✅ Done | **One look** — the popup and six floating surfaces use the app family design; keys unchanged |
| v2.40.1 | ✅ Done | **Safer notes sync** — a note renamed on two Macs keeps both versions; autocomplete no longer queues stale requests |
| v2.40.2 | ✅ Done | **Hardening** — local MLX runs with a fixed environment; a hung app no longer freezes typing for seconds |
| v2.50.0 | ✅ Done | **Snippet Search** (⌥⌘B): search your snippets by name, trigger or text from any app; “more formal” / “more casual” rewrite one first, shown before inserting. Snippets get a name, imported ones too; triggers need two characters |
| v2.58.0 | ✅ Done | History records how each dictation started (time to first sound, leading silence, microphone; JSON field `capture`, no spoken text) to track down missing first words |
| v2.58.1 | ✅ Done | No more “Screen Recording” prompt at Mac startup when the permission is already granted (screen list for Screen Text fetched on first use) |
| v2.58.2 | ✅ Done | macOS 27.3: notice when Tippi may control only selected apps (hotkeys and snippets need the full permission); new name of the permission list |
| v2.57.2 | ✅ Done | Fix: the selection bar appears when you select text in the quick-notes panel |
| v2.57.1 | ✅ Done | Fix: snippets and the “:” suggestion list work in the quick-notes panel under the menu bar icon |
| v2.57.0 | ✅ Done | **Whisper Large v3 Turbo** as a selectable speech model (874 MB, q8, pinned + checksummed); “Use” / “Active” to switch between downloaded Whisper models. Parakeet v3 stays the default |
| v2.56.0 | ✅ Done | **Question marks and colons in dictation** (German, rule before AI cleanup, measured 19/19 questions); every shortcut feature in the menu with its current key |
| v2.55.0 | ✅ Done | **Math in notes**: end a calculation with `=` and Tippi writes the result after it (`12 * 4 =` → `12 * 4 = 48`); German-style numbers, percent, parentheses; lines like `Rent = 1.200` define names later lines of the same note can use. Own small evaluator instead of `NSExpression` |
| v2.54.1 | ✅ Done | **Refine understands remarks**: a wish like “the opening sounds weak” fixes that part instead of being echoed back (Mistral Small) |
| v2.54.0 | ✅ Done | **Install Stream Deck profiles from Tippi**: Settings → General → Stream Deck → Install Profile (MK.2, Stream Deck +, Neo); Translate → ES now Latin American Spanish |
| v2.53.0 | ✅ Done | **Prompt overhaul**: four new prompts (lead with the point, follow up, decline politely, meeting notes), Improve also fixes grammar and removes AI tells, two duplicates merged, MK.2 profile with a Messages page |
| v2.52.1 | ✅ Done | **Stream Deck MK.2 profile**: five topic pages with every plugin function and every built-in prompt, page keys and a key back to your main profile |
| v2.52.0 | ✅ Done | **Notes sidebar folders**: collapsible folder groups, multi-select, drag and drop onto folders |
| v2.51.0 | ✅ Done | **Note folders** shared with TippAI: choose, create and delete folders in the note list, “Move to Folder” on right-click |
| v2.49.0 | ✅ Done | History records every dictation, also the ones that went in unpolished (too short, cleanup off or failed), with the reason instead of a provider |
| v2.48.1 | ✅ Done | Lost snippet imports are detected: the Espanso files are offered for import again, and Settings names them |
| v2.48.0 | ✅ Done | **New app icon and menu bar icon from the app family**, optional sound after inserting a dictation (off by default) |
| v2.47.0 | ✅ Done | **Search in the Notes window** — all words in any order, case and accents ignored, matches in bold |
| v2.46.1 | ✅ Done | **First dictation after a break no longer takes ~15 s** — the local MLX cleanup server stays loaded while dictation cleanup runs on MLX (about 4.4 GB of memory stay in use) |
| v2.46.0 | ✅ Done | **Stream Deck key “Last dictation”** — writes the last dictation at the cursor once more; the plugin only sends the command, never sees the text |
| v2.45.0 | ✅ Done | **Last dictation again** — ⌃⌥⌘V writes your last dictation at the cursor once more; memory only, 30 minutes, never into a password field |
| v2.44.0 | ✅ Done | **Desk gadget** — Tippi’s ESP32 desk gadget shows the dictation state on its face (listening, thinking, done); only the signed state word goes into your home network |
| v2.43.0 | ✅ Done | **Stuck iCloud uploads show** — if a note has been on this Mac only for over a minute, the notes editor footer says “Not in iCloud: n” in orange, same rule as TippAI |
| v2.42.1 | ✅ Done | **No more orphaned local server** — a killed Tippi now stops its MLX server like a normal quit, and a leftover one (also when started through `uvx`) is cleared on launch instead of blocking port 8080 |
| v2.42.0 | ✅ Done | **Reply by voice (Labs)** — say what you want to answer, Tippi reads the message and drafts the reply with its own local model in a preview; pick area, Stream Deck key, reply arrow in the pill |
| v2.41.7 | ✅ Done | **Ollama cut-off answers** — an Ollama answer that stops at the length limit is flagged as cut off like with every other provider, never inserted as if complete |
| v2.41.6 | ✅ Done | **Hotkey recorder ends with Settings** — closing Settings while a shortcut field waits for a key no longer lets the next ⌘ combination in another Tippi window become a global hotkey |
| v2.41.5 | ✅ Done | **Emoji fixes** — emoticons ending in a letter (XD, :D) wait for a space or punctuation, `:name:` shortcodes no longer fire right after a letter or digit, so code like `value(for:key:)` stays intact |
| v2.41.4 | ✅ Done | **Autocomplete after launch** — the local server for suggestions starts again right after Tippi launches; a server stopped by hand stays stopped |
| v2.41.3 | ✅ Done | **Dictation timings in the log** — start, end and polish duration of every dictation readable in Console (category `dictation`), never the dictated text |
| v2.41.2 | ✅ Done | **Local polish stays warm** — the local model is kept awake for the whole recording, so long dictations no longer end with a 0.6–1.6 s slower polish |
| v2.41.1 | ✅ Done | **Stream Deck icons** — one consistent glass look for all plugin keys and dials, dictation states stay obvious |
| v2.41.0 | ✅ Done | **Stream Deck** — own signed plugin: dictation, prompts, tools and switches on keys and dials, profiles for Stream Deck + and Neo; local models unload after 15 min idle |
| v2.39.2 | ✅ Done | **Voice note window on screen** — the quick-notes window is always kept on the visible screen (it opened below the edge on a notched MacBook) and stays open until Esc; dictation goes straight into the open “Inbox” |
| v2.39.1 | ✅ Done | **Voice note window** — the quick-notes window now also appears on the first ⌃⌥⌘N after launch (notes load at startup) |
| v2.39.0 | ✅ Done | **Voice note** — ⌃⌥⌘N: floating quick notes + dictation into the note “Inbox”, transparency slider; clipboard restore marked as transient |
| v2.38.0 | ✅ Done | **File tasks from Porter** — open tasks attached to files in Porter, listed in the Notes window; a click opens the file in Porter |
| v2.37.0 | ✅ Done | **Calmer, livelier controls** — gliding hover shadow and press spring in the selection bar; quick notes tabs as a gliding pill (same look as Porter, TippAI, Gnotchi, Kalli) |
| v2.36.0 | ✅ Done | **Quick notes from other apps** — `tippi://schnellnotiz`; dictation corrections only with a verified text field |
| v2.35.0 | ✅ Done | **Remember dictation corrections** — confirm a phrase after dictation and reuse it on this Mac. Sparkle security update. |
| v2.33.1 | ✅ Done | **Works in Chromium apps** — Helium, Edge and Electron apps hand out their accessibility data only on request; Tippi now asks, and pastes through the Edit menu when ⌘V does not arrive |
| v2.33.0 | ✅ Done | **Paste that arrives** — clipboard fallback waits for the text field and checks the result (Apple Mail), update window shows release notes, "Increase contrast" colors, VoiceOver names for icon buttons |
| v2.28.1 | ✅ Done | **Refine keeps the text's language** — Gemma 4 E4B rewrote German text in English for “cooler” (3/3); Tippi now detects the language (`NLLanguageRecognizer`, confidence ≥ 0.8) and names it in the refine prompt: German stays German (6/6), “in English” still translates. Unsure snippets (“ok”) get no language line. 731 tests |
| v2.23.1 | ✅ Done | **Fixes** — dictating into a note no longer crashes (layout loop in the confirmation toast); the selection action bar only appears after a selection you made yourself and closes on any plain click |
| v2.23.2 | ✅ Done | **Fix** — dictating into a note no longer crashes, second attempt: the recording indicator and toast no longer use a SwiftUI hosting view as the window's content view (layout loop when Tippi itself is active) |
| v2.23.3 | ✅ Done | **Fix** — the selection action bar appears again in Tippi's own Notes window (the text view swallowed the mouse-up the 2.23.1 gesture check waits for) |
| v2.23.0 | ✅ Done | **Lists in notes + line count** — bulleted, checklist and numbered lists in the notes window (buttons at the bottom, Return continues the list, click `[ ]` to check it off; plain text, TippAI shows the same lines as lists); the counter now shows words · characters · lines |
| v2.22.1 | ✅ Done | **Fixes** — no square edge around the recording indicator and toast, the end of the last word stays in the recording (stop waits up to 150 ms for the last audio delivery), dictation / popup mic / translate no longer stop each other's recording, a recording is deleted when you quit, 30-minute cap per recording, live text reliable on the first dictation after launch |
| v2.22.0 | ✅ Done | **Live text while dictating** — the recording window shows what you say about once a second, from the same local Parakeet model that writes the final text; text size Normal / Large / Extra large; recording indicator in six positions; switching microphones mid-dictation (e.g. AirPods) keeps recording; audio stays in memory until you stop |
| v2.21.0 | ✅ Done | **Dictation for emails** — a second dictation hotkey (⌃⌥⌘B) that lays text out like an email (greeting line, one sentence per line, sign-off block, colon after "following"); autocomplete continues instead of answering and no longer glues words; currency converter shows and copies the result; Notes sidebar can be hidden (⌃⌘S) |
| v2.20.1 | ✅ Done | **Popup where you type** — the prompt popup opens at your selection or text cursor instead of at the mouse pointer (multi-display aware); autocomplete sends your custom words only when they fit, so no more stray names in suggestions; neutral name for the Thursday-week snippet option |
| v2.20.0 | ✅ Done | **New app-family design** — "Slate" palette, Plus Jakarta Sans, tinted glass for the selection bar and popups, readable prominent buttons in dark mode. 558 tests |
| v2.19.0 | ✅ Done | **Currency converter, password generator, more quick actions** — select an amount, pick a favorite currency, the conversion is appended (rates by Exchange Rate API; your text never leaves the Mac); 12-character passwords inserted at the cursor, clipboard copy stays on this Mac for 60 s; highlight, bullet list, quotation marks, brackets; two-row selection bar with live character count. 558 tests |
| v2.18.0 | ✅ Done | **Permissions tab, snippets in the “:” list, autocomplete in Obsidian** — one page with every permission and a grant button; own snippets in the suggestion list (shell snippets excluded); caret found in Obsidian/Electron via the text-marker range |
| v2.17.1 | ✅ Done | **Settings visible again** — fixes the blank Settings window introduced in 2.17.0 (a non-compressible hint text above the prompt list pushed the content far above the window edge) |
| v2.17.0 | ✅ Done | **Your prompts, your keys** — edit built-in prompts (reset anytime), reorder all prompts by drag & drop (number keys follow), edit imported snippets, choose both autocomplete accept keys (word / whole suggestion), glass-capsule suggestion popup with key hint, tidier settings |
| v2.16.3 | ✅ Done | **Readable app lists** — the autocomplete exclusion list and dictation auto-return list show app icon and name instead of bundle IDs; add apps from a menu (running apps or “Choose another app…”) instead of typing an ID |
| v2.16.2 | ✅ Done | **Audit follow-up: safer writing and notes** — AI results no longer fall through to the wrong app; offline and iCloud note edits both survive as separate copies; queued saves cannot resurrect deleted notes; a damaged history database no longer crashes Tippi; incomplete AI streams are rejected; Accessibility searches have a time limit; clipboard restoration never overwrites a newer copy. 472 tests. |
| v2.16.1 | ✅ Done | **Code audit, part 2**: dictation cleanup temperature actually reaches the provider (it never did), stale-model warnings work for all OpenAI-compatible providers, notes survive ⌘Q and failed saves, hot key changes apply instantly and reject ⌘C-style combos, API keys removable, a date snippet labelled honestly, Esc cancels screen capture, OCR localized, per-device unmute, left/right modifier keys told apart, scripts fail loudly. 456 tests. |
| v2.16.0 | ✅ Done | **Return after dictation, per app** — opt-in list; in terminals only for text AI cleanup left untouched, always one line. **Full code audit** (each finding checked by two independent reviewers): Notes no longer overwrite edits from your other Mac, custom-prompt sync no longer deletes prompts, no doubled text when the result equals the selection, empty/aborted AI answers never replace your selection, no crash for screen captures across two displays, snippets reset after clicks and ⌘ shortcuts and accept ⌥ characters, dictation in the Notes window lands in the note, dictation hot key works right after downloading a Whisper model, voice input in the popup works with Parakeet. Dead code and 29 unused strings removed. |
| v2.15.0 | ✅ Done | **Autocomplete while typing (Labs, off by default)** — a Cotypist-style suggestion of the rest of the sentence from the local MLX model, grey at the cursor; ⇥ word by word, keep typing to keep it, works in Apple Mail (WebKit text markers). Local only: just the MLX server Tippi started, over `127.0.0.1`, nothing stored; password fields, secure input, password managers and terminals are never read. **Dictation mode survives updates** — tests no longer write to the installed app's real settings, and `make test` now guards that. Custom words at a readable size. |
| v2.14.0 | ✅ Done | **Pronunciation variants, appearance switch, Notes from the Dock** — custom words accept `Tipi → Tippi`: a fixed whole-word swap after transcription (Parakeet + Whisper), before AI cleanup, so it works with cleanup off too; the strict AI rule that never rewrites real words stays. Settings → General → **Appearance (System · Light · Dark)** for the whole app, per Mac. Clicking the pinned Dock icon opens Notes. |
| v2.13.0 | ✅ Done | **GPT-6 Luna as the OpenAI default, with reasoning switched off** — half the price of gpt-5.6-luna; Tippi sends `reasoning_effort: "none"` for GPT-6 Luna and Sol (without it they think at "medium" on every call and OpenAI rejects the temperature with HTTP 400). Claude Opus 5.5 as the Anthropic premium pick. Two OpenRouter ids fixed (`~google/gemini-flash-latest`, `anthropic/claude-haiku-4.5`) with migration for stored picks. SwiftLint as a release gate. |
| v2.12.5 | ✅ Done | **Update window no longer hides behind other apps** — a scheduled check now becomes a gentle reminder (notification + "Update to … ready" in the menu) instead of a window macOS puts behind everything; a click opens it in front. Sparkle documents the behind-other-apps behaviour for background apps, and on macOS 27 even its "immediate focus" case landed at window position 3 (measured). Tippi gets a notification delegate for the first time · **settings sync could recurse without end** when iCloud does not accept writes — re-entrancy guard, reproduced by a test with a deaf store |
| v2.12.4 | ✅ Done | **Selection bar closes when you move on** — the pointer moving well away from the bar *and* the selected text (measured from both together, so the end of a long selected line stays in reach) or switching to another app now closes it at once, instead of waiting out the 5-second timer · **no more flash on a click elsewhere** — the bar re-checks on every mouse-up, and clicks on the menu bar, Dock or a toolbar leave the selection intact, so the bar popped back up. A selection whose bar was dismissed now only brings it back when the mouse goes up on the text itself, i.e. a deliberate re-selection. Apps that report no selection bounds keep the old behaviour · docs: `make build` signs with Apple Development, and `scripts/devid-testbuild.sh` gives a Developer-ID test build that shares the installed release's Accessibility grant |
| v2.12.3 | ✅ Done | **Freeze-first screen capture** — the selection overlay calls `NSApp.activate(ignoringOtherApps:)`, which closes every pop-up, menu and tooltip. Since the capture happened *after* the selection, anything focus-sensitive was already gone; images worked because they don't disappear. The screen is now frozen on keypress and the selection runs on that still, so the pop-up is in the picture regardless. Side benefit: a missing Screen Recording permission now surfaces *before* you drag, not after. 11 tests cover the coordinate flip that was wrong once before (AppKit counts Y from the bottom, a CGImage from the top) — removing the flip fails 5 of them. Trade-off recorded in `docs/SECURE-DESIGN-screen-ocr.md`: one full-screen buffer per display now lives briefly in memory instead of just the crop |
| v2.12.2 | ✅ Done | **Join wrapped lines** (on by default) — recognition returns one entry per *screen line*, which is a property of the layout, not the text, so pasted results broke mid-sentence. Deliberately not a blanket strip of every newline: blank lines, sentence endings, colons, bullets and numbered lists start a new block, everything else becomes flowing text. A hyphen at the end of a line is joined without a space, and an abbreviation like "z. B." does not create a false paragraph. Switch it off for code or tables |
| v2.12.1 | ✅ Done | **Screen OCR captured the wrong region** — the selection rectangle comes from AppKit (origin bottom-left), while `sourceRect` expects CoreGraphics (origin top-left). Without the conversion a vertically mirrored area was captured: select at the top, get the bottom. It never surfaced as an error, only as "no text found", because the mirrored spot is usually empty · **a missing permission looked like missing text** — ScreenCaptureKit does not report a denied Screen Recording permission, it returns a black image. A blank capture is now detected and explained, including the restart that macOS requires |
| v2.12.0 | ✅ Done | **Text from a screen selection** — ⌥⌘2, drag a rectangle over anything that can't be copied and the text lands in the clipboard. Recognition is local (Apple Vision, DE+EN); the captured image never touches disk, there is no history, and the recognised text is never logged. **Ships off** — the Screen Recording permission is permanent once granted, so it is only requested on first use · **the result is not handed off to iPhone or iPad**: macOS syncs the clipboard over Handoff by default, which would have carried a captured password off the device although the feature contains no network code at all. Designed with `rafter-secure-design` before the first line of code |
| v2.11.9 | ✅ Done | **Documentation catch-up** — the in-app Help had fallen five versions behind. Notes now explains cross-Mac syncing and why the note you are typing in is never overwritten; Troubleshooting explains the new menu-bar readout and the notification; MLX explains a stale server holding the port; Voice explains how conservative dictation cleanup is and why. Website, README, ARCHITECTURE and CONTRIBUTING brought to the same state |
| v2.11.8 | ✅ Done | **Selecting text in the Notes window shows the action bar again** — the exception for Notes already existed one layer down and was never reached · **dictation cleanup now samples at 0.1 instead of 0.3** — it had been running at a creative-writing default for the one task whose job is to change as little as possible. Per-task, so rewriting and translating are untouched, and models that reject a custom temperature still get none |
| v2.11.7 | ✅ Done | **"Start server" kept failing whatever model was selected** — the model was never the variable. A server left behind by an earlier crash held the port: it accepted connections and never answered, because it logs every request to a stderr pipe pointing at its dead parent. A second server could not bind, which surfaced as a timeout blaming the download. Tippi now clears a stale MLX server off the port and verifies the port is free by looking again; a *foreign* program holding it is named with its pid instead of being killed · **the MLX messages are localized** — they were English inside a German UI |
| v2.11.6 | ✅ Done | **Emergency fix for 2.11.5** — the new failure notification crashed Tippi at launch, and only when there was a failure to announce: the app started fine while everything was well, and quit before the menubar icon appeared when it was not. A completion handler from the notification system was assumed to run on the main actor when it does not. Verified against the running app, not only the test suite |
| v2.11.5 | ✅ Done | **The menubar says what broke and what to do about it** — it used to say only "Fehler", with the actual cause written into a settings pane nobody had open. A second, clickable row now carries the next step and opens Settings · **a notification announces a failure** instead of waiting to be discovered, once per new problem, silent · **the MLX message stopped blaming the connection for a model that is already on disk** — a fully cached model prints one line and then goes quiet while several GB load, and that silence was read as a stalled download; Tippi now distinguishes whether bytes actually moved · **notes from your other Mac appear on their own** while the window stays open, without ever overwriting the note you are typing in and without treating a not-yet-downloaded file as a deletion |
| v2.11.4 | ✅ Done | **Snippets expand in the Notes window again** — typing `:trigger` there was suppressed along with everything else while a Tippi window was frontmost. That guard exists for the snippet editor in Settings, where a trigger is being *defined* and must not expand itself; it now applies to that window only · **notes written on your other Mac show up when you focus the window** — they were syncing over iCloud the whole time, the list simply never re-read them while it stayed open. It now reloads on window focus, on app activation, and on reopening |
| v2.11.3 | ✅ Done | **A crash nobody had seen, surfaced while merging three copies of the same code** — Tippi remembers which passage to replace when you trigger it. Shorten the text in that note while the AI is still working and the remembered position pointed past the end, which ended the app on the spot; the replacement is now skipped instead · **the emoji suggestion list looks like the rest of the app again** — the transparency fix from 2.9.1 had landed in only one of two identical copies, so it rendered as a flat light slab · **the menu-bar activity indicator lights up during streamed answers**, which is the default path and had never switched it on · internally the three copies of the replacement chain (own Notes window → accessibility → clipboard) became one, so changing where a result goes is one edit instead of three. The same duplication had produced the same bug twice before |
| v2.11.2 | ✅ Done | **Full-codebase audit before the next major version** — eleven findings, all fixed. Custom prompts sync again (a type guard added for the words silently blocked them in 2.11.1) · capture no longer hands the LLM a stale clipboard when an app acknowledges a copy without performing one · holding right Shift while typing no longer opens the microphone · overlapping saves can no longer delete a note from disk · translating inside Notes writes back into Notes instead of the app that was in front · the accessibility walk is time-bounded, so wide trees no longer freeze the menu bar · per-click logging dropped from the persistent system log · both remaining compiler warnings cleared, one of which would have broken the build under Swift 6 |
| v2.11.1 | ✅ Done | **Custom words that predate the sync now actually travel** — uploading only ever fired on a *change*, so a Mac whose words were already there never sent them; they looked synced and reached no one. The first sync of a key now **merges** both Macs' lists instead of letting the one that starts second lose its own, and a value of an unexpected type from iCloud is refused rather than written over the words this Mac still holds · **Tippi checks once more right after an update installs**, so a second release published minutes after the first no longer goes unnoticed |
| v2.11.0 | ✅ Done | **Settings sync across your Macs** — custom words and custom prompts travel over iCloud with nothing to set up. API keys stay in the Keychain (Apple syncs that channel itself), shell-snippet approvals stay device-bound on purpose, and hardware-bound settings like the local model choice and the MLX port stay local — a 6 GB model is not the same choice on a smaller Mac. Simultaneous edits resolve to the newer value rather than the last one written · **Model list says what its error count refers to**, and the text above it no longer names models removed in 2.10.0 |
| v2.10.0 | ✅ Done | **Custom words** — a list of terms that keep the spelling you give them (brands, product and proper names, jargon); enforced wherever they appear, never inserted and never applied to other words · **Import Espanso snippets** into Tippi's own store instead of reading files in place, with per-snippet consent for anything that runs a shell command, bound cryptographically to that exact command · **Local models measured, not guessed** — the MLX presets were measured against real German dictations with Tippi's own cleanup prompt; the list now shows results and real download sizes, and the default changed accordingly · **Settings is a sidebar and resizable** · **Security**: a local-only provider no longer falls through to the cloud when its server is down; shell snippets run with a pinned PATH so approvals authorise a binary and not just a string; the forgeable file-approval path was removed in favour of import; an unreadable snippet file can no longer overwrite itself |
| v2.9.1  | ✅ Done | **Selection bar fixes** — the bar could stay gone for a whole session (only one of three Accessibility consumers was not restarted when the permission arrived) · replacing a selection could **append a second copy** in apps that decline to restore the captured range, and the success check could not tell appending from replacing · a transform that changes nothing appended a copy too, now reports *Nothing to change* · the bar landed in the screen's bottom-left corner in Obsidian and other Electron apps, which answer the bounds query with an all-zero rect · the **underscore button was invisible since it shipped** (`underscore` is not an SF Symbol; the test checked uniqueness, not existence) — case and separator actions now use typographic labels. **New**: split underscores, lowercase + underscores in one click, five-second auto-hide. **Build**: `make build` was unusable and the release pipeline would have shipped an app that could not launch on any other Mac (no embedded provisioning profile since iCloud entitlements arrived in v2.3.0) |
| v2.8.4  | ✅ Done | **Toast pill could still get stuck** even after the v2.7.0 fix — a hard-deadline safety net now force-hides it regardless of whether `NSAnimationContext`'s fade completion handler fired |
| v2.8.3  | ✅ Done | **Fixed Tippi's own AI/formatting tools not working inside its own Notes editor** — the selection popup and ⌥⌘T local actions/prompts now use a direct native path for Notes instead of resolving to the wrong app or appending instead of replacing |
| v2.8.2  | ✅ Done | **Fixed choosing a font in Notes silently doing nothing** — the "Aa" toolbar button now focuses the editor before opening the Font Panel, since `changeFont(_:)` needs the text view to already be first responder |
| v2.8.1  | ✅ Done | **Fixed a note appearing twice** (most visibly in Favorites) — a rename-on-title-change bug could leave the old filename behind on disk; already-affected notes self-heal on next Notes window open |
| v2.8.0  | ✅ Done | **Favorite notes** (star + Favorites section), **menu bar icons + colored status header**, **redesigned Local Quick Actions popup** (colored icon badges per category) |
| v2.7.0  | ✅ Done | Notes polish from real feedback: **export as `.txt`** via a toolbar button, a **stuck-toast fix** (fast second toast could race an earlier one's fade-out), titlebar reverted to a **standard Mac titlebar**, and more **breathing room** around text/counter |
| v2.6.0  | ✅ Done | Notes: file names show the **title** in Finder, **choosable font + size** via the Font Panel, and the window now **appears in ⌘Tab** while open (temporary Dock icon) |
| v2.5.0  | ✅ Done | **Liquid Glass on every window** (Settings, Welcome, Preview, Notes) — one consistent look, not just the floating panels. Plus **AI-generated note titles**: a sparkles button inserts a short title above your text |
| v2.4.1  | ✅ Done | Notes now show up as a visible **`iCloud Drive → Tippi → Notes`** folder in Finder, not just a synced-but-invisible app container |
| v2.4.0  | ✅ Done | **Pin the Notes window** — toolbar toggle keeps it floating above every other app, visible across app switches, Spaces, and full-screen apps instead of getting buried |
| v2.3.1  | ✅ Done | **Fixes**: letter-ending emoticons (`:o`, `:O`, `:p`, `:P`) no longer convert mid-word — was destroying real snippet triggers like `:ot` before they could match; the "Insert Variable" weekday picker now renders month names in German (`LC_TIME=de_DE.UTF-8`) instead of whatever locale the shell inherited |
| v2.3.0  | ✅ Done | **Notes window** (⌥⌘N, remappable) — resizable list + editor, plain `.txt` files synced via iCloud with local fallback, window prefs synced separately via key-value store. Paste always lands as clean text with a "Formatting removed" toast, native spell check, live word/character counter |
| v2.2.0  | ✅ Done | **Dictation on a single key** — double-tap the key to toggle, hold it to record only while held (right Shift by default, any modifier). The key combination stays the default, so no configured hot key changes. A hold that never sees a release stops itself after five minutes. Plus a **running timer** in the recording pill, a **top/bottom position** for it, and **Liquid Glass** on every floating surface on macOS 26+ (unchanged below — deployment target stays macOS 15). Settings now says when Input Monitoring is missing instead of the hot key silently doing nothing |
| v2.1.0  | ✅ Done | **Emoji, three ways** — picker (⌥⌘E) with arrow keys and recents · `:name:` shortcodes in German *and* English (1906 emoji, Emoji 16.0 + CLDR 48.2.1, 135 curated aliases) · live suggestion list from `:e` onwards, Space accepts · text emoticons (`:-)` → 🙂) on their own toggle. Unknown names left untouched; guards keep timestamps, score lines, URLs and code from expanding. Plus **Translate panel fixes**: multi-line input no longer clipped, result scrolls, new Replace button (⌘⏎). With this, Tippi covers what usually needs six separate menu-bar apps |
| v2.0.1  | ✅ Done | **Critical fix**: the v2.0.0 selection action bar could make ⌘C/⌘V/⌘X/Delete/typing/Escape stop working in whatever app you'd selected text in — it was becoming the system's one key window despite having no text field to need one. Never becomes key now; clicks work via `acceptsFirstMouse`, Escape closes it directly |
| v2.0.0  | ✅ Done | **Text Snippets** — Espanso-style live-typing expansion, built in, reads real Espanso match files directly, dynamic date/weekday variables via a no-shell-syntax picker, per-file approval gate. **Auto-popup on text selection** (PopClip-style, configurable position with auto-flip). **Translate Quick Panel**: source/target language pickers + selection pre-fill. **Umlaut transliteration** local action. **Help tab** restructured into searchable categories |
| v1.24.2 | ✅ Done | **Dictation cleanup no longer cold-starts after transcription** — the local MLX server now warms while you're still speaking (same as the speech engine already did) whenever dictation polish resolves to MLX, instead of only auto-starting at launch when MLX is the global default provider |
| v1.24.1 | ✅ Done | **Icon polish** — the copy-toast checkmark and the two success checkmarks in the local-model (MLX) setup sheet now use SF Symbols' `.symbolEffect(.bounce)` instead of appearing static |
| v1.24.0 | ✅ Done | **Update window now actually comes to the front** — in a menu-bar-only app it could open behind a full-screen window and never be seen; now forced forward with `orderFrontRegardless()` once it exists. Plus a **one-click "Switch to <model>"** button on the retired-model warning, with the replacement verified against the live catalogue |
| v1.23.0 | ✅ Done | **Model catalogue audit** — four of nine cloud providers were on stale or deprecated defaults: OpenAI's entire gpt-4o/gpt-5 line is gone (→ gpt-5.6 trio), Groq deprecated both shipped Llama models in June 2026 (→ gpt-oss), two Anthropic presets were a generation behind (→ Sonnet 5 / Opus 5). Gemini moved to the auto-updating `gemini-flash-latest` alias; all dead ids registered for automatic migration |
| v1.22.1 | ✅ Done | **Fixed false "model may be outdated" warnings** — the v1.21.0 check didn't set a page size, so Anthropic's 20-result default hid working models like `claude-haiku-4-5`; now requests the full catalogue, never warns on a partial one, and tolerates alias-vs-pinned-version naming. Plus a new **"Which model for what?"** Help section with concrete recommendations |
| v1.22.0 | ✅ Done | **Language-detection confidence gate** — short inputs like "LG Michael" were detected as Polish and the prompt then ordered the model to stay in that wrong language (and rendered "Stay in ." when nothing was detected); now requires 0.85 confidence with a valid fallback. Plus **few-shot examples** for Shorten/Summarize/Email reply/Make Formal/Humanize, and a `{clipboard}` privacy warning in Help |
| v1.21.1 | ✅ Done | The v1.21.0 launch-time model check now runs at explicit background task priority so it can never contend with a hotkey press right after launch |
| v1.21.0 | ✅ Done | **OpenRouter provider (now 11)** — one key, 300+ models; **proactive model-retirement warning** — Tippi checks each configured provider's live catalogue at launch and flags a stale selection in Settings before a real task fails on it; retirement migration generalized from a Nebius-only table to a shared list that also reaches per-prompt provider overrides |
| v1.20.4 | ✅ Done | **Gemini model IDs updated** — `gemini-2.5-flash`/`gemini-2.5-flash-lite` started returning HTTP 404 ("no longer available to new users") ahead of Google's official Oct 2026 retirement; default and fastest-preset now point to the confirmed `gemini-3.5-flash`/`gemini-3.5-flash-lite` replacements |
| v1.20.3 | ✅ Done | **"Switch provider" right in the result** — the preview footer got a provider picker so a disappointing result can be re-run with a different provider without leaving the window; persists as that prompt's override, same storage as the Settings picker |
| v1.20.2 | ✅ Done | **Per-prompt AI provider override** (Settings → Prompts → Built-in) — pin any built-in prompt to a specific provider/model independent of the global default, for cases where a fast local model is right for most tasks but too small for a specific one (e.g. rewriting a long, fact-dense document); preview now flags a result that comes back identical to the input instead of showing it as a normal success |
| v1.20.1 | ✅ Done | **Sharper dictation cleanup prompt** — language-aware filler removal (DE/EN/ES/FR/JA) instead of a mixed list that stripped meaningful words (English "also"), hesitation-repeat removal, reliable German noun capitalization |
| v1.20.0 | ✅ Done | **Mute system audio while recording** (opt-in, Settings → Voice → System Audio) — mutes/restores your Mac's output around dictation, popup and translate takes, with crash recovery; sharper built-in **Improve** prompt (concrete edits instead of vague guidance) |
| v1.19.0 | ✅ Done | **Menu-bar readiness status** — a colored dot on the icon (green ready / yellow loading / red unreachable) plus a worded status in the menu; MLX now tracks true model *warmth* (not just "server up") with self-heal, and a "What's New" Help section |
| v1.18.1 | ✅ Done | **Maintenance** — full-codebase audit fixes: working history delete/reset, reliable Accessibility-permission check for the global hotkey, correct MLX model targeting, no UI freeze on text capture, no false "Saved", plus clipboard-restore, download-race, prompt-loss, MLX-port-safety and deprecated-API fixes |
| v1.18.0 | ✅ Done | **Faster local default — Qwen 3.5 2B (4-bit)** as the MLX default (~0.6 s warm, most faithful German); real server warm-up before the first request; `enable_thinking=false` fix so thinking models (Qwen 3.x) return usable text |
| v1.17.0 | ✅ Done | **Prompt chains (multi-step pipelines)** — link several prompts behind one hotkey, each step's output feeds the next; live "Step 2/3" progress with a streaming final step, failed steps keep the last good result editable. Built-in "Cleanup → English" chain. Plus stale-Nebius-model-preset 404 fixes + launch migration, and a "Custom…" model-picker snap-shut fix |
| v1.16.0 | ✅ Done | **Ambient prompt filtering** — prompt list narrows live while typing, from both input paths (instruction field on selected text via bridge callback; direct type at the popup without selection). Match count in header, `⌫` shrinks query, `⎋` two-stage clear-then-close, digit shortcuts 1–9 preserved |
| v1.15.0 | ✅ Done | **Translate Quick Panel** (⌥⌘L) — Spotlight-style window with auto German ⇄ Spanish, local voice input, spoken output, live light/dark |
| v1.14.x | ✅ Done | Kimi (Moonshot) + Nebius (EU) providers — now 10 providers (8 cloud BYOK + 2 local) |
| v1.13.x | ✅ Done | Provider name shown live in the dictation indicator; menubar icon pulses while any LLM request is in flight |
| v1.12.x | ✅ Done | Type **or** speak a free-form instruction; streaming preview; iterative refine; preview keyboard shortcuts; optional provider fallback; smarter default provider; provider de-dup + truncation guards + ~22 review fixes (v1.12.0); Parakeet v3 as the default speech engine (v1.12.1) |
| v1.11.x | ✅ Done | Parakeet v3 speech engine, beta (v1.11.0); paste in non-AppKit apps via non-activating panels + universal prompt role-boundary (v1.11.1) |
| v1.10.x | ✅ Done | Defuse + Add-Emojis modes from Blitztext-App (v1.10.0); HotkeyRecorder TabView-race fix + Carbon-trigger persistence fix (v1.10.1); atomic `isHandlingTrigger`-flag against triple-trigger race that caused 2–5 s UI freeze (v1.10.2); 16-fix review hardening + faster Whisper (v1.10.3) |
| v1.9    | ✅ Done | Encrypted local **History** (opt-in, GRDB + CryptoKit AES-GCM field encryption, Keychain-backed 256-bit key, JSON/CSV export) — pivot away from SQLCipher |
| v1.8.x  | ✅ Done | Settings polish + multi-provider quality-of-life fixes |
| v1.7.x  | ✅ Done | Provider routing improvements, completion result metadata (`providerID`/`model`) |
| v1.6    | ✅ Done | Voice mode refinements + dictation hotkey stabilisation |
| v1.5.x  | ✅ Done | In-app MLX installer (one-click `uv` + `mlx_lm.server` from Settings); broader built-in prompt catalogue |
| v1.4.x  | ✅ Done | MLX provider — local `mlx_lm.server`, ~1.5–2× faster than Ollama on Apple Silicon; auto-start + temperature tuning; Help/About drift check |
| v1.3    | ✅ Done | New built-in prompts (Formal, Casual, Simplify, Summarize, Adapt for App); Import/Export custom prompts as `.tippipack` |
| v1.2    | ✅ Done | Prompt variables — `{clipboard}`, `{app_name}`, `{language}`, `{selected_text}` |
| v1.1.x  | ✅ Done | Voice Input, Voice Instruction, in-app Whisper download, Sparkle 2 auto-updates, brand refresh (mascot icon, `#3070F0` accent, `#020B1D` navy, adaptive dark/light bg) |
| v1.0.x  | ✅ Done | System-wide hotkey, popup, preview, 5 providers, custom prompts, autostart |
| v3.0+   | Planned | Cross-platform (Windows port, likely Rust/Tauri) — unscheduled |

Full version history → [CHANGELOG.md](CHANGELOG.md) (single source of truth).

---

## Support

Tippi is free and open source. If you want to give something back, you can buy Tippi a coffee at [buymeacoffee.com/tippiapp](https://buymeacoffee.com/tippiapp).

## License

MIT — see [LICENSE](LICENSE).

## Credits

Built with Swift + SwiftUI + AppKit. AI provider APIs by OpenAI, Anthropic, Google, Mistral, the [Ollama](https://ollama.com) project, and [Apple's MLX](https://github.com/ml-explore/mlx-lm) framework via `mlx_lm.server`. Voice transcription via [whisper.cpp](https://github.com/ggerganov/whisper.cpp). Auto-updates via [Sparkle 2](https://sparkle-project.org). Tippi mascot and brand assets by Michael Wlr.

© 2026 Michael Wlr — MIT License
