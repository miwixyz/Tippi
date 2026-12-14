# Tippi — Architecture Document

**Version:** 1.0-draft
**Datum:** 2026-05-12
**Begleitdokument zu:** PRD.md

---

## 1. Tech-Stack

| Schicht | Technologie | Begründung |
|---------|-------------|------------|
| Sprache | **Swift 5.10+** | Native, Apple-First, beste Performance |
| UI | **SwiftUI** (mit AppKit-Bridges) | Modern, Apple HIG, Dark Mode out-of-box |
| Min OS | **macOS 15 Sequoia** | SwiftUI-Maturity, neueste AppKit-APIs |
| Arch | **Apple Silicon only** | arm64 single-arch, schlankes Binary |
| Build | **Xcode 16+** | Standard Apple Toolchain |
| Tests | **Swift Testing** (neues Framework) + XCTest für UI | Apple-empfohlen |
| Distribution | **DMG + Developer ID + Notarization** | Außerhalb App Store, volle Permissions |

**Bewusst nicht verwendet:**
- ❌ Catalyst / Mac Catalyst (iPad-Origin, schlechtere Mac-UX)
- ❌ Electron / Tauri (System-Integration nicht tief genug)
- ❌ Storyboards (SwiftUI-First)
- ❌ Drittabhängigkeiten außer dem absoluten Minimum

---

## 2. Modul-Struktur

Stand v2.57.2. Nur die tragenden Dateien — die vollständige Liste liefert
`find Tippi -name '*.swift' -not -path '*/Helpers/whisper.cpp/*'`.

```
Tippi/
├── App/
│   ├── TippiApp.swift              # @main, NSApplication-Setup
│   ├── AppDelegate.swift           # Lifecycle, MenuBar, Hotkey-Verdrahtung (7 Hotkeys + Sicherheits-Hotkey)
│   ├── AppDelegate+MenuShortcuts.swift # 2.56 — Menüeinträge für jede Funktion mit Kurzbefehl, zeigt die eingestellte Taste
│   ├── AppDelegate+SnippetSearch.swift # Bausteinsuche: Kürzel ⌥⌘B (id 12, Konfliktprüfung) + Menüeintrag
│   └── AppDelegate+StreamDeck.swift # 2.41 — Stream-Deck-Befehle auf dieselben Wege wie Kürzel/Menü, Zustand fürs Plugin
├── Core/
│   ├── HotkeyManager.swift         # Carbon-Hotkey + CGEventTap (nur .listenOnly)
│   ├── TextCapture.swift           # Accessibility + Pasteboard-Fallback
│   ├── BildKopie.swift             # 2.33 — nur Debug: erkennt die Bild-Testkopie (`dev.mwlr.tippi.bild`), schaltet Hotkeys, Diktat, iCloud, Sparkle ab
│   ├── TippiURLCommand.swift       # URL-Schema `tippi://`: Allowlist, nur `tippi://schnellnotiz` → Panel
│   │                               #   (rein + getestet, docs/SECURE-DESIGN-url-schema.md)
│   ├── InputAnchor.swift           # rein + unit-getestet: Prompt-Pop-up an Auswahlende/Cursor,
│   │                               #   Maus nur als Rückfall; unter dem Anker, sonst darüber, pro Bildschirm
│   ├── ScreenTextCapture.swift     # v2.12 — ScreenCaptureKit + Vision-OCR, nur RAM
│   │                                 # v2.12.3 — freeze-first: erst alle Schirme
│   │                                 # aufnehmen, dann auswählen (Pop-Ups!)
│   ├── ScreenOCRSettings.swift     # v2.12 — Hotkey + Voreinstellungen (ab Werk AUS)
│   ├── RecognizedTextJoiner.swift  # v2.12.2 — OCR-Zeilen zu Absätzen, Layout vs. Bedeutung
│   ├── TextInsertion.swift         # Replace / Append / Copy / Clipboard-Paste
│   ├── ChromiumAccessibility.swift # 2.33.1 — Chromium-/Electron-Apps: Bedienungshilfen-Baum selbst anfordern (Messpunkt „ax wake“)
│   ├── TextInsertion+PasteCheck.swift # Clipboard-Paste: auf Feld warten, Ankunft prüfen (Messpunkt „paste check“)
│   ├── InsertionFitter.swift       # 2.32 — Diktat passend zum Text am Cursor (Leerzeichen, Groß/Klein,
│   │                               #   Punkt), feste Regeln nach Blitztext (MIT), rein + getestet
│   ├── FocusedFieldReader.swift    # 2.32 — Text vor/hinter dem Cursor + Feld-Fingerabdruck über die
│   │                               #   Bedienungshilfen, nie aus Passwortfeldern, 0,25 s je Element
│   ├── FieldFingerprint.swift      # 2.32 — „dasselbe Feld?“: Rolle + Position relativ zum Fenster, 8 pt
│   ├── DictationController+Insertion.swift # 2.32 — letzter Schritt des Diktats: Fokus-Schutz, Einfügen
│   ├── DictationSound.swift        # unveröffentlicht — „Ton nach dem Einfügen“ (tippi.caf), ab Werk aus
│   │                               #   mit InsertionFitter, Messpunkt `insert-fit`
│   ├── DictationAutoReturn.swift   # v2.16 — Enter nach dem Diktat, pro App. In Terminals /
│   │                               #   Code-Editoren nur bei von der KI unverändertem Text
│   ├── DictationPunctuation.swift  # 2.56 — „?“ bei gebauten Fragen, „:“ nach Ankündigungen; nur Deutsch, vor der Glättung
│   ├── DictationLayout.swift       # 2.21 — „Absätze und Satzzeichen" im Diktat, rein regelbasiert
│   │                               #   (Anrede, Satz je Zeile, Gruß, Doppelpunkt; NLTokenizer) + Weiche
│   │                               #   `layoutWanted` (nie in Terminals/Enter-Apps), rein + getestet
│   ├── MailDictation.swift         # 2.21 — Hotkey „Diktat für Mails" (⌃⌥⌘B, id 7): Einstellungen,
│   │                               #   Konfliktprüfung gegen alle Tippi-Kürzel
│   ├── DictationModes.swift        # Diktat-Modi: Tap-or-Hold-Taste + ⇧/⌃/⌘/andere ⌥ → Prompt. Plätze,
│   │                               #   Belegung (JSON, versioniert), Zusatztaste aus CGEventFlags (rein)
│   ├── DictationController+Modes.swift # Ablauf eines Modus: Prompt nach der Erkennung, 30-s-Deckel,
│   │                               #   Rohtext-Rückfall, MLX-Vorwärmen mit dem Prompt des Modus
│   ├── DictationController+KeepWarm.swift # 2.41.2 — MLX während der Aufnahme alle 2 s wecken,
│   │                               #   Stopp bei Aufnahmeende oder gescheitertem Weckruf
│   ├── DictationController+Unpolished.swift # 2.49 — Diktate ohne Glättung in den Verlauf (Grund statt Anbieter)
│   ├── DictationController+Reply.swift # 2.42 — Absicht für „Antwort per Sprache“ (eigene Taste oder Vorwort)
│   ├── ReplyByVoice.swift          # 2.42 — Einstellungen + reine Logik: Vorwort, Prompt, Kontext kürzen/entschärfen,
│   │                               #   Sprache, Gruß, Sperrliste (Design docs/SECURE-DESIGN-antwort.md)
│   ├── ReplyContextReader.swift    # 2.42 — Kontext: Markierung, sonst Fenstertext über Bedienungshilfen
│   │                               #   (0,5 s / 4.000 Knoten / Tiefe 80, WhatsApp-Spaltenfilter, Log nur Zahlen)
│   ├── ReplyCoordinator.swift      # 2.42 — Ablauf: nur eigener MLX-Server, Vorschau, „Bereich wählen“, Einfügen
│   ├── ReplacementTarget.swift     # DIE eine Stelle, die entscheidet, wohin ein
│   │                               #   Ergebnis geschrieben wird (Notizfenster /
│   │                               #   Accessibility / blind) + ReplacementWriter.
│   │                               #   Vorher 3 Kopien in AppDelegate → 2× derselbe Bug
│   ├── KeychainStore.swift         # API-Keys
│   ├── SyncedPreferences.swift     # v2.11 — Allow-List, die per iCloud über Macs wandert
│   ├── PromptLibrary.swift         # Änderungen an eingebauten Prompts + EINE Reihenfolge über
│   │                               #   eingebaute und eigene (beides per iCloud); DemoPrompt.all nutzt sie
│   ├── CustomWordVariants.swift    # „Tipi → Tippi“ in Eigene Wörter: deterministische Ersetzung
│   ├── DictationCorrections.swift  # Optional: bestätigte lokale Wortgruppen und flüchtiges letztes Diktat
│   ├── TextInsertion+DictationCorrection.swift # Direkter Schreibversuch ins bestätigte ungeschützte AX-Textfeld
│   │                               #   direkt nach der Erkennung (SpeechTranscriber), vor der KI
│   ├── AppearanceSettings.swift    # System/Hell/Dunkel → NSApp.appearance + die drei Panels
│   ├── TippiStatusMonitor.swift    # Ampel für die Menüleiste. `Status.error` traegt seit
│   │                               #   v2.11.5 Ursache UND Handlungsanweisung, nicht nur „Fehler"
│   ├── ProblemNotifier.swift       # v2.11.5 — meldet Ausfaelle ungefragt, einmal pro neuem
│   │                               #   Problem (der Monitor rechnet alle 3 s neu)
│   ├── PermissionsManager.swift    # Accessibility, Input Monitoring, Mikrofon, Bildschirmaufnahme, Mitteilungen
│   ├── AccessibilityListName.swift # v2.34 — Name der Freigabe-Liste je macOS-Version (ab 27 „Gerätesteuerung und Datenzugriff“), Platzhalter in allen Texten
│   ├── LocalTextAction.swift       # Lokale Aktionen ohne KI (Case, Umlaute, …)
│   ├── LocalModelIdleUnloader.swift # 2026-11-17 — lokale Modelle nach 15 Min ohne Nutzung entladen
│   │                               #   (Rechenwerk + eigener MLX-Server), ein schlafender Task, kein Takt;
│   │                               #   Einstellung `mlx.unloadWhenIdle.v1`, ab Werk an; Entscheidung rein + getestet
│   ├── TippiPause.swift            # Pause (v2.29): Endzeitpunkt; Popup, Autocomplete, Snippets fragen ihn ab
│   ├── GnotchiBridge.swift         # 2.30 — Aufnahmezustand an Gnotchi (distnoted, nie Text), Signaturprüfung über PID
│   ├── GnotchiLiveText.swift       # 2.30 — Live-Text an Gnotchi über Unix-Socket, Audit-Token-Prüfung vor dem ersten Byte
│   ├── NoteListEditing.swift       # Listen in Notizen: Erkennen, Fortsetzen, Umschalten, Abhaken (reine Textlogik)
│   ├── CurrencyConversion.swift    # v2.19 — Betragserkennung, Kurse open.er-api.com (Cache, Drossel)
│   ├── PasswordGenerator.swift     # v2.19 — 12 Zeichen, SystemRandomNumberGenerator
│   ├── Snippets/                   # v2.0 — systemweite Tipp-Expansion
│   │   ├── SnippetKeystrokeMonitor.swift   # DER Keystroke-Watcher (auch für Emoji)
│   │   ├── SnippetMatcher.swift            # reine Trigger-Logik, unit-getestet
│   │   ├── SnippetStore.swift              # App-Snippets + Espanso-Dateien + Freigabe-Gate
│   │   ├── SnippetVariableResolver.swift   # date/shell-Vars, 5s-Hard-Timeout
│   │   ├── SnippetApproval.swift           # v2.9.1 — HMAC-Freigabe für Shell-Snippets
│   │   │                                   #   (Schlüssel im Keychain, fail-closed).
│   │   │                                   #   Gebaut, noch NICHT verdrahtet — siehe
│   │   │                                   #   docs/SECURE-DESIGN-espanso-import.md
│   │   ├── SnippetSearch.swift             # Bausteinsuche ⌥⌘B: Ranking (rein, getestet) + Einstellungen
│   │   ├── SnippetRewriter.swift           # „förmlicher“/„lockerer“: eingebaute Prompts, 30-s-Deckel
│   │   └── SnippetTextInjector.swift       # Backspaces + Einfügen (Ziel-App wählbar)
│   ├── Emoji/                      # v2.1
│   │   ├── EmojiDatabase.swift             # Laden, Alias-Map, EmojiSearch (rein)
│   │   ├── EmojiInlineMatcher.swift        # `:name:`-Erkennung, rein + unit-getestet
│   │   ├── InlineSuggestion.swift          # Eintrag der „:“-Liste: Emoji oder eigenes Snippet (v2.18)
│   │   └── EmojiSettings.swift             # Hotkey, Toggles, Recents
│   ├── Autocomplete/               # Labs — Autovervollständigung beim Tippen (ab Werk AUS)
│   │   ├── AutocompleteAlternatives.swift  # ↓ zeigt 3 Wörter, 1–3 wählt (rein, getestet); nur mitten im Wort
│   │   ├── AutocompleteController+AX.swift # Bedienungshilfen-Lesehilfen (aus dem Controller ausgelagert)
│   │   ├── AutocompleteController+Alternatives.swift # Verdrahtung der Alternativen
│   │   ├── AutocompleteController.swift    # aktiver CGEvent-Tap (nur wenn an; schluckt NUR die zwei
│   │   │                                   #   Übernahme-Tasten bei sichtbarem Vorschlag), 350-ms-Pause,
│   │   │                                   #   AX-Kontext, Anfrage an Tippis EIGENEN MLX-Server, Overlay
│   │   ├── AutocompleteLogic.swift         # rein + unit-getestet: Kontext-Schnitt, Ausschluss,
│   │   │                                   #   Übernahme-Tasten (erlaubt? welche Aktion?), Bereinigung
│   │   │                                   #   samt Wiederholungsfilter (Antwort statt Fortsetzung),
│   │   │                                   #   Loopback-Anfrage
│   │   ├── AutocompleteGeometry.swift      # rein + getestet: Platzierung am Cursor (Plausibilität, Zeile
│   │   │                                   #   aus dem Zeichen davor bei TextEdit), Schriftgröße
│   │   ├── AutocompleteEngine.swift        # Labs: Rechenwerk im Prozess (MLX Swift), Laden aus dem HF-Cache,
│   │   │                                   #   Wortheilung + Kandidaten + Fortsetzung in einem Durchgang
│   │   ├── AutocompleteSettings.swift      # an/aus, Ausschlussliste, Übernahme-Tasten (beim Lesen
│   │   │                                   #   geprüft), Tastenhinweis; `store` für Tests
│   │   └── AutocompleteWordHealing.swift   # mitten im Wort (Gemma 4): Satz bis vor das Wort als
│   │                                       #   Antwortbeginn, nächstes Wortstück per `logit_bias`;
│   │                                       #   Wortstücke aus `tokenizer.json` (sortierter Index),
│   │                                       #   `/v1/completions`, Umgehung mlx-lm-Hänger (2 Stücke/Schritt)
│   │                                       #   Design: docs/SECURE-DESIGN-autocomplete.md
│   ├── SelectionPopup/             # v2.0 — PopClip-artige Leiste an der Auswahl
│   ├── LastDictation.swift         # 2.45 — letztes Diktat nur im Arbeitsspeicher (30 Min.), Kürzel ⌃⌥⌘V.
│   │                               #   Entwurf: docs/SECURE-DESIGN-letztes-diktat.md
│   ├── DeskDevice.swift            # 2.44 — Schreibtischgerät: Diktat-Zustand signiert (HMAC) an tippi.local,
│   │                               #   nur IPv4, ab Werk aus. Entwurf: tippi-firmware SICHERHEIT.md „Entwurf 0.9“
│   └── Notes/                      # v2.3 — Notizen mit iCloud-Sync
│       ├── Note.swift                      # Model, nicht Codable (1 .txt-Datei/Notiz)
│       ├── NotesStore.swift                # iCloud-Container + lokaler Fallback, NSFileCoordinator
│       │                                   #   `merge` ist rein + getestet: aktualisiert, loescht NIE
│       ├── NotesStore+Duplicates.swift     # v2.40.1 — loadAllNotes + Konfliktkopien: gleiche UUID, anderer Text
│       │                                   #   wird eigene Notiz (Kennung aus UUID+Text), nie geloescht
│       ├── NotesUploadState.swift          # v2.43.0 — zählt Notizen, die iCloud > 60 s nicht hochgeladen hat (Editor-Fußzeile)
│       ├── NoteCreationIndex.swift         # v2.31 — Erstellungsdatum je Notiz (.notes-created.json, mit TippAI geteilt) + NoteSortOrder
│       ├── NoteFolderStore.swift           # 2.51 — Ordner (.tippai-folders.json, mit TippAI geteilt), koordiniertes Lesen+Schreiben
│       ├── NotesLiveSync.swift             # v2.11.6 — NSMetadataQuery auf den Notes-Ordner.
│       │                                   #   Meldet NUR Neues/Geaendertes. Abwesenheit einer Datei
│       │                                   #   heisst im Ubiquity-Container auch „noch nicht geladen"
│       ├── InboxNote.swift                 # 2.39 — Sprachnotiz ⌃⌥⌘N: hängt Diktate an „Eingang“ an
│       ├── NoteMath.swift                  # 2.55 — Rechnen in Notizen: `12 * 4 =` → Ergebnis, Namen aus früheren Zeilen; eigener Rechner statt NSExpression
│       ├── NoteSearch.swift                # 2.47 — Volltextsuche: alle Wörter, Akzente egal, Ausschnitt + Fettdruck
│       ├── PorterFileTasks.swift           # 2.38 — Datei-Aufgaben: liest Porters iCloud-Liste
│       │                                   #   `Porter/Notizen.json` NUR (nie schreiben), Klick → Porter/Finder.
│       │                                   #   Design: docs/SECURE-DESIGN-datei-aufgaben.md
│       └── NotesSettings.swift             # Hotkey Enable/Combo (Muster von TranslateSettings),
│                                           #   Seitenleiste ein/aus (⌃⌘S, lokal); `store` für Tests
├── Deck/                           # 2.41 — Stream Deck, docs/SECURE-DESIGN-stream-deck.md
│   ├── DeckWire.swift              # Nachrichtenformat, Allowlist, Rahmen – dieselbe Datei im Plugin TippiDeck
│   ├── DeckSocketServer.swift      # deck.sock: Peer (eigenes Plugin) + Eltern (Elgato) vor dem ersten Byte
│   └── StreamDeckLink.swift        # Einstellung (ab Werk aus), Zustand senden, „Plugin installieren“
├── Debug/                          # 2.33 — nur Debug-Build (`#if DEBUG`), Befehlskanal der Bild-Testkopie, docs/SECURE-DESIGN-befehlskanal.md
│   ├── DebugSocketServer.swift     # Unix-Socket debug.sock, nur für das Developer-ID-signierte tippictl
│   ├── DebugCommand.swift          # Befehle status · snapshot <reiter> · appearance
│   ├── SelfTest.swift              # v2.39 — Selbsttest der Bild-Testkopie (`tippictl selftest`)
│   ├── DebugSurfaces.swift         # v2.40 — Demo-Fenster schwebender Oberflächen mit festen Inhalten (Bilder, B5)
│   └── DebugBridge.swift           # führt die Befehle in der App aus (je ein Einstellungs-Reiter)
├── LLM/                            # 8 Provider + Router
│   ├── LLMProvider.swift           # Protocol + OpenAICompatibleProvider-Extension
│   ├── LLMRouter.swift             # Registry, Routing, Fallback
│   ├── ProviderModelPresets.swift  # kuratierte Modell-Listen + retiredModels-Migration
│   ├── ModelAvailabilityChecker.swift  # Live-Katalog-Abgleich beim Start
│   ├── AppleIntelligenceModel.swift  # Apples Modell auf dem Gerät (FoundationModels, ab macOS 26):
│   │                               #   Verfügbarkeit, Anfrage, Fehler → Klartext; ohne andere Tippi-Typen,
│   │                               #   damit scripts/apple-intelligence-messung/ genau diese Datei misst
│   ├── AppleIntelligenceProvider.swift # 2.32 — Anbieter `apple` (ein Preset „System“), nicht verfügbar
│   │                               #   = wie ein nicht laufender lokaler Server
│   ├── MLXChildEnvironment.swift   # Audit 2026-11-17 — feste Umgebung für mlx_lm.server/uvx/brew/uv
│   │                               #   (kein PYTHON*/DYLD_*: Kindprozesse erben Tippis Rechte)
│   ├── ProviderSession.swift       # Audit 2026-11-17 — Session der Cloud-Anbieter: keine Redirects,
│   │                               #   ephemer, Antwort ≤ 8 MB
│   ├── MLXServerOwnership.swift    # Audit 2026-11-17 — nur eigene MLX-Server: fremder Server auf dem Port
│   │                               #   wird abgelehnt, Rest eines früheren Tippi-Laufs (Eltern 1/eigene PID +
│   │                               #   unser Befehl) ersetzt; reine Entscheidungen, getestet
│   └── {OpenAI,Anthropic,Gemini,Mistral,OpenRouter,Ollama,MLX,AppleIntelligence}Provider.swift
├── UI/
│   ├── FamilyTheme.swift           # v2.20 — Design der App-Familie (Kopie der Vault-Vorlage):
│   │                               #   Akzent, accentFill, glassTint, Plus Jakarta Sans, Schrift-Registrierung
│   ├── FloatingSurface.swift       # v2.40 — gemeinsame Oberfläche schwebender Elemente: feste Karte (Popup, Emoji, Übersetzen),
│   │                               #   getöntes Glas für Pille und Leiste (Toast, Aufnahme-Anzeige, Auswahl-Leiste)
│   ├── GlassEffects.swift          # v2.37 — Bewegung der App-Familie (wie Porter, TippAI, Gnotchi):
│   │                               #   SlidingPicker (gleitende Pille), gleitender Hover-Schatten, GlassPressStyle
│   ├── NonKeyPanelChrome.swift     # NonKeyPanel + ClickableHostingView, geteilt von
│   │                               #   Aktionsleiste und Emoji-Vorschlagsliste
│   ├── PromptPopup/                # Popup am Cursor + DemoPrompt (24 Built-ins + 1 Kette)
│   │   └── LocalActionButtons.swift # v2.19 — Schnellaktions-Knöpfe, Währungsreihe, Passwort-Knopf
│   ├── Preview/                    # Streaming-Vorschau, Refine, Provider-Wechsel
│   │   ├── RefinePrompt.swift          # v2.28 — Auftrag fürs Verfeinern (Ein-Wort-Wunsch = „so soll sich der Text ändern“, Textsprache wird genannt)
│   ├── Emoji/                      # v2.1 — Picker-Panel, View, Model
│   ├── SnippetSearch/              # Bausteinsuche ⌥⌘B (docs/SECURE-DESIGN-bausteinsuche.md)
│   │   ├── SnippetSearchPanel.swift        # Panel (key, Suchfeld), Einfügen in Ziel-App, Umformulieren
│   │   ├── SnippetSearchModel.swift        # Suche, Auswahl, Phase (Liste/Umformulieren/Ergebnis/Fehler)
│   │   ├── SnippetSearchView.swift         # Liste mit „förmlicher“/„lockerer“, Ergebnisansicht
│   │   └── SnippetSearchHotkeySection.swift # Einstellungen → Kürzel: Schalter, Kürzel, Konflikt
│   ├── Autocomplete/AutocompleteSuggestionPanel.swift  # grauer Text am Cursor + Tastenkappe, nie Key, keine Klicks
│   ├── AppListEditor.swift                # v2.16.3 — App-Liste mit Symbol + Name, „App hinzufügen…“ (Ausschlussliste, Enter nach Diktat)
│   ├── AutocompleteSettingsTab.swift      # Einstellungen → Autovervollständigung (eigener Bereich seit
│   │                                      #   2026-09-28): Schalter, Modell, zwei Übernahme-Tasten, Ausschlussliste
│   ├── DictationHotkeySection.swift       # Diktat-Hotkey, seit 2026-09-28 unter Einstellungen → Hotkeys;
│   │                                      #   2.21: „Diktat für Mails" (MailDictationHotkeyControls)
│   ├── DictationModesSection.swift        # Diktat-Modi: Hauptschalter + vier Plätze, in DictationHotkeySection
│   ├── ReplySettingsSection.swift         # 2.42 — „Antwort per Sprache“ (Labs) im Diktat-Kasten unter Hotkeys
│   ├── ReplyPreviewWindow.swift           # 2.42 — Vorschau der Antwort, ohne Aktivierung (Ziel-App behält Fokus)
│   ├── ParakeetModelRows.swift            # 2.32 — Einstellungszeilen „Parakeet-Modell“ (v3 / Ultra, Laden)
│   ├── HotkeyRecorderField.swift          # Tasten-Recorder; ohne `validator` globale Hotkeys (⌘/⌃ Pflicht),
│   │                                      #   mit `validator` z. B. die Übernahme-Tasten
│   ├── DictationAutoReturnSection.swift   # v2.16 — App-Liste „Nach dem Einfügen Enter drücken“
│   ├── Translate/                  # v1.15 — Spotlight-artiges Übersetzungsfenster
│   ├── SelectionPopup/             # Aktionsleiste (Panel + View)
│   ├── ScreenSelectionOverlay.swift # v2.12 — Auswahlrechteck, 3 Abbruchwege
│   │                                 # v2.12.3 — zeichnet das Standbild
│   ├── Notes/                      # v2.3 — resizable Fenster, Liste + Editor
│   │   ├── NotesWindowController.swift     # NSWindow, aktivierend (kein Panel wie Preview/Translate)
│   │   ├── NotesRootView.swift             # Split View
│   │   ├── NotesListView.swift             # Liste + Neu/Löschen (Bestätigungsdialog)
│   │   ├── NotesFolderMenu.swift           # 2.51 — Ordnerzeile (Ablageziel), „Ohne Ordner“, „In Ordner bewegen“, Dialoge, NoteDragItem
│   │   ├── NoteRowView.swift               # Zeile der Notizliste (Titel, Suchausschnitt, Datum, Stern)
│   │   ├── FileTasksSection.swift          # 2.38 — Abschnitt „Datei-Aufgaben“ unter den Notizen
│   │   ├── NotesEditorView.swift           # Autosave debounced, Wort-/Zeichenzähler
│   │   ├── QuickNotesView.swift            # v2.34 — Schnellnotizen: Panel unter dem Menüleisten-Symbol, bis zu 3 Tabs
│   │   └── PlainTextEditor.swift           # NSViewRepresentable — Paste-Erkennung, Spellcheck, Listen-Verdrahtung
│   ├── SettingsView.swift          # Seitenleiste + die meisten der 11 Bereiche (großes File, private structs)
│   ├── CurrencyFavoritesSection.swift # v2.19 — Lieblingswährungen + Quellenhinweis Exchange Rate API;
│   │                                  #   2.21: Auswahl „Ergebnis" (anzeigen + kopieren / anhängen)
│   ├── PermissionsSettingsTab.swift # Berechtigungen-Tab: Status + Erteilen je Recht (v2.18)
│   ├── PromptsSettingsTab.swift    # Prompts-Tab: eine Liste, Ziehen zum Sortieren, Editor für alle
│   ├── SnippetsSettingsTab.swift   # Snippets- + Emoji-Inline-Einstellungen
│   ├── DictationCorrectionWindow.swift # Editor für bestätigte Wortgruppen und Verwaltung in Eigene Wörter
│   ├── SnippetEditorSheet.swift    # Kürzel-Editor (eigene + importierte) + Variablen-Picker
│   └── StreamDeckSection.swift     # 2.41 — Einstellung „Stream Deck“ + „Plugin installieren“ (Allgemein)
│   └── DeskDeviceSection.swift     # 2.44 — Einstellung „Schreibtischgerät“: Adresse, Schlüssel, Testen
├── Voice/
│   ├── AudioRecorder.swift         # geteilte Instanz (Diktat, Popup, Translate), AVAudioEngine seit 2.22
│   ├── AudioCapture.swift          # 16-kHz-Umrechnung, Sample-Speicher, WAV, Formatprüfung (2.22)
│   ├── TakeCapture.swift           # Messpunkt Aufnahmestart (Startzeit, Stille am Anfang, Mikrofon) → Verlaufsspalte `capture`
│   ├── LiveTranscriptionPreview.swift # Live-Text im Aufnahmefenster, Schriftgröße (2.22)
│   ├── WhisperTranscriber.swift    # whisper-cli-Wrapper
│   ├── ParakeetTranscriber.swift   # CoreML/ANE, Default-Engine seit v1.12.1; Modell v3 (Standard) oder Ultra
│   └── SystemAudioMuter.swift      # optionales Mute während der Aufnahme
└── Resources/
    ├── Assets.xcassets             # Icon, Symbole
    ├── emoji-data.json             # generiert, Emoji 16.0 + CLDR 48.2.1
    └── {en,de}.lproj/Localizable.strings
```

---

## 3. macOS-Permissions (kritisch!)

Tippi braucht **drei** Berechtigungen. Setup-Wizard führt Nutzer durch alle.

### 3.1 Accessibility (AXIsProcessTrusted)

- **Wofür:** Markierten Text aus Fremd-App lesen, simulierte Tasteneingaben (Paste)
- **Prüfung:** `AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true])`
- **Setup:** System Settings → Privacy & Security → Accessibility
- **Failure-Modus:** Tippi zeigt persistenten Banner mit "Open System Settings"-Button

### 3.2 Input Monitoring

- **Wofür:** Global Hotkey-Detection, insbesondere Double-Tap & Hold via CGEventTap
- **Prüfung:** `IOHIDCheckAccess(kIOHIDRequestTypeListenEvent)`
- **Setup:** System Settings → Privacy & Security → Input Monitoring

### 3.3 Apple Events (optional, bessere Text-Capture in einzelnen Apps)

- **Wofür:** Vereinzelt Apps wie Mail.app via AppleScript-Bridge
- **Setup:** automatisch beim ersten Versuch via TCC-Prompt

---

## 4. Hotkey-Mechanik

### 4.1 Normal Combo

- API: **Carbon `RegisterEventHotKey`** (älter, aber stabilster Weg für global hotkeys)
- Vorteil: Funktioniert auch ohne Input Monitoring
- Mapping: NSEvent.modifierFlags + UInt32 keyCode → Carbon-Tabelle

### 4.2 Double-Tap-Modifier

- API: **CGEventTap** auf `kCGEventFlagsChanged`
- Logik:
  ```
  on FlagsChanged(modifier):
      if matches target modifier AND was released:
          if time since last tap < 300 ms:
              trigger()
          last_tap = now
  ```
- Default-Schwelle: **300 ms** zwischen den zwei Taps

### 4.3 Hold-Modifier

- API: gleicher CGEventTap
- Logik: Timer (default 500 ms) startet bei Modifier-Down, feuert wenn nicht vorher released

### 4.4 Konflikt-Detection

- Beim Setzen: Carbon-Status nach `eventHotKeyExists` checken
- Bekannte System-Combos hardcoded blacklisten (⌘+Tab, ⌘+Space, …)

---

## 5. Text-Capture (Herzstück)

**Zwei-Stufen-Strategie für maximale App-Kompatibilität:**

### Stufe 1: Accessibility API (bevorzugt, sauber)

```swift
func captureSelectedText() -> String? {
    let systemWide = AXUIElementCreateSystemWide()
    var focused: AnyObject?
    AXUIElementCopyAttributeValue(systemWide,
        kAXFocusedUIElementAttribute as CFString, &focused)

    var selectedText: AnyObject?
    AXUIElementCopyAttributeValue(focused as! AXUIElement,
        kAXSelectedTextAttribute as CFString, &selectedText)

    return selectedText as? String
}
```

### Stufe 2: Pasteboard-Trick (Fallback für Apps ohne AX-Support)

```
1. Pasteboard-Snapshot speichern (incl. Typ-Info)
2. Cmd+C simulieren via CGEvent
3. Kurz warten (max 200 ms, polling)
4. Pasteboard auslesen
5. Pasteboard restaurieren
```

**Wichtig:** Schritt 5 ist Pflicht — sonst zerstört Tippi den Clipboard-Inhalt des Users.

### Text-Insertion (zurück zur App)

- **Replace:** Pasteboard setzen → `kVK_ANSI_V` mit ⌘ simulieren → Pasteboard restaurieren
- **Append:** Cursor an Selection-Ende setzen via AX, dann insert
- **Copy:** Nur Pasteboard, kein Paste

---

## 6. LLM-Layer

### 6.1 Provider-Protocol

```swift
protocol LLMProvider {
    var id: String { get }
    var displayName: String { get }
    var availableModels: [LLMModel] { get }

    func complete(
        prompt: String,
        model: LLMModel,
        timeout: TimeInterval
    ) async throws -> String
}
```

### 6.2 Provider-Endpoints

| Provider | Endpoint | Auth |
|----------|----------|------|
| OpenAI | `https://api.openai.com/v1/chat/completions` | `Authorization: Bearer <key>` |
| Anthropic | `https://api.anthropic.com/v1/messages` | `x-api-key: <key>` |
| Gemini | `https://generativelanguage.googleapis.com/v1/models/<model>:generateContent` | `?key=<key>` |
| Mistral | `https://api.mistral.ai/v1/chat/completions` | `Authorization: Bearer <key>` |
| Ollama | `http://localhost:11434/api/generate` | none (lokal) |

### 6.3 Request-Strategie

- **Kein Streaming** im MVP (User-Entscheidung) — `stream: false`
- **Timeout:** 30 s default, in Settings einstellbar
- **Retry:** keine automatischen Retries; bei Fehler "Retry"-Button im Vorschau-Fenster
- **Concurrency:** max 1 Request gleichzeitig; neuer Request canceled den alten

### 6.4 Fehler-Mapping

| HTTP / Symptom | UI-Meldung |
|----------------|------------|
| 401 / 403 | „API-Key ungültig — bitte in Settings prüfen" |
| 429 | „Rate-Limit erreicht — bitte später erneut versuchen" |
| 5xx | „Provider-Fehler — Retry oder anderen Provider wählen" |
| Network / Timeout | „Keine Verbindung — Internet prüfen" |
| Local: Ollama unreachable | „Ollama nicht erreichbar — läuft `ollama serve`?" |

---

## 7. Keychain-Storage

```swift
enum KeychainStore {
    static let service = "com.tippi.app"

    static func setAPIKey(_ key: String, for provider: String) throws { … }
    static func getAPIKey(for provider: String) throws -> String? { … }
    static func deleteAPIKey(for provider: String) throws { … }
}
```

- Generic Password Item, `kSecAttrAccessibleAfterFirstUnlock`
- **Kein iCloud-Sync** für Keys (Konsistenz mit Privacy-Versprechen)

---

## 8. UI-Komponenten

### 8.1 Popup-Window

- **NSPanel** mit `.borderless`, `.nonactivatingPanel`, level `.statusBar`
- Positioning: `InputAnchor` — Ende der Auswahl, sonst Cursor (AX-Bounds, `TextCapture.inputAnchorCandidates`), `NSEvent.mouseLocation` nur als Rückfall
- Width: 280 pt, Height: dynamisch (~280 pt bei 6 Prompts) <!-- drift-ok: UI-Maß, keine Gesamtzahl -->
- Translucent background (`.hudWindow`-Style)

### 8.2 Preview-Window

- **NSWindow**, `.titled`, `.closable`, level `.modalPanel`
- Width: 640 pt, Height: dynamisch min 320 pt
- TwoColumn-Layout: Original | Vorschlag
- Diff-Highlighting v1.1, erstmal Plain

### 8.3 Settings-Window

- Standard `SettingsLink` via SwiftUI Scene
- Tabs als `TabView`

### 8.4 Menubar

- `NSStatusItem` mit SF Symbol „pencil.and.outline"
- Popover statt Menu für moderne UX

### 8.5 Eigene Textflächen (Notizen, Schnellnotizen)

Tippi nimmt seine eigenen Fenster von Funktionen aus, die systemweit laufen (Textbausteine, „:“-Vorschläge, Auswahlleiste): In den Einstellungen wird ein Kürzel *angelegt*, nicht benutzt, und ein Klick auf die Leiste selbst ist kein Markieren. Ausnahmen sind die Textflächen: das Notizen-Fenster (`TippiNotesWindow`) und das Schnellnotizen-Panel (`TippiQuickNotesPanel`). Beide stehen in `SnippetKeystrokeMonitor.expansionAllowedWindowIdentifiers`; `SelectionPopupMonitor.isTextSurfacePanel` nutzt dieselbe Liste.

- Das Schnellnotizen-Panel ist ein nicht aktivierendes `NSPanel`. Tippi ist dabei mal aktiv, mal nicht (gemessen 09.12.2026: `appActive=false` beim Tippen, `true` nach Klick ins Panel). Ausnahmen deshalb nie über `NSApp.isActive` oder „ist ein `NSPanel`“ bauen, sondern über die Fensterkennung.
- Neue Textfläche → Kennung setzen, auf die Liste, Test in `SnippetWindowSuppressionTests`/`SelectionPopupNotesGateTests`.
- Derselbe Fehler trat viermal auf (2.11.4, 20.09. Auswahlleiste, 2.57.1, 2.57.2): eine Sperre für „Tippi ist vorne“ sperrte eine eigene Textfläche mit aus.

---

## 9. State & Persistence

| Daten | Wo |
|-------|-----|
| Settings (Hotkeys, Modell, Sprache) | `UserDefaults` |
| API-Keys | Keychain (siehe §7) |
| Anfragen / Ergebnisse | **NICHT gespeichert** |
| Logs | `~/Library/Logs/Tippi/` (nur Crashes, ohne Inhalts-Strings) |

**Spotlight-Exclusion:** App-Container via `.metadata_never_index` Marker.

---

## 10. Build & Distribution

### 10.1 Build

```bash
xcodebuild archive \
  -scheme Tippi \
  -configuration Release \
  -archivePath build/Tippi.xcarchive \
  -destination 'generic/platform=macOS'
```

### 10.2 Signing

- **Developer ID Application** Zertifikat (kein App-Store-Cert!)
- Hardened Runtime an, mit Entitlements:
  - `com.apple.security.cs.allow-jit` aus
  - `com.apple.security.cs.disable-library-validation` aus
  - Network: client-only, kein Server

### 10.3 Notarization

```bash
xcrun notarytool submit Tippi.dmg \
  --apple-id "$APPLE_ID" \
  --password "$APP_SPECIFIC_PWD" \
  --team-id "$TEAM_ID" \
  --wait

xcrun stapler staple Tippi.dmg
```

### 10.4 DMG-Erstellung

- Tool: `create-dmg` (Homebrew) oder hdiutil
- Layout: App-Icon links, Applications-Symlink rechts, Drag-Drop-Hint

---

## 11. Performance-Budget

| Metrik | Ziel | Strategie |
|--------|------|-----------|
| Cold-Start bis Popup | ≤ 100 ms | Lazy-Loading von Provider-SDKs, minimale `main`-Logic |
| First-Byte LLM | ≤ 800 ms (Cloud) | direkter URLSession-Call, kein Wrapper-Overhead |
| Popup-Schließen | ≤ 50 ms | NSPanel close, kein Animation-Block |
| RAM idle | ≤ 80 MB | Settings-Window nur lazy laden, kein Background-Polling |

---

## 12. Test-Strategie

| Layer | Tools | Was wird getestet |
|-------|-------|-------------------|
| Unit | Swift Testing | PromptRenderer, KeychainStore, LLMProvider-Mocks |
| Integration | XCTest | Hotkey → Capture → LLM → Insertion (mit Mock-LLM) |
| Manual / Smoke | Checkliste | Top-20-Apps-Kompatibilitäts-Matrix |
| Permissions | Manual | Erst-Setup-Wizard auf frischem User-Account |

**Manuelle Top-20-App-Matrix (Smoke-Test vor Release):**
Mail, Safari, Chrome, Firefox, Pages, Numbers, Keynote, TextEdit, Notes, Slack,
Notion, Obsidian, VS Code, Xcode, iTerm, Tot, Things, Reminders, Bear, Spark.

---

## 13. Bekannte Limitierungen / Risiken

| Risiko | Mitigation |
|--------|------------|
| App ohne AX-Support (z.B. einige Electron-Apps) | Pasteboard-Fallback |
| App fängt Cmd+V ab (z.B. Terminal mit eigenem Mapping) | Dokumentation, AX-Insertion bevorzugen wenn verfügbar |
| User vergisst Accessibility-Permission | Persistent Banner, Setup-Wizard |
| LLM-Provider ändert API | Versioniertes Provider-Layer, klare Fehler |
| Apple ändert TCC-Prompt-Verhalten | macOS-Version-Pinning, Release Notes lesen |
| Ollama läuft nicht | Klare Fehlermeldung mit Setup-Link |

---

## 14. Code-Konventionen

- **Swift Style:** Apple Swift API Design Guidelines
- **SwiftLint** mit `.swiftlint.yml` als Hard Gate vor jedem Release (`make lint`, `make release` hängt davon ab; kein CI)
- **Async/Await** für alle Netzwerk-Calls — kein Completion-Handler-Mix
- **Keine Drittabhängigkeiten** außer:
  - **Sparkle 2** (Auto-Update, v1.1)
- **Lokalisierung:** alle UI-Strings via `String(localized:)` + Genstrings-Workflow

---

## 15. Roadmap technisch (was kommt nach v1.0)

| Version | Technische Erweiterung |
|---------|------------------------|
| v1.1 | Whisper.cpp eingebettet (~80 MB Modell-Download separat), Sparkle 2, Custom-Prompts via Property-List |
| v1.2 | Prompt-Variablen-Engine, Prompt-Chain-Runtime |
| v1.3 | Verschlüsselte History via SQLite + SQLCipher |
| v2.0 | Architektur-Review für Cross-Platform: ggf. Kern in Rust extrahieren |
