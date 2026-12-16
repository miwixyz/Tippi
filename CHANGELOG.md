# Changelog

## [2.58.2] — 2026-12-16

### Behoben
- **macOS 27.3: Hinweis, wenn Tippi nur einzelne Apps steuern darf.** macOS 27.3 fragt bei der Freigabe, ob eine App den ganzen Mac oder nur ausgewählte Apps steuern darf („Apps“). Mit „Apps“ meldet macOS Tippi als freigegeben, Kürzel, Textbausteine und das Pop-up bei markiertem Text reagieren dann aber gar nicht. Tippi erkennt das jetzt und zeigt unter Einstellungen → Berechtigungen und bei den Kürzeln einen Hinweis, dass „Schutzfunktionen des Systems umgehen“ nötig ist.
- **Neuer Name der Freigabe ab macOS 27.3.** Texte und Einstellungen nennen jetzt „Umgehen von Schutzfunktionen für System und Apps“ (bis 27.2 „Gerätesteuerung und Datenzugriff“, davor „Bedienungshilfen“).

### Intern
- `PermissionsManager.accessibilityRestricted`: Dock oder Finder melden `apiDisabled`, obwohl `AXIsProcessTrusted()` stimmt (gemessen 16.12.2026 auf 27.3, Build 26C62, mit einer Probe-App nur für Edge). `AccessibilityListName` mit Unterversion. 1082 Tests (2 neu).

## [2.58.1] — 2026-12-16

### Behoben
- **Keine Frage nach „Bildschirmaufnahme“ mehr beim Mac-Start.** Nach dem Anmelden erschien der Systemdialog „Tippi.app möchte den Bildschirm und das Audio dieses Computers aufnehmen“, obwohl die Freigabe erteilt war. Tippi holte beim Start schon vorab die Liste der Bildschirme für die Funktion Bildschirmtext, und das löste den Dialog zu früh aus. Die Liste wird jetzt erst beim ersten Bildschirmtext geholt. Der erste Bildschirmtext nach dem Start dauert dadurch einen Moment länger, alle weiteren sind so schnell wie bisher.

### Intern
- `ScreenTextCapture.prepare()` entfernt (Vorladen seit 2.25.0). Ursache als Vermutung: Freigabedienst direkt nach dem Anmelden noch nicht bereit, Prüfung über die Protokolle nicht möglich (geschwärzt). Beleg steht aus: nächster Mac-Start ohne Dialog.

## [2.58.0] — 2026-12-14

### Neu
- **Verlauf zeigt, wie die Aufnahme gestartet ist.** Bei manchen Diktaten fehlt das erste Wort, der Text beginnt mitten im Satz. Damit sich die Ursache finden lässt, schreibt Tippi jetzt zu jedem Diktat im Verlauf mit, wie lange es vom Start bis zum ersten Ton gedauert hat, wie lange am Anfang nur Stille ankam und welches Mikrofon aufgenommen hat. Das steht im JSON-Export im Feld `capture`. Es enthält keinen gesprochenen Text. Der Verlauf bleibt wie bisher ab Werk aus.

### Intern
- `TakeCapture.swift` (Messpunkt) und Verlaufsspalte `capture` (Migration `v2-capture`; ältere Tippi-Versionen öffnen die Datenbank weiter, GRDB überspringt unbekannte Migrationen). Gemessen am Export vom 14.12.: Seit 09.11. beginnen rund 12 % der Diktate ab 50 Zeichen ohne erstes Wort, vorher 2–4 %. 1080 Tests.

## [2.57.2] — 2026-12-09

### Behoben
- **Auswahlleiste im Schnellnotizen-Fenster.** Markierte man im Notizfenster unter dem Menüleisten-Symbol ein Wort, erschien keine Leiste. Tippi übersprang Klicks in seine eigenen schwebenden Fenster, damit ein Klick auf die Leiste selbst nicht als Markieren zählt, und das Schnellnotizen-Fenster fiel mit darunter. Es zählt jetzt als Textfläche wie das große Notizfenster.

### Intern
- Zwei Tests für die Unterscheidung Textfläche gegen Bedien-Panel. 1074 Tests.

## [2.57.1] — 2026-12-09

### Behoben
- **Textbausteine und „:“-Vorschläge in den Schnellnotizen.** Im Notizfenster unter dem Menüleisten-Symbol erschien beim Tippen von „:“ keine Vorschlagsliste, und Kürzel wurden nicht ersetzt. Das Fenster war Tippi unbekannt, deshalb wurden die Tasten dort verworfen. Im großen Notizfenster ging es schon.

### Intern
- Test sichert, dass die Kennung des Schnellnotizen-Fensters auf der Freigabeliste des Tastenwächters steht. 1072 Tests.

## [2.57.0] — 2026-12-07

### Neu
- **Whisper Large v3 Turbo als Spracherkennung wählbar** (Einstellungen → Diktat, 874 MB, mehrsprachig). Genauer als Whisper Small, dafür langsamer (Testsätze: 1,4 s statt 0,8 s je Satz). Parakeet v3 bleibt Standard und ist deutlich schneller. Sind mehrere Whisper-Modelle geladen, zeigt jede Zeile jetzt „Aktiv“ oder einen Knopf „Verwenden“; bisher galt still das zuletzt geladene.

### Intern
- `scripts/diktat-pruefstand.py` nimmt wie der Modell-Prüfstand Anfrage-Extras als zweites Argument (Messung Sonnet 5 / 5.5 am 07.12.: Sonnet 5 bleibt, 36/36 gegen 34/36). 1071 Tests.

## [2.56.0] — 2026-12-07

### Neu
- **Fragezeichen und Doppelpunkte beim Diktat.** Wer frei spricht, hebt am Satzende selten die Stimme, und die Erkennung setzt dann einen Punkt statt eines Fragezeichens. Tippi ergänzt jetzt „?“, wenn ein Satz eindeutig als Frage gebaut ist („Kannst du mir die Liste schicken“, „Wann kommt das Paket“, „…, oder“), und „:“ nach Ankündigungen wie „Zur Erinnerung“ oder „Wichtig“ und vor Aufzählungen („drei Dinge: …“). Es ändert nur Satzzeichen, nie Wörter. Gilt für deutsche Diktate; Schalter „Fragezeichen und Doppelpunkte ergänzen“ unter Einstellungen → Diktat (ab Werk an).
- **Alle Kurzbefehl-Funktionen im Menü.** Das Tippi-Menü in der Menüleiste enthält jetzt jede Funktion, die einen Kurzbefehl hat: Diktat starten/beenden, Letztes Diktat einfügen, Diktat für Mails, Antwort per Sprache, Sprachnotiz, Emoji-Auswahl und Text vom Bildschirm. Daneben steht der Kurzbefehl, den du eingestellt hast. Abgeschaltete Funktionen bleiben ausgeblendet.

### Behoben
- **„Tippi auslösen“ zeigte im Menü immer ⇧⌘T**, auch wenn eine andere Taste eingestellt war. Jetzt steht dort die echte Taste.

### Intern
- `DictationPunctuation` läuft direkt nach der Erkennung, vor der KI-Glättung (die ein fehlendes „?“ nie ergänzt hat). Gemessen an einer vorgelesenen Aufnahme mit allen „?“ und „:“ entfernt: Fragen 19/19, Doppelpunkt 4/5, keine falschen Fragezeichen; freies Diktieren am 07.12. abgenommen. Tests `DictationPunctuationTests` (75 Frage-Varianten + 21 Aussagen), Prüfstand `scripts/satzzeichen-pruefstand.py`, `scripts/satzzeichen-regel.py`. Menü: `AppDelegate+MenuShortcuts.swift`.

## [2.55.0] — 2026-12-03

### Neu
- **Rechnen in Notizen.** Eine Rechnung tippen und mit `=` abschließen: Tippi schreibt das Ergebnis dahinter (`12 * 4 =` → `12 * 4 = 48`). `+ − * / ^ %`, Klammern, deutsche Zahlen (`1.200,50`), `€` darf dabeistehen. Zeilen wie `Miete = 1.200` legen einen Namen an, den spätere Zeilen derselben Notiz nutzen (`Miete * 12 =`). Ein ⌘Z nimmt `=` und Ergebnis zusammen zurück. Mitten in der Zeile oder hinter normalem Text bleibt `=` ein Zeichen. Gilt im Notizen-Fenster und in den Schnellnotizen. Vorbild: der Notizblock Antinote.

### Intern
- `NoteMath` (eigener kleiner Rechner statt `NSExpression`, der bei kaputter Eingabe abstürzt und Funktionen aufrufen kann; Länge ≤ 200 Zeichen, Klammertiefe ≤ 50), Anschluss in `PasteAwareTextView.insertText`. Neue Tests `NoteMathTests` (8).

## [2.54.1] — 2026-12-03

### Behoben
- **Verfeinern mit einer Bemerkung statt einer Anweisung.** Ein Wunsch wie „anfangen klingt mau“ führte bei Mistral Small zur Meldung „Das Modell hat nur deine Anweisung wiederholt“ oder stand vorne im Ergebnis („Anfangen klingt mau, …“). Tippi sagt dem Modell jetzt, dass ein Wunsch auch Kritik an einer Stelle sein kann: Dann wird genau diese Stelle verbessert, der Rest bleibt. Einleitungen wie „Hier ist …“ fallen weg.

### Intern
- `RefinePrompt.system` neu formuliert; gemessen mit 3 Texten × 4 Wünschen: Mistral Small alt 4/36 Wiederholungen, neu 0/36; Gemma 4 E4B unverändert 0/24. Neuer Test `testRefinePromptTreatsRemarkAsWishAndForbidsRepeatingIt`.

## [2.54.0] — 2026-12-03

### Neu
- **Stream-Deck-Profil direkt aus Tippi installieren.** Unter Einstellungen → Allgemein → Stream Deck steht neben „Plugin installieren …“ jetzt „Profil installieren“. Du wählst dein Gerät (MK.2, Stream Deck + oder Neo), und Stream Deck übernimmt das fertige Profil als neues Profil. Der Umweg über den Plugin-Ordner und einen Doppelklick entfällt. Ist die Stream-Deck-App nicht installiert, sagt Tippi das.

### Geändert
- **„Übersetzen → ES“ übersetzt jetzt in lateinamerikanisches Spanisch** („ustedes“ statt „vosotros“, Wörter wie „carro“, „computadora“, „celular“). Spanien-Spanisch nur noch, wenn der Text das erkennbar verlangt.

### Intern
- `StreamDeckLink.installProfile(_:)` mit fester Liste `Profile` (kein Dateiname von außen), kopiert die Datei in einen frischen 0700-Ordner und öffnet sie mit der Stream-Deck-App (`com.elgato.StreamDeck`); Tippi schreibt nie in Elgatos Ordner und beendet Stream Deck nie. Neuer Test: jedes angebotene Profil liegt in der App.

## [2.53.0] — 2026-12-03

### Neu
- **Vier neue Prompts für den Arbeitsalltag.** „Wichtigstes zuerst“ baut eine Nachricht so um, dass Anliegen und Bitte im ersten Satz stehen. „Nachfassen“ macht aus ein paar Stichworten eine freundliche Erinnerung ohne Vorwurf. „Höflich absagen“ schreibt ein klares Nein mit dem Grund aus deinen Notizen, ohne Ausreden zu erfinden. „Protokoll“ ordnet Gesprächsnotizen in Entscheidungen, Aufgaben (mit Zuständigkeit und Termin, wenn genannt) und offene Fragen.

### Geändert
- **„Verbessern“ korrigiert jetzt auch Rechtschreibung und Grammatik** und entfernt typische KI-Spuren: Modewörter, Gedankenstriche als Satzverbinder, Floskeln, Dreieraufzählungen, zusammenfassende Schlusssätze. Sätze, die schon gut sind, bleiben stehen.
- **Doppelte Prompts zusammengelegt.** „Für 10-Jährige“ entfällt, „Vereinfachen“ schreibt jetzt verständlich für Erwachsene ohne Vorwissen. „Stichpunkte“ entfällt, „Zusammenfassen“ liefert dafür 3 bis 5 Punkte. Steckte einer der beiden in einer Kette, auf einer Diktat-Taste oder in deiner Sortierung, wird er übersprungen. 26 eingebaute Prompts.
- **Prompts überarbeitet:** „Verlängern“ erfindet keine Details mehr, sondern führt nur aus, was im Text angelegt ist. „Emojis einfügen“ setzt deutlich weniger Emojis. „Humanize“ darf Sätze umbauen und grenzt sich so von „Verbessern“ ab. „Formell“ ohne Floskeln wie „Vielen Dank im Voraus“. „To-Dos“ meldet „keine Aufgaben“ in der Sprache des Textes. „Für App anpassen“ und „LinkedIn-Post“ widersprechen sich bei Hashtags nicht mehr. Kein Prompt enthält mehr Gedankenstriche, die das Modell nachahmt.
- **Stream-Deck-Profil MK.2:** sechs statt fünf Seiten, neue Seite „Nachrichten“ (E-Mail-Antwort, Nachfassen, Höflich absagen, Dampf ablassen, Für App anpassen); „Wichtigstes zuerst“ auf „Umschreiben“, „Protokoll“ auf „Zusammenfassen“. Bestehende Installationen bekommen das neue Profil nur per Doppelklick auf `tippi-mk2.streamDeckProfile`.

### Intern
- `BuiltInPromptCatalogTests` (5): eindeutige IDs, Titel in `Localizable.strings`, kein Gedankenstrich in Prompt-Texten, Kettenschritte existieren, gestrichene IDs in gespeicherter Sortierung werden übersprungen. Stream-Deck-Profile neu erzeugt (Plus und Neo byte-gleich).

## [2.52.1] — 2026-12-03

### Neu
- **Stream-Deck-Profil für das Stream Deck MK.2 (15 Tasten).** Fünf Seiten nach Thema: Sprechen (Diktat, Mail, Sprachnotiz, Antwort per Sprache, letztes Diktat, die vier Diktat-Modi, Diktatsprache, Halten zum Sprechen), Umschreiben, Zusammenfassen, Übersetzen und Werkzeuge. Zusammen sind das alle Funktionen des Plugins und alle eingebauten Prompts, dazu eine Taste für die Textbausteine-Suche (⌥⌘B). Unten auf jeder Seite liegen Start, Zurück und Weiter. Start bringt dich zu deinem Hauptprofil; welches das ist, legst du einmal in der Stream-Deck-App fest. Stream Deck legt mitgelieferte Profile nur bei der ersten Installation des Plugins an. Hast du das Plugin schon, öffne `~/Library/Application Support/com.elgato.StreamDeck/Plugins/dev.mwlr.tippi.deck.sdPlugin/profiles/tippi-mk2.streamDeckProfile` per Doppelklick.

### Intern
- `tools/deck-profiles.py` baut `tippi-mk2` (nur Controller „Keypad“, wie Stream Decks eigener Export für das MK.2). Navigation über Elgatos eigene Aktionen `profile.rotate`, `page.previous`, `page.next`, die Textbausteine-Taste über `system.hotkey`; Glas-Bilder dafür in `tools/deck-profile-imgs/`, im Profil unter `Images/`. Start bleibt im mitgelieferten Profil leer, für eine eigene Installation setzt `--home <Profil-UUID>` das Ziel. Profile für Stream Deck + und Neo unverändert (byte-gleich neu erzeugt). 1048 Tests gesamt.

## [2.52.0] — 2026-12-02

### Neu
- **Ordner in der Seitenleiste, Notizen per Ziehen verschieben.** Die Ordner stehen jetzt als aufklappbare Gruppen in der Notizliste, mit Pfeil zum Auf- und Zuklappen (wird gemerkt) und der Anzahl der Notizen. Darunter steht „Ohne Ordner“. Mehrere Notizen markierst du mit command- oder shift-Klick und ziehst sie auf einen Ordner oder zurück nach „Ohne Ordner“. Rechtsklick wirkt auf alle markierten Notizen: verschieben, Favorit, löschen (mit Rückfrage und Anzahl). „Neuer Ordner“ steht unten in der Leiste, Rechtsklick auf einen Ordner bietet „Neue Notiz in …“ und „Ordner löschen …“. Ein Klick auf einen Ordner markiert ihn wie im Finder; eine neue Notiz landet im markierten Ordner oder im Ordner der markierten Notiz. Die Ordnerauswahl oben in der Liste entfällt.

### Intern
- Swift-Pakete aktualisiert (`project.yml`, Untergrenzen auf die getesteten Stände angehoben): Yams 5.4.0 → 6.3.0 (Major; einzige Bruchstelle `YamlError.duplicatedKeysInMapping`, nutzt Tippi nicht), GRDB 7.11.0 → 7.12.1, FluidAudio 0.17.7 → 0.18.5, mlx-swift 0.32.3 → 0.33.0, mlx-swift-lm 3.32.3 → 3.33.0, swift-transformers 1.3.5 → 1.4.0 (weiter exakt gepinnt). Indirekt mitgezogen: swift-jinja 2.5.1 → 3.2.1 (Major; Tippi führt keine Chat-Vorlagen aus, `TokenizerBridge.applyChatTemplate` wirft), yyjson 0.12.0 → 0.13.0, swift-huggingface 1.0.0 → 1.0.1, EventSource 1.5.1 → 1.6.1, swift-collections 1.7.3 → 1.7.7, swift-asn1 1.7.3 → 1.7.6. Nicht möglich: swift-crypto 4.5.2 (5.x von swift-transformers und swift-huggingface auf `< 5.0.0` gesperrt) und swift-syntax 603.0.2 (604 von mlx-swift-lm auf `< 604.0.0` gesperrt). swift-transformers 1.4.0 räumt beim Dekodieren von BPE-Tokenizern keine Leerzeichen um Satzzeichen mehr weg (betrifft Gemma 4 der Autovervollständigung: BPE, `clean_up_tokenization_spaces` fehlt). Gemessen am Gemma-4-E4B-Tokenizer, 15 Testtexte kodiert und zurück: 1.3.5 verfälschte 3 („x != y“ → „x!= y“, „ … und dann“ verlor das führende Leerzeichen, „A , B . C ?“ → „A, B. C?“), 1.4.0 gibt alle 15 unverändert zurück.
- `NoteFolderChange.move(notes:folder:)` verschiebt mehrere Notizen in einem Schreibvorgang. Gezogen wird `NoteDragItem` (nur Kennungen) als eigener Typ `dev.mwlr.tippi.note-ids` (Info.plist `UTExportedTypeDeclarations`), damit nichts als Text in anderen Apps landet; beim Ablegen zählen nur bestehende Notizen. `NotesRootView` hält eine Mehrfachauswahl, der Editor zeigt nur bei genau einer Notiz etwas. Zeile ausgelagert nach `NoteRowView`. Neue Tests: Mehrfach-Verschieben, Ziehen/Ablegen (3). 1048 Tests gesamt.

## [2.51.0] — 2026-12-02

### Neu
- **Ordner für Notizen, dieselben wie in TippAI.** Oben in der Notizliste wählst du „Alle Notizen“ oder einen Ordner, legst dort neue Ordner an oder löschst den gewählten. Rechtsklick auf eine Notiz → „In Ordner bewegen“ ordnet sie zu, eine neue Notiz landet im gerade gewählten Ordner. Tippi nutzt dieselbe Ordnerdatei wie TippAI im gemeinsamen iCloud-Ordner: Was du in einer App anlegst oder zuordnest, siehst du in der anderen. Ordner aus TippAI erscheinen, wenn du das Notizfenster öffnest oder Tippi wieder nach vorn holst. Einen Ordner zu löschen, löscht keine Notiz.

### Intern
- `NoteFolderStore` mit `NoteFolderFile` (Format von `TippAI/Storage/FolderStore.swift`, `.tippai-folders.json`, Version 1). Jede Änderung liest die Datei im selben koordinierten Schreibvorgang neu (`.forMerging`), damit TippAIs Ordner und Favoriten erhalten bleiben; `favorites` reicht Tippi unverändert weiter. Kaputte, zu große oder nur in iCloud liegende Dateien werden nie überschrieben (Meldung statt stillem Leerstand). Tippi räumt keine Zuordnungen auf, das bleibt bei TippAI. Bild-Testkopie: Demo-Ansicht `notizordner` mit festen Demo-Daten. Neue Tests: `NoteFolderStoreTests` (9). 1045 Tests gesamt.

## [2.50.0] — 2026-12-01

### Neu
- **Bausteinsuche mit ⌥⌘B.** Aus jedem Programm öffnet sich ein kleines Fenster mit deinen Textbausteinen. Ein paar Buchstaben suchen nach Name, Kürzel und Text, ↑/↓ wählen, Return fügt den Baustein dort ein, wo der Cursor stand. Die Zwischenablage bleibt dabei erhalten.
- **„förmlicher“ und „lockerer“.** Beim ausgewählten Baustein formulieren zwei Knöpfe (oder ⌘1 und ⌘2) den Text mit deinem KI-Anbieter um. Das Ergebnis erscheint zuerst im Fenster, erst Return fügt es ein, Escape führt zurück zum Original. Klappt das Umformulieren nicht, sagt Tippi warum, und Return fügt den Baustein unverändert ein.
- **Bausteine haben einen Namen.** Im Editor gibt es das Feld „Name“, zum Beispiel „Rechnung im Anhang“, auch bei importierten Espanso-Bausteinen. Die Bausteinsuche zeigt und findet ihn, die Liste in den Einstellungen zeigt ihn vor dem Kürzel. Bei importierten Bausteinen kostet der Name keine Freigabe, gilt nicht als Bearbeitung und übersteht einen erneuten Import. Alte Bausteine laden unverändert, ohne Namen.
- **Kürzel brauchen mindestens zwei Zeichen.** Ein einzelnes „:“ ließ sich bisher speichern und löste dann bei jedem getippten Doppelpunkt aus, auch mitten im Satz. Der Editor sagt jetzt, warum „Speichern“ gesperrt ist. Das Feld „Name“ steht unter dem Text, damit die Abkürzung nicht dort landet.
- Das Kürzel lässt sich unter Einstellungen → Kürzel ändern oder abschalten. Im Tippi-Menü gibt es den Eintrag „Bausteinsuche…“.

### Intern
- `SnippetSearch` (reines Ranking, `SearchableSnippet`, `SnippetSearchSettings`), `SnippetStore.searchableSnippets()` mit demselben Shell-Import-Ausschluss wie die „:“-Liste, `SnippetRewriter` (Prompts `makeFormal`/`makeCasual` über `PromptProviderOverride.complete`, 30-s-Deckel, nie der Offline-Ersatz), `SnippetSearchPanel`/`-Model`/`-View`/`-HotkeySection`, `AppDelegate+SnippetSearch.swift` (Kürzel-id 12). `AppSnippet.title` per `decodeIfPresent`, `ImportedSnippet.title` optional (nicht signiert, Re-Import übernimmt ihn, `updateImportedSnippet(…title:)` ändert ihn ohne Freigabeverlust). `SnippetTextInjector.insert(_:into:)` nimmt jetzt die Ziel-App. Umformulierter Text geht in Befehls-Apps einzeilig hinein. Sicherheitsentwurf: `docs/SECURE-DESIGN-bausteinsuche.md`. Neue Tests: `SnippetSearchTests`, `SnippetRewriterTests`, `ImportedSnippetTitleTests`, `SnippetTriggerLengthTests`. 24 neue Tests, 1036 gesamt.

## [2.49.0] — 2026-12-01

### Neu
- **Verlauf zeigt jetzt jedes Diktat, auch ungeglättete.** Bisher landeten nur Diktate im Verlauf, die die KI geglättet hatte. Jetzt kommen auch die übrigen dazu: zu kurz für die Glättung (unter 50 Zeichen), Glättung aus, fehlgeschlagen, leer oder als Plauderantwort verworfen. Sie heißen „Dictation unpolished“, statt des Anbieters steht der Grund (`too-short`, `off`, `failed`, `empty`, `conversational`). Damit lässt sich zählen, wo Fragezeichen fehlen: Eine Auswertung von 1.018 geglätteten Diktaten zeigte, dass die Glättung sie meist ergänzt, kurze Fragen gehen aber ungeglättet hinein. Wie bisher nur bei eingeschaltetem Verlauf, verschlüsselt.

### Intern
- `DictationController+Unpolished.swift`: `keepRaw(_:_:notice:)` für alle Rohtext-Ausgänge, `recordUnpolished(_:reason:)`, `UnpolishedReason` (Rohwert = Spalte `provider`, nicht umbenennen). Aufrufe in allen Rohtext-Pfaden von `postProcessIfEnabled` und im Fehlerpfad von `runPromptMode`; abgebrochene Diktate und leerer Text werden nicht geschrieben. Kein Schemawechsel. 1012 Tests gesamt (keine neuen: der Verlauf schreibt in den echten Schlüsselbund).

## [2.48.1] — 2026-11-28

### Behoben
- **Importierte Textbausteine verschwunden, ohne dass Tippi es zeigte.** Fehlte die Datei mit den importierten Espanso-Kürzeln, galten die Espanso-Dateien trotzdem als importiert: Kein Kürzel wirkte, nach „:“ kamen nur Emojis, und ein erneuter Import war nicht möglich (gemessen am 28.11. auf dem MacBook). Jetzt bietet Tippi die Dateien beim Start wieder zum Import an, und Einstellungen → Wörterbuch & Snippets nennt, welche Dateien betroffen sind.

### Intern
- `SnippetStore.releaseImportsWithoutData()`: nur bei *fehlender* `ImportedSnippets.json` (eine leere entsteht beim Löschen aller Bausteine, eine unlesbare hat ihre eigene Sperre). Neu `lostImportPaths` für den Hinweis, Text `settings.snippets.importsLost` (de/en). 2 neue Tests, 1012 gesamt.

## [2.48.0] — 2026-11-28

### Neu
- **Neues App-Symbol und Menüleisten-Symbol aus der App-Familie.** Das Maskottchen-Symbol ersetzt das bisherige App-Symbol (gleiche Größe und Lage des Squircles im Bild, jetzt mit transparenten Ecken), das Menüleisten-Symbol hat eine eigene Form (Tippi-Kopf mit Visier), damit es neben den anderen Apps der Familie gut zu unterscheiden ist (weiter als Template-Bild, passt sich hell/dunkel an).
- **Ton nach dem Einfügen (ab Werk aus).** Einstellungen → Diktat → „Ton nach dem Einfügen“: ein kurzer Tippi-Ton (zwei Marimba-Töne, 0,22 s), sobald das Diktat im Textfeld steht, nicht beim Start der Aufnahme. Kein Ton, wenn der Text nur in der Zwischenablage landet oder das Diktat abgebrochen wurde. Mit „Systemaudio während der Aufnahme stummschalten“ ist das Systemaudio vor dem Ton wieder an.

### Intern
- `Tippi/Core/DictationSound.swift` (`DictationSettings.insertSoundEnabled`, Schlüssel `dictation.insertSound.enabled.v1`; Abspielen mit `NSSound(contentsOf:byReference:)`, fehlende oder unlesbare Datei → `Logger` `.notice`). Ausgelöst in `DictationController.transcribeAndInsert` nach dem Einfügen; läuft gerade wieder eine Aufnahme, bleibt es still (der Ton würde mit aufgenommen). Ton liegt als `Tippi/Resources/tippi.caf` im Bündel.

## [2.47.0] — 2026-11-26

### Neu
- **Suche im Notizen-Fenster.** Oben in der Notizliste steht ein Suchfeld. Es findet jede Notiz, in der alle eingegebenen Wörter vorkommen, egal in welcher Reihenfolge; Groß-/Kleinschreibung und Akzente spielen keine Rolle („cafe“ findet „Café“). Treffer stehen fett, unter dem Titel erscheint die Fundstelle. Dieselbe Suche wie in TippAI 1.13.

### Intern
- `Tippi/Core/Notes/NoteSearch.swift` (Suchwörter, Ausschnitt, Hervorhebung), gleiche Logik wie in TippAI. 9 neue Tests, 1010 gesamt.

## [2.46.1] — 2026-11-24

### Behoben
- **Erstes Diktat nach einer Pause dauerte 14–18 Sekunden.** Der Leerlauf-Entlader beendete nach 15 Minuten den lokalen MLX-Server, auch wenn die Diktat-Nachbearbeitung über ihn läuft. Der Neustart (Prozess und 4,4 GB Gewichte) fiel in die Nachbearbeitung und war länger als ein kurzes Diktat. Gemessen am 24.11.: kalt 17,65 s und 13,94 s, warm 1,2–1,6 s. Jetzt bleibt der Server geladen, solange die Nachbearbeitung auf MLX zeigt; die Autovervollständigung wird weiter nach 15 Minuten entladen. Kosten: ca. 4,4 GB Arbeitsspeicher dauerhaft belegt.

### Intern
- `DictationController.postProcessUsesMLX` ist die eine Stelle für „läuft die Nachbearbeitung über MLX?“ (Vorwärmen und Entlader). Hilfetext der Einstellung nennt die Ausnahme.

## [2.46.0] — 2026-11-23

### Neu
- **Stream-Deck-Taste „Letztes Diktat“.** Eine Werkzeug-Taste schreibt das letzte Diktat noch einmal an den Cursor, dasselbe wie ⌃⌥⌘V. In der Stream-Deck-App: Aktion „Werkzeug“ → „Letztes Diktat erneut einfügen“. Das Plugin bekommt den Text nie, es schickt nur den Befehl. Ist die Funktion ausgeschaltet (Einstellungen → Hotkeys), sagt die Taste es. In die mitgelieferten Profile ist sie nicht eingebaut, du ziehst sie selbst auf ein Feld. Nach dem Update das Plugin einmal neu installieren (Einstellungen → Allgemein → Stream Deck → „Plugin installieren …“); Tippi meldet es, wenn das Plugin älter ist.

### Intern
- Neuer Befehl `lastDictation` in der Allowlist (`DeckWire.Action`), Werkzeug-Taste in `DeckLogic.tools`, Symbol `key-lastdictation`, Test dafür (1002 gesamt). Sicherheit: `docs/SECURE-DESIGN-stream-deck.md`.

## [2.45.0] — 2026-11-23

### Neu
- **Letztes Diktat erneut einfügen.** ⌃⌥⌘V schreibt dein letztes Diktat noch einmal an den Cursor der vordersten App, wenn es am falschen Ort gelandet ist oder du das Textfeld verpasst hast. Ab Werk an; Kürzel und Schalter unter Einstellungen → Hotkeys. Der Text bleibt nur im Arbeitsspeicher, höchstens 30 Minuten, nie auf der Platte und nie im Protokoll, und ist beim Beenden von Tippi weg. Nie in ein Passwortfeld, in Terminals einzeilig und ohne Return. Nicht gemerkt werden Sprachnotiz-Diktat und „Antwort per Sprache“.

### Intern
- `LastDictation.swift`: ein Eintrag, 30 Minuten, höchstens 100 000 Zeichen, Hotkey-ID 11, `LastDictationSettings` (Schalter an, ⌃⌥⌘V). 15 neue Tests, 1001 gesamt. Entwurf: `docs/SECURE-DESIGN-letztes-diktat.md`. Einfüge-Test am Developer-ID-Testbuild von Michael am 23.11. als bestanden gemeldet.

## [2.44.0] — 2026-11-22

### Neu
- **Schreibtischgerät.** Tippis Schreibtischgerät (ESP32 mit eigener Tippi-Firmware ab 0.9) zeigt den Diktat-Zustand auf Tippis Gesicht: hört zu, denkt, fertig. Einstellungen → Allgemein → „Schreibtischgerät“, ab Werk aus. Ins Heimnetz geht nur das Zustandswort, nie Text, Ton oder App-Namen. Jede Meldung ist mit einem Schlüssel aus dem Schlüsselbund signiert (HMAC-SHA256), das Gerät lehnt alte und wiederholte Meldungen ab.

### Intern
- `DeskDevice.swift`: folgt `DictationController.state`, Lebenszeichen alle 30 s (das Gerät fällt nach 60 s ohne Meldung in Ruhe zurück), keine Weiterleitungen, Protokoll nur bei geändertem Ergebnis. `tippi.local` wird nur über IPv4 aufgelöst, weil macOS sonst rund 5 s auf eine IPv6-Antwort wartet (gemessen 22.11.: 5,3 s statt 0,18 s). Info.plist: `NSLocalNetworkUsageDescription`, `NSAllowsLocalNetworking`. 986 Tests.

## [2.43.0] — 2026-11-20

### Neu
- **Hängender iCloud-Upload wird sichtbar.** Liegt eine Notiz länger als eine Minute nur auf diesem Mac, zeigt die Leiste unter dem Notiz-Editor in Orange „Nicht in iCloud: n“. Ein Hinweis beim Darüberfahren sagt, was zu prüfen ist. Bisher fiel das nicht auf: Andere Geräte und TippAI sahen die Änderung einfach nicht. Dieselbe Regel wie in TippAI.

### Intern
- `NotesStore.pendingUploadCount` liest `ubiquitousItemIsUploadedKey` alle 30 s, weil ein fertiger Upload kein Dateiereignis für `NotesLiveSync` auslöst. Anlass 2026-11-20: Mobilfunk für iCloud Drive war am iPhone aus. 983 Tests.

## [2.42.1] — 2026-11-20

### Behoben
- **„Port 8080 ist von einem anderen Programm belegt“ nach einem harten Beenden.** Wurde Tippi per `kill` beendet, etwa durch ein Skript, blieb Tippis lokaler MLX-Server zurück und blockierte den Port. Die nächste Tippi meldete ihn dann als fremd, bis man ihn von Hand beendete. Jetzt beendet sich Tippi auch dabei ordentlich und nimmt ihren Server mit. Ein schon verwaister Server wird beim nächsten Start erkannt und ersetzt, auch wenn er über `uvx` gestartet wurde.

### Intern
- SIGTERM läuft über `NSApp.terminate` (`installTerminationSignalHandler`). Auslöser war die 2-Sekunden-Startprüfung in `release.sh`, die die App per `kill` beendet. `owningParentPID` wertet den Elternprozess des `uvx`-Wrappers aus. Am Gerät gemessen: 2.42.0 nach `kill` Exit 143 und ein verwaister Server, mit dem Fix Exit 0 und keiner; eine bestehende Waise wird beim Start ersetzt. 980 Tests.

## [2.42.0] — 2026-11-20

### Neu
- **Antwort per Sprache (Labs, ab Werk aus).** ⌃⌥⌘A drücken oder ein normales Diktat mit „Hey Tippi“ beginnen und sagen, was du antworten willst, etwa „sag zu, dass ich Donnerstag um zehn komme“. Tippi liest die markierte Nachricht, sonst den Text des vorderen Fensters (höchstens die letzten 3.000 Zeichen), und schreibt die Antwort nur mit Tippis eigenem lokalen MLX-Modell, nie mit einem Cloud-Anbieter. Die Antwort steht in der Sprache der Nachricht und hält deren Ton und Förmlichkeit; bei Mails setzt Tippi Gruß und deinen Namen darunter. Eingefügt wird erst nach deinem Klick in der Vorschau: dort kannst du den Text bearbeiten, die Sprache wechseln (DE/ES/EN), neu schreiben lassen (⌘R) oder einfügen (⌘↩). Einschalten unter Einstellungen → Hotkeys, im Diktat-Kasten. Ausprobiert in Apple Mail, Gmail in Helium und WhatsApp.
- **Bereich wählen.** Stimmt der gelesene Kontext nicht, ziehst du in der Vorschau einen Rahmen um die Nachricht. Tippi liest den Text darin per Texterkennung und schreibt die Antwort neu.
- **Stream Deck:** Eine Diktat-Taste kann jetzt die Art „Antwort per Sprache“ haben.
- **Pille:** Mit Live-Text (Parakeet) zeigt sie den Antwortpfeil, sobald „Hey Tippi“ erkannt ist.

### Intern
- Kontext über die Bedienungshilfen: höchstens 0,5 s, 4.000 Knoten, Tiefe 80; zu tiefe Zweige werden übersprungen statt den Durchlauf abzubrechen (Gmail in Helium). Leere Textwerte fallen auf `AXDescription` zurück, Knopfwerte nur in WhatsApp, die WhatsApp-Chatliste blendet ein Spaltenfilter aus. Protokoll nur mit Zahlen, Messpunkt per `defaults write com.tippi.app dictation.reply.measure -bool true`.
- Prüfstand `scripts/antwort-pruefstand.py` liest den Prompt live aus `ReplyByVoice.swift`: Gemma E2B Steuerfälle 8/9, Abnahme 3/5, 0,4 s. Apple Intelligence ist ausgeschlossen, weil es eingeschleusten Anweisungen folgte. Design `docs/SECURE-DESIGN-antwort.md`. 979 Tests.

## [2.41.7] — 2026-11-18

### Behoben
- **Abgeschnittene Antworten von Ollama werden erkannt.** Bricht eine Antwort am Längen-Limit des Modells ab, meldet Tippi das jetzt auch bei Ollama, wie bei allen anderen Anbietern. Bisher setzte Tippi die halbe Antwort ein, als wäre sie fertig. Ältere Ollama-Versionen, die keinen Abbruchgrund schicken, funktionieren wie bisher.

### Intern
- `OllamaProvider.content(from:)` liest `done_reason`; `"length"` → `LLMError.truncated` (Wert aus `ollama/llm/server.go`, `DoneReasonLength`). Neue Tests `OllamaResponseTests` (954 Tests).
- `release.sh` bricht vor dem Build ab, wenn versionierte Dateien geändert sind oder in `Tippi/`, `TippiDeck/`, `TippiTests/` oder `project.yml` neue Dateien liegen (gebaut wird der Arbeitsordner, getaggt der gepushte Commit). `generate_appcast` schreibt Fehler wieder sichtbar, und der Appcast-Eintrag der Version muss eine `sparkle:edSignature` haben. Beides aus dem Code-Audit vom 18.11.

## [2.41.6] — 2026-11-18

### Behoben
- **Ein Tastenkürzel-Feld nimmt nach dem Schließen der Einstellungen nichts mehr auf.** Hast du auf ein Kürzel-Feld geklickt und die Einstellungen geschlossen, ohne eine Taste zu drücken, wartete das Feld weiter. Die nächste ⌘-Kombination in einem anderen Tippi-Fenster, etwa ⌘V in den Notizen, wurde dann als neues globales Kürzel gespeichert. Jetzt endet die Aufnahme mit dem Fenster, beim nächsten Öffnen steht das Feld wieder auf dem alten Kürzel. Gilt auch für das Feld der Sondertaste.

### Intern
- `RecorderMonitorStore.releaseOnClose(of:)` am Einstellungsfenster (es wird beim Schließen nur versteckt, `onDisappear` feuert nicht); `release()` meldet `didRelease`, beide Rekorder-Felder setzen ihre Anzeige zurück. Gefunden im Code-Audit vom 18.11., Testfassung von Michael geprüft (951 Tests).

## [2.41.5] — 2026-11-18

### Behoben
- **Emoticons zerschneiden keine Wörter mehr.** `XD` wurde sofort umgewandelt, auch als Anfang eines Wortes: aus `XDG_CONFIG_HOME` wurde `😆G_CONFIG_HOME`. Emoticons, die auf einen Buchstaben enden (`XD`, `:D`, `T_T` …), wandelt Tippi jetzt erst um, wenn danach ein Leerzeichen oder Satzzeichen folgt. Für `:o` und `:p` galt das schon.
- **Emoji-Kürzel greifen nicht mehr mitten im Code.** Aus `value(for:key:)` wurde `value(for🔑)`. Steht direkt vor dem ersten Doppelpunkt ein Buchstabe oder eine Ziffer, bleibt der Text jetzt, wie er ist. `:rakete:` nach einem Leerzeichen, einer Klammer oder einem Emoji funktioniert wie bisher.

### Intern
- `EmoticonMatcher.needsTrailingBoundary` gilt für jedes Emoticon mit Buchstaben am Ende, `EmojiInlineMatcher.candidate` prüft die Grenze vor dem öffnenden Doppelpunkt. Gefunden im Code-Audit vom 18.11. (948 Tests).
- `bump-version.sh --commit` nimmt das Stream-Deck-Manifest mit in den Commit (blieb bei 2.41.4 liegen).

## [2.41.4] — 2026-11-18

### Behoben
- **Autovervollständigung liefert nach dem Start von Tippi wieder Vorschläge.** Seit 2.41.0 startete Tippi den lokalen MLX-Server für die Vorschläge nur noch nach einer Leerlauf-Pause, nicht mehr nach dem Start der App. Ohne das Labs-Rechenwerk kamen dann keine Vorschläge. Einen Server, den du in den Einstellungen mit „Server stoppen“ anhältst, startet Tippi weiterhin nicht von selbst.

### Intern
- `MLXServerManager.stoppedByUser` (nur im Speicher) statt `unloadedForIdle` als Bedingung in `AutocompleteController.shouldStartOwnServer`. Regression aus `7bda155`, gefunden im Code-Audit vom 18.11. Neue Tests `AutocompleteServerStartTests` (947 Tests).

## [2.41.3] — 2026-11-18

### Verbessert
- **Diktat-Zeiten in der Konsole nachlesbar.** Tippi schreibt Start, Ende und die Dauer der Glättung jedes Diktats jetzt ins Systemprotokoll (App „Konsole“, Kategorie `dictation`). Das hilft bei der Fehlersuche, wenn ein Diktat langsam war. Der diktierte Text selbst steht dort nicht, Fehlermeldungen sind geschwärzt.

### Intern
- Diktat-Meldungen über `Logger` (Kategorie `dictation`) statt `NSLog`. NSLog-Zeilen der installierten Release-App landeten weder im gespeicherten Protokoll noch in `log stream` (gemessen 18.11.; die Testläufe zeigten sie im Stream), Diktat- und Glättungszeiten waren im Nachhinein nicht lesbar. Zahlen, Zeiten, Anbieter- und Modusnamen öffentlich, Fehlertexte ausdrücklich privat (eine Fehlerantwort kann Diktattext enthalten). Lesen: `log show --predicate 'subsystem == "com.tippi.app" AND category == "dictation"'`.

## [2.41.2] — 2026-11-18

### Verbessert
- **Glättung mit dem lokalen Modell auch nach langen Diktaten schnell.** Bisher wurde das lokale Modell (MLX) nur zu Beginn der Aufnahme geweckt. Nach 30 Sekunden Sprechen war es wieder abgekühlt, und die Glättung brauchte danach 0,6 bis 1 Sekunde länger, nach einer Minute rund 1,6 Sekunden. Jetzt hält Tippi das Modell während der ganzen Aufnahme wach. Gilt für die Glättung und für Diktat-Modi, die das lokale Modell nutzen. Mit Cloud-Anbietern ändert sich nichts.

### Intern
- `DictationController+KeepWarm.swift`: `MLXProvider.prime` alle 2 s während `.recording`, immer nur einer gleichzeitig, Abbruch beim Ende der Aufnahme oder wenn ein Weckruf scheitert (kein Server-Neustart im 2-s-Takt). `prime` meldet jetzt Erfolg als `Bool`. Gemessen 16.11. (Mac mini, gemma-4-e4b-it-4bit): +0,63 s / +0,97 s nach 30 s Pause bei intaktem Prompt-Cache; ein warmer Weckruf kostet ~0,3 s (18.11.). Auslöser: Koe-Abgleich vom 14.11.

## [2.41.1] — 2026-11-17

### Neu
- **Neue Symbole für das Stream-Deck-Plugin.** Alle Tasten und Drehregler haben ein einheitliches Aussehen bekommen: dunkle Glasfläche, klare weiße Linien, ein ruhiges Leuchten von oben. Der Diktat-Zustand bleibt auf einen Blick erkennbar: roter Punkt beim Aufnehmen, drei Punkte beim Schreiben, abgeblendet, wenn Diktat nicht bereit ist. Der Tastentitel steht oben und überdeckt das Zeichen nicht. Nach dem Update meldet Tippi unter Einstellungen → Allgemein → Stream Deck, dass das Plugin älter ist – dort „Plugin installieren“ wählen. Tasten, denen du selbst ein Bild zugewiesen hast, behalten es.

### Intern
- Symbole kommen aus dem Glas-Generator des Maintainers, `tools/deck-icons.swift` entfernt. `StreamDeckTests` (16) grün.

## [2.41.0] — 2026-11-17

### Neu
- **Tippi auf dem Stream Deck.** Ein eigenes Plugin für Elgatos Stream Deck (Stream Deck +, Neo und alle anderen Modelle): Diktat starten und stoppen oder halten zum Sprechen, Diktat für Mails, Sprachnotiz, einen Prompt direkt auf die Auswahl anwenden (auch deine eigenen), Tippi öffnen, Übersetzen, Emoji, Notizen, Schnellnotiz, Text vom Bildschirm, Passwort, Pause, Autovervollständigung und Diktatsprache. Am Stream Deck + wählt ein Drehregler den Diktat-Modus und zeigt den Mikrofonpegel, ein zweiter blättert durch die Prompts. Jede Taste zeigt ihren Zustand (bereit, nimmt auf, schreibt). Fertige Profile für Stream Deck + und Neo mit zwei Seiten werden mitinstalliert. Einschalten unter Einstellungen → Allgemein → Stream Deck, dort auch „Plugin installieren“.

### Sicherheit
- **Stream Deck nur über ein geprüftes Plugin.** Ab Werk aus; aus heißt, Tippi öffnet gar keinen Zugang. Eingeschaltet nimmt Tippi Befehle nur von seinem eigenen, mit Developer ID signierten Plugin an, und nur, wenn Elgatos Stream-Deck-App es gestartet hat. Ein selbst gestartetes Plugin wird abgelehnt. Es gibt nur eine feste Liste von Befehlen, die auch per Kürzel oder Menü gehen; nichts davon fügt fremden Text ein. Ans Stream Deck gehen nur Zustand, Pegel und Prompt-Namen, nie markierter Text, Diktat oder Ergebnis. Entwurf: `docs/SECURE-DESIGN-stream-deck.md`.
- **Fremde MLX-Server bleiben unberührt.** Tippi übernimmt und beendet nur noch den MLX-Server, den es selbst gestartet hat. Läuft auf dem Port ein Server einer anderen App, meldet Tippi das, statt ihn zu beenden.
- **Cloud-Anbieter folgen keinen Weiterleitungen mehr.** Sonst wäre der API-Schlüssel mitgegangen. Antworten sind auf 8 MB begrenzt.
- **Whisper-Modelle werden mit Prüfsumme geladen** (feste Fassung, SHA-256 geprüft).
- **Passwortfelder werden nie erfasst**, auch nicht über die Bedienungshilfen. Ein erzeugtes Passwort verlässt die Zwischenablage auch, wenn Tippi vorher beendet wird.

### Behoben
- **Lokale Modelle geben den Speicher wieder frei.** Nach 15 Minuten ohne Nutzung entlädt Tippi das lokale Modell und stoppt den selbst gestarteten MLX-Server (neue Einstellung, ab Werk an). Der nächste Gebrauch lädt es wieder.
- **Eine gerade ladende Notiz verschwindet nicht mehr kurz** aus der Liste.
- **Zurückgehaltenes Einfügen meldet sich**, und der Hinweis sagt, dass die vorherige Zwischenablage ersetzt wurde.

### Intern
- Code-Audit vom 17.11.2026: Funde 2 und 7 sowie die Niedrig-Liste (6, 9–14, 17–20). 0 eigene Compiler-Warnungen.
- 944 Tests grün (neu: `StreamDeckTests`, `AuditNiedrigTests`).

## [2.40.2] — 2026-11-17

### Behoben
- **Klick in eine hängende App friert Tippi nicht mehr sekundenlang ein.** Mit eingeschalteter Auswahlleiste fragte Tippi nach jedem Mausklick die angeklickte App ab und wartete bis zu 2 Sekunden je Abfrage. Bei aktiver Autovervollständigung stockte in der Zeit auch das Tippen in allen Apps. Jetzt höchstens rund eine Sekunde, und eine nicht antwortende App wird nur alle 5 Sekunden erneut gefragt.

### Sicherheit
- **Lokales MLX läuft mit fester Umgebung.** Der MLX-Server und die MLX-Installation laufen als Unterprogramme mit Tippis Rechten (Bedienungshilfen, Mikrofon). Sie übernahmen bisher alle Umgebungsvariablen. So hätte ein Programm, das schon auf dem Mac läuft, ohne Rückfrage eigenen Code einschleusen können. Jetzt bekommen sie nur Suchpfad, Benutzerordner, Sprache, Proxy und die Hugging-Face-Einstellungen. Die Installation startet `brew` und `uv` direkt, ohne Shell.

### Intern
- 3 neue Tests (`AuditFund4und5Tests`), 899 grün. Grundlage: Code-Audit vom 17.11.2026, Funde 4 und 5.

## [2.40.1] — 2026-11-17

### Behoben
- **Notizen gehen bei zwei Macs nicht mehr verloren.** Wurde die erste Zeile derselben Notiz auf zwei Macs kurz nacheinander geändert (oder auf einem davon offline), entstanden zwei Dateien derselben Notiz, und Tippi löschte eine davon endgültig. Jetzt bleibt jede abweichende Fassung als eigene Notiz erhalten (Konfliktkopie). Beide Macs legen dieselbe Kopie an, keine doppelte. Gelöscht wird nur noch eine exakt gleiche Datei oder die eigene Vorgängerfassung beim Umbenennen.
- **Autovervollständigung: Vorschläge stauen sich nicht mehr.** Eine beim Weitertippen überholte Anfrage rechnete den ganzen Text noch durch, bevor die nächste drankam. Gemessen kamen so sechs Anfragen auf einmal zurück, die längste nach 14,8 Sekunden. Überholte Anfragen brechen jetzt sofort ab.

### Intern
- 8 neue Tests (`NoteConflictCopyTests`), 896 grün. Grundlage: Code-Audit vom 17.11.2026.

## [2.40.0] — 2026-11-16

### Geändert
- **Das Prompt-Popup (⌥⌘T) hat das Design der App-Familie.** Feste Karte statt Glas, Hinweiszeile „Prompt wählen oder tippen“ statt Titel und Schließen-Knopf, Prompt-Zeilen in Plus Jakarta Sans ohne Symbole, die gewählte Zeile mit Akzent-Tönung statt voller Blau-Fläche. Die Schnellaktionen nutzen nur noch die Akzentfarbe statt sechs Kategoriefarben. Tastatur unverändert (1–9, Pfeile, Return, Esc, Tippen zum Filtern).
- **Emoji-Vorschlag und -Auswahl, Auswahl-Leiste, Toast, Aufnahme-Anzeige, Übersetzen-Fenster und die Sprachsteuerung im Popup folgen demselben Design.** Listen und Fenster sind feste Karten, Pille und Leiste getöntes Glas mit Rand und Schatten. Schrift Plus Jakarta Sans, Auswahl mit Akzent-Tönung, Aufnahme und Fehler in den Statusfarben der Familie statt Systemrot und -orange. Der graue Vorschlag beim Autovervollständigen bleibt bewusst unverändert.

### Intern
- Bild-Testkopie: `tippictl snapshot popupvoll` zeigt das Popup samt Schnellaktionen, dazu `emojivorschlag`, `emojipicker`, `auswahlleiste`, `uebersetzenbild`, `toast`, `aufnahme`, `korrektur`, `popupsprache` und `vorschlag` (feste Demo-Inhalte).
- Bild-Testkopie: `tippictl snapshot popup` zeigt das Prompt-Popup (⌥⌘T) mit den eingebauten Prompts, nie mit eigenen Prompts (für Website-Bilder).
- `scripts/unregister-build-copies.sh` + `make unregister-builds`: meldet Build- und Testkopien bei LaunchServices ab, damit `tippi://` nur die installierte App öffnet; läuft am Ende von `release.sh`. Am 14.11. dreimal von Hand nötig. Gemessen: Kopie angemeldet (2 Besitzer von `tippi:`) → Skript → 1.

## [2.39.2] — 2026-11-14

### Behoben
- **Das Schnellnotiz-Fenster landet nicht mehr unter dem Bildschirmrand.** Auf einem MacBook mit Notch öffnete es sich bei der Sprachnotiz außerhalb des Bildschirms: offen, aber unsichtbar. Gemessen lag es mit dem oberen Rand bei 973 Punkten auf einem 956 Punkte hohen Bildschirm. Liegt das Menüleisten-Symbol auf keinem Bildschirm, öffnet es jetzt oben in der Mitte, und es wird immer ganz in den sichtbaren Bereich geschoben.

### Geändert
- **Sprachnotiz: Das Fenster bleibt offen.** Nach dem zweiten ⌃⌥⌘N schließt es sich nicht mehr. Der Text erscheint gleich unten in „Eingang“, du kannst weiterschreiben, Esc schließt das Fenster. Gespeichert wird wie beim Tippen.

### Intern
- Messpunkt `Logger` Kategorie `quick-notes` (nur Zustände): zeigte, dass das Fenster offen stand und vom eigenen zweiten Druck geschlossen wurde. Diktat geht bei offenem „Eingang“ direkt in dessen Editor (`InboxNote.appendLive`, Einfügung mit Undo, Autosave des Editors), sonst wie bisher über den Speicher. 884 Tests (2 neue).

## [2.39.1] — 2026-11-14

### Behoben
- **Sprachnotiz zeigt jetzt ihr Fenster.** Beim ersten ⌃⌥⌘N nach dem Start lief nur die Aufnahme, das Schnellnotiz-Fenster blieb weg, weil Tippi die Notizen erst beim ersten Zugriff lädt. Jetzt lädt Tippi sie schon beim Start, wartet beim Kürzel kurz darauf und legt „Eingang“ gleich zu Beginn an, damit das Fenster einen Reiter hat. Der Text kam auch vorher an.

### Intern
- `AppDelegate.showInboxPanel` (wartet bis 3 s auf `NotesStore.hasLoaded`, nur solange die Sprachnotiz-Aufnahme läuft), `InboxNote.ensure`. 882 Tests (1 neuer).

## [2.39.0] — 2026-11-14

### Neu
- **Sprachnotiz per Kürzel.** ⌃⌥⌘N zeigt deine Schnellnotizen schwebend über allen Fenstern, auch über einem Video im Vollbild, und startet sofort das Diktat. Nochmal ⌃⌥⌘N beendet die Aufnahme, der Text steht dann mit Datum und Uhrzeit unten in der Notiz „Eingang“. Tippi legt sie beim ersten Mal an; sie belegt keinen der drei Schnellnotiz-Plätze. Das Kürzel änderst du unter Einstellungen → Hotkeys.
- **Transparenz-Regler fürs Schnellnotiz-Fenster.** Unten im Fenster stellst du ein, wie durchsichtig es ist.

### Behoben
- **Zwischenablage-Verläufe nehmen Tippis Rückgabe nicht mehr als neue Kopie auf.** Nach dem Einfügen, Diktieren oder Lesen der Markierung legt Tippi deinen vorherigen Inhalt zurück in die Zwischenablage. Zwischenablage-Verläufe wie Gnotchi oder Maccy hielten das für eine neue Kopie: Gelöschte Einträge kamen zurück, und was du in einer ausgeschlossenen App oder während einer Pause kopiert hattest, landete doch im Verlauf. Tippi markiert den zurückgelegten Inhalt jetzt als „vorübergehend“, der Inhalt selbst bleibt gleich. Einzige Ausnahme: Kopierst du etwas und löst Tippi in derselben halben Sekunde aus, sieht der Verlauf diese Kopie nicht.

### Intern
- `PasteboardSnapshot.restore` setzt an jedem Element `org.nspasteboard.TransientType`. Design: `docs/SECURE-DESIGN-clipboard-restore.md`. Gemessen gegen Gnotchi 0.26.1 (echter `ClipboardLink.tick()`, benannte Zwischenablage, Tippis Ablauf nachgebaut): vorher alle drei Fälle im Verlauf, mit Markierung keiner. Maccy lässt `.transient` laut Quellcode aus (`Maccy/Clipboard.swift:27–30`), nicht am Gerät gemessen.
- Sprachnotiz: `DictationSource.inbox`, `InboxNote` (Suche per Titel, Rückfall in die Zwischenablage statt Überschreiben), `NotesStore.hasLoaded`, Schwebe-Modus im Schnellnotiz-Panel, Kürzel-ID 9. Design: `docs/SECURE-DESIGN-sprachnotiz.md`.
- 881 Tests (11 neue).

## [2.38.0] — 2026-11-13

### Neu
- **Datei-Aufgaben aus Porter.** Nutzt du Porter, zeigt das Notizfenster unten in der Liste den Abschnitt „Datei-Aufgaben“: die offenen Aufgaben, die du in Porter an Dateien und Ordner gehängt hast, die neueste zuerst. Ein Klick öffnet die Datei in Porter, ohne Porter zeigt Tippi sie im Finder. Tippi liest Porters Liste in iCloud Drive nur und ändert sie nie; abhaken und bearbeiten geht in Porter. Wer Porter nicht nutzt, sieht den Abschnitt nicht.

### Intern
- Neu: `Tippi/Core/Notes/PorterFileTasks.swift` (liest `iCloud Drive/Porter/Notizen.json` koordiniert, abseits des Hauptthreads, höchstens 5 MB; Schlüssel nur `~`, `~/…` oder absolut; öffnet nur mit Porter oder im Finder, ein laufendes Porter zuerst), `Tippi/UI/Notes/FileTasksSection.swift`. Design: `docs/SECURE-DESIGN-datei-aufgaben.md`.
- Bild-Testkopie: `tippictl snapshot dateiaufgaben` mit festen Demo-Zeilen.
- Sichttest: Lief Porter aus einem anderen Ordner, startete der Klick ein zweites Porter aus `/Applications`; behoben und gegengeprüft.
- 870 Tests (12 neue, Beispielliste aus Porters eigenem Encoder).

## [2.37.0] — 2026-11-13

### Neu
- **Ruhigere, lebendigere Bedienelemente.** Die Leiste beim Markieren von Text zeigt unter dem Zeiger einen weichen Schatten, der von Symbol zu Symbol gleitet, und ein gedrücktes Symbol federt kurz nach. Die Reiter der Schnellnotizen sind jetzt eine Pille, die beim Wechsel zum neuen Reiter gleitet und sich dabei leicht dehnt. Dieselbe Optik bekommen Porter, TippAI, Gnotchi und Kalli.

### Intern
- Neue Datei `Tippi/UI/GlassEffects.swift` (gleich in TippAI und Gnotchi): `SlidingPicker` (Pille auf zwei Federn, vordere Kante straff, hintere weich), `glassGhostHost`/`glassGhostItem` (gleitender Hover-Schatten), `GlassPressStyle`. Vorbild Porter 0.6 bzw. vividsites „Tab Indicator“ und „Liquid Glass Pill“.
- Metal-Toolchain auf dem MacBook nachinstalliert (mlx-swift braucht sie zum Bauen).
- 858 Tests (2 neue).

## [2.36.0] — 2026-11-12

### Neu
- **Schnellnotizen von anderen Apps aus öffnen.** Die Adresse `tippi://schnellnotiz` öffnet das Schnellnotiz-Fenster unter dem Tippi-Symbol, genau wie ein Klick darauf. Ist keine Schnellnotiz markiert, öffnet sich das Notizfenster. Porter nutzt das für seinen Notizen-Knopf. Die Adresse kann nichts anderes und nimmt keinen Text an.

### Behoben
- Diktatkorrekturen setzen ein sicher erkanntes und bestätigtes Textfeld voraus. „Korrektur merken“ zeigt die Wortgruppe vor Anwendung bereits gemerkter Regeln. Satzzeichen und gleich geschriebene Unicode-Varianten werden berücksichtigt. Ein abgelaufener Timer kann kein neueres Diktat löschen.

### Intern
- `CFBundleURLTypes` mit Schema `tippi`; `AppDelegate.application(_:open:)` gibt jede URL an `TippiURLCommand.parse` (Allowlist: nur `tippi://schnellnotiz`, keine Query, kein Fragment, kein weiterer Pfad). Abgelehntes wird ohne URL-Inhalt protokolliert. Design: `docs/SECURE-DESIGN-url-schema.md`.
- `QuickNotesPopoverController.open(relativeTo:)` öffnet nur, schließt nie, damit wiederholte Aufrufe nicht flackern.
- Diktatkorrekturen: direktes Schreiben über Bedienungshilfen ins zum Diktatende erfasste Feld (`TextInsertion+DictationCorrection.swift`), wirkungslos → bisheriger Einfügeweg ohne Korrektur, unklar → kein zweites Einfügen.
- Geprüft am Developer-ID-Testbuild: Kaltstart über `tippi://schnellnotiz` → Panel nach rund 2,5 s, zweiter Aufruf lässt es offen, `tippi://einstellungen` wird abgelehnt.
- 856 Tests (7 neue).

## [2.35.0] — 2026-11-12

### Neu
- **Korrektur merken.** Wenn Tippi immer wieder „Google Fonds“ statt „Google Fonts“ schreibt, kannst du diese Korrektur für künftige Diktate speichern. Schalte die Funktion unter „Wörterbuch & Snippets → Eigene Wörter“ ein und wähle nach dem Diktat im Tippi-Menü „Korrektur merken …“. Tippis Regeln bleiben auf diesem Mac und lassen sich bearbeiten oder löschen.

### Sicherheit
- Sparkle für App-Updates auf mindestens 2.10.1 aktualisiert. Damit sind GHSA-hg88-v3cw-3qrh und GHSA-g3hp-f6mg-559v behoben.

### Intern
- 849 Tests. Zusätzlich zwei synthetische Diktate mit Parakeet Ultra in einer isolierten App-Fassung geprüft: vor der bestätigten Regel „Google Fonds“, danach „Google Fonts“.

## [2.34.0] — 2026-11-09

### Neu
- **Schnellnotizen in der Menüleiste.** Markiere im Notizfenster bis zu drei Notizen per Rechtsklick → „Als Schnellnotiz markieren“. Ein Klick auf das Tippi-Symbol in der Menüleiste öffnet sie dann als Tabs, direkt zum Schreiben, ohne das Notizfenster. Das gewohnte Menü kommt per Rechtsklick auf das Symbol oder über „⋯“ unten im Fenster. „Im Notizfenster öffnen“ springt zur gewählten Notiz, über den Griff unten rechts machst du das Fenster größer. Ohne markierte Notiz öffnet der Klick wie bisher das Menü.

### Behoben
- **Die Freigabe-Liste heißt ab macOS 27 „Gerätesteuerung und Datenzugriff“.** Einrichtung, Fehlermeldungen, Hilfe und der Tab Berechtigungen nennen jetzt den Namen, den dein macOS zeigt. Vor macOS 27 bleibt es „Bedienungshilfen“. Die falsche Angabe „ab macOS 26“ ist weg.
- Die Scrollleiste im Notiz-Editor erscheint nur noch beim Scrollen.

### Intern
- `QuickNotesView.swift`: randloses, nicht aktivierendes Panel (Muster `TranslateQuickPanel`), deckende Textfläche, Glas nur in Tab- und Fußleiste (Design-Regel G1). Markierungen als geordnete UUID-Liste im iCloud-KVS (`notes.quickNoteIDs.v1`, höchstens 3, gelöschte Notizen geben ihren Platz frei), Größe in `notes.quickNotes.size.v1`.
- Menüleisten-Symbol: Das Menü hängt nicht mehr fest am `NSStatusItem`. Linksklick → Panel, Rechts- oder control-Klick → Menü.
- Bild-Testkopie: `tippictl snapshot schnellnotizen` zeigt Demo-Texte aus einem eigenen Speicher, nie echte Notizen.
- Website: Impressum und Datenschutz mit neuer Anschrift.
- 846 Tests (8 neue für Schnellnotizen).

## [2.33.1] — 2026-11-05

### Behoben
- **Tippi funktioniert jetzt in Helium, Edge und anderen Chromium-Apps.** Diese Browser und Electron-Apps (z. B. die Claude-App) geben ihre Bedienungshilfen-Daten erst heraus, wenn ein Programm sie anfordert. Vorher sah Tippi dort kein Textfeld: keine Auswahlleiste, kein Prompt-Fenster, keine Autovervollständigung. Tippi fordert die Daten jetzt selbst an, einmal je App-Start, du musst in Helium nicht mehr `chrome://accessibility` einschalten. In den ersten zwei Sekunden nach dem ersten Zugriff kann das Feld noch leer wirken.
- **Einfügen aus dem Prompt-Fenster kam in Helium nicht an.** Das ⌘V, das Tippi sendet, ignoriert Helium dort. Kommt der Text nicht an, löst Tippi jetzt „Einsetzen“ über das Bearbeiten-Menü der App aus. Der Menüpunkt wird am Tastenkürzel erkannt, nicht am Namen, funktioniert also in jeder Sprache.

### Intern
- `ChromiumAccessibility.swift`: `wake(_:pid:)` setzt `AXManualAccessibility` (Electron) und, wenn die App es ablehnt (−25205, Helium), `AXEnhancedUserInterface` nur bei erkannten Chromium-Apps (`Helper (Renderer)` im Bundle); einmal je Prozess, Aufruf hinter jedem `AXUIElementCreateApplication`. Messpunkt `category == "capture"`, Zeile `ax wake`.
- `TextInsertion+PasteCheck.swift`: `pasteViaMenu(pid:)` (Kürzel Befehlstaste+V, `AXPress`), Rückfall nach `notLanded`; `logPasteState` schreibt vorderste App, Markierung und gehaltene Modifier vor dem ⌘V. Ursache des ignorierten Tasten-⌘V in Helium ungeklärt.
- `insertViaClipboard(_:into:restoring:of:)` setzt die Markierung vor dem Einfügen neu (kein Effekt in Helium, bleibt als gleicher Weg wie `pasteFormatting`).
- Gemessen am 05.11. in Helium, Edge und der Claude-App; Chrome und Obsidian nicht.
- 834 Tests (keine neuen: die Wege hängen an echten Apps und sind am System gemessen).

## [2.33.0] — 2026-10-30

### Neu
- **Das Update-Fenster zeigt, was neu ist.** Bietet Tippi ein Update an, stehen die Neuerungen der Version jetzt direkt im Fenster, ohne Umweg über die Website.
- **„Kontrast erhöhen“ gilt auch in Tippi.** Ist in den Systemeinstellungen unter Bedienungshilfen → Anzeige „Kontrast erhöhen“ an, nutzt Tippi für Akzente, Text und Statusfarben kräftigere Farben (Kontrast mindestens 7 : 1, Rahmen 3 : 1). Ohne den Schalter bleibt alles wie bisher.
- **Symbol-Knöpfe haben Namen.** 14 Knöpfe, die nur ein Symbol zeigen (z. B. Kürzel bearbeiten und löschen, Schritte einer Kette verschieben, Suche leeren), nennen VoiceOver jetzt, was sie tun, und zeigen beim Darüberfahren einen Hinweis.

### Behoben
- **Ersetzen in Apple Mail kam manchmal nicht an.** Mail lässt Tippi den Text nicht direkt austauschen, deshalb fügt Tippi dort über die Zwischenablage ein. Das ⌘V kam manchmal zu früh, bevor Mail das Schreibfeld wieder bereit hatte: Das Fenster schloss sich, und nichts passierte. Tippi wartet jetzt bis zu einer Sekunde auf das Schreibfeld und prüft danach, ob der Text angekommen ist. Erst dann legt es deine alte Zwischenablage zurück. Kommt der Text nachweislich nicht an, bleibt er in der Zwischenablage und Tippi sagt es dir („Einfügen kam nicht an“), mit ⌘V holst du ihn dann selbst. Gilt für alle Apps, in die Tippi über die Zwischenablage einfügt.

### Intern
- `TextInsertion+PasteCheck.swift`: `preparePasteTarget` (bis 1 s auf ein fokussiertes Element mit `kAXSelectedTextRange`), `awaitPasteEffect` (bis 1 s auf eine Änderung von `kAXValue`), `pasteOutcome` (`landed`/`notLanded`/`unknown`; nur ein lesbarer, unveränderter Wert zählt als nicht angekommen). Ohne lesbaren Wert wird die Zwischenablage nach 1 s statt 0,4 s zurückgelegt. Messpunkt `category == "insert"`, Zeile `paste check` mit Wartezeit, Rolle und Ergebnis, ohne Text. Anlass: Im Protokoll vom 30.10. liefen alle 9 Ersetzen-Versuche in Mail über diesen Weg, Erfolg und Fehlschlag sahen gleich aus.
- `scripts/release-notes.py`: macht aus dem CHANGELOG-Abschnitt der Version (ohne „Intern“) ein HTML neben dem Archiv, `generate_appcast --embed-release-notes` bettet es in den Appcast ein.
- `FamilyTheme`: `Color(light:dark:)` kennt `lightHC`/`darkHC` (`NSWorkspace.accessibilityDisplayShouldIncreaseContrast`).
- Testkopie mit Befehlskanal (`BildKopie`, Kennung `dev.mwlr.tippi.bild`, nur Debug-Build): Bildschirmfotos einzelner Einstellungs-Reiter für Doku, ohne Hotkeys, Diktat, iCloud und Sparkle.
- `scripts/diktat-pruefstand.py`: Vorrede und Anführungszeichen um die Antwort zählen als Fehler.
- 834 Tests (12 neu).

## [2.32.1] — 2026-10-28

### Geändert
- **Claude Haiku 5.5 ist jetzt der Standard für Anthropic.** Wer bei Anthropic kein eigenes Modell gewählt hat, bekommt ab jetzt Haiku 5.5 statt Haiku 4.5. Haiku 5.5 ist günstiger und kaum langsamer (gemessen 0,85 s statt 0,67 s pro Diktat). Wer Haiku 4.5 ausdrücklich gewählt hat, behält es. Es bleibt wählbar, solange Anthropic es anbietet.
- **Diktat-Bereinigung entfernt „also“ und „genau“ als Füllwörter.** Am Satzanfang oder -ende fallen sie jetzt weg, „genau das“ oder „genau richtig“ bleibt stehen. Bisher ließ Haiku 5.5 sie oft stehen, Haiku 4.5 ein „Genau,“ am Satzanfang. Gilt für alle Anbieter, sofern du den Bereinigungs-Prompt nicht selbst geändert hast.

### Intern
- `scripts/diktat-pruefstand.py`: prüft die Diktat-Bereinigung (`defaultPostProcessPrompt`, live aus dem Code) mit 12 Steuer- und 6 verdeckten Abnahmefällen (`scripts/diktat-pruefstand-abnahme.json`), Anfrage wie `AnthropicProvider`. Grund: `modell-pruefstand.py` prüft nur die eingebauten Prompts und stand bei beiden Haiku-Modellen auf 20/20, obwohl Haiku 5.5 beim echten Diktat Füllwörter stehen ließ. Ergebnis 2026-10-28: Haiku 5.5 zweimal 18/18, Haiku 4.5 17/18 (schrieb „punkt acht“ klein).

## [2.32.0] — 2026-10-27

Diktat-Modi: Halte zur Diktat-Taste eine Zusatztaste, und dein Diktat kommt gleich verbessert, entschärft oder mit Emojis an. Dazu ist das Diktat mit lokaler KI wieder schnell und passt sich dem Text am Cursor an.

### Neu
- **Parakeet Ultra zur Auswahl.** Einstellungen → Diktat → Sprach-Engine → Parakeet-Modell: neben v3 gibt es jetzt Parakeet Ultra, ein von Moondream nachtrainiertes v3 (gleich schnell, laut den Messungen der Hersteller weniger Fehler; in unserem eigenen Test mit acht deutschen Sätzen war es nicht besser als v3). Standard bleibt v3. Ultra wird erst geladen, wenn du es auswählst und auf „Jetzt herunterladen“ klickst oder diktierst (rund 630 MB); v3 bleibt auf dem Mac, du kannst jederzeit zurück. Die Live-Vorschau nutzt das gewählte Modell. Die Meldung nach dem Diktat nennt das Modell.
- **Diktat passt sich dem Text am Cursor an.** Diktierst du mitten in einen Satz, setzt Tippi ein Leerzeichen, wo die Wörter sonst aneinanderkleben, schreibt „und“ oder „dann“ klein statt groß und lässt den Punkt weg, wenn dein Satz danach weitergeht. Am Satzanfang beginnt das Diktat groß. Feste Regeln ohne KI, es ändern sich nur Anfang und Ende des Diktats. Gilt auch in Tippis Notizen. Nie in Passwortfeldern, Terminals und Code-Editoren. Wo eine App ihren Text nicht zeigt, bleibt das Diktat unverändert. Ab Werk an, abschaltbar unter Einstellungen → Diktat → „Diktat passend zum Text am Cursor einfügen“.
- **Diktat landet nicht mehr im falschen Feld derselben App.** Klickst du, während Tippi noch umwandelt, in ein anderes Feld (in Mail etwa vom Text in den Betreff), fügt Tippi nicht dort ein, sondern legt das Diktat in die Zwischenablage und sagt es dir. Bisher prüfte Tippi nur, ob noch dieselbe App vorne ist. Ins richtige Feld klicken, solange du noch sprichst, geht weiter. Kann eine App ihr Feld nicht beschreiben, fügt Tippi ein wie bisher.
- **Apple Intelligence als Anbieter.** Ab macOS 26 kann Tippi Apples eigenes Modell direkt auf dem Mac nutzen: nichts zu installieren, kein Schlüssel, dein Text verlässt den Mac nicht. Unter Einstellungen → Anbieter steht, ob es bereit ist oder was fehlt (zum Beispiel „Apple Intelligence ist aus“ mit dem Weg in die Systemeinstellungen). Im Test auf dem Mac mini hat es Diktate in 0,5 bis 1,3 Sekunden bereinigt und Emojis gut gesetzt. Bei „Dampf ablassen“ und „Verbessern“ hat es Inhalte erfunden. Dafür besser ein Cloud- oder MLX-Modell nehmen.
- **Diktat-Modi.** Halte zur Diktat-Taste (Art „Einzelne Sondertaste“) eine Zusatztaste, und Tippi wendet nach dem Sprechen gleich einen Prompt auf deinen Text an, bevor er eingefügt wird. Ab Werk: ⇧ = Verbessern (die Diktat-Bereinigung, auch wenn sie sonst aus ist), ⌃ = Dampf ablassen, ⌘ = Emojis einfügen, die andere ⌥ Option-Taste (bei rechter ⌥ als Diktat-Taste die linke) = frei. fn gibt es nicht, weil sie auf externen Tastaturen nicht nutzbar ist. Jeden Platz kannst du unter Einstellungen → Hotkeys beim Diktat mit einem beliebigen mitgelieferten oder eigenen Prompt belegen oder leeren, alles zusammen mit „Diktat-Modi“ abschalten. Die Aufnahme-Anzeige zeigt den Modus. Die Idee stammt aus Blitztext.

### Behoben
- **Diktat mit lokaler KI wartete bis zu 20 Sekunden.** Nach einer längeren Pause hatte macOS das lokale MLX-Modell aus dem Speicher geräumt, und die KI-Nachbearbeitung musste es erst nach dem Sprechen zurückholen (gemessen: 20,6 s für zwei Zeilen). Tippi bereitet das Modell jetzt schon vor, während du sprichst: Es holt das Modell zurück und liest den Bereinigungs-Prompt vorab ein. Danach dauerte die Nachbearbeitung 0,6 s statt 3,1 s.

### Intern
- `AppleIntelligenceProvider` (id `apple`, ein Preset `system`) über `AppleIntelligenceModel` (FoundationModels, schwach gelinkt, alles hinter `@available(macOS 26)`): eine Sitzung pro Anfrage, Inhaltsfilter `permissiveContentTransformations` (mit Apples Standardfilter wurden 2 von 3 „Dampf ablassen“-Texten abgelehnt), Diktat-Hinweis 0.1 → `greedy`, sonst Temperatur 0.3. Kein `maximumResponseTokens`, damit nie eine halbe Antwort zurückkommt; ein volles Kontextfenster wirft „Text zu lang“ (gemessen, auch wenn es erst beim Schreiben der Antwort voll wird). Fehler von macOS 26 (`GenerationError`) und 27 (`LanguageModelError`) werden auf `AppleIntelligenceError` mit Klartext (en + de) abgebildet. Nicht verfügbar (aus, Modell lädt, macOS zu alt) gilt im Router wie ein nicht laufender lokaler Server; Statuszeile in der Menüleiste.
- `scripts/apple-intelligence-messung/`: schickt Diktat-Bereinigung, „Verbessern“, „Dampf ablassen“, „Emojis einfügen“ und zwei Kontextfenster-Grenzfälle live aus dem Code an Apple Intelligence und misst Zeit, Ergebnis und Ablehnung.
- `release.sh` kennt den Anbieternamen „Apple Intelligence“; die Anbieterzahl in „Über“ war falsch („9 Cloud + 2 lokal“) und lautet jetzt 5 Cloud + 3 lokal.
- `MLXProvider.prime(systemPrompt:)`: Anfrage mit `max_tokens` 1 und genau dem Diktat-Prompt, beim Diktat-Start statt nur `MLXServerManager.start()`, das bei laufendem Server nichts tat. Der Anfrage-Aufbau (`Body`) wird von `complete` und `prime` gemeinsam genutzt, damit der Prompt-Zwischenspeicher des Servers greift.
- FluidAudio von 0.15.2 auf 0.17.x angehoben (`project.yml`: `from: 0.17.3`, aufgelöst 0.17.7). Ordner und Dateien von v3 sind unverändert, ein vorhandener v3-Download bleibt gültig. Neu: `ParakeetModel` (`voice.parakeetModel.v1`, Standard `v3`, `store` für Tests), `ParakeetTranscriber` hält genau ein Modell im Speicher und lädt bei einem Wechsel das andere nach; ein Ladevorgang trägt sein Modell mit, damit ein Wechsel mitten im Laden nicht das falsche Modell ausliefert. Decoder-Zustand mit `decoderLayerCount` des geladenen Modells. Einstellungszeilen in `UI/ParakeetModelRows.swift`. Namensnennung (CC BY 4.0) in `NOTICES.md` und unter „Über“.
- `scripts/parakeet-vergleich.sh`: Wortfehlerrate und Rechenzeit von v3 und Ultra an Paaren `name.wav` + `name.txt`, eigenes SwiftPM-Paket unter `scripts/parakeet-vergleich/` (Wortfehler-Rechnung mit 6 Tests, `swift test`). `--eichsatz <ordner>` erzeugt synthetische Sätze mit der Stimme „Anna“, nur zum Prüfen des Werkzeugs. Lädt fehlende Modelle nur mit `--laden`.
- `Core/InsertionFitter.swift` (Regeln, eng angelehnt an Blitztext 1.15.1, MIT, Eintrag in `NOTICES.md`) und `Core/FocusedFieldReader.swift` (Text vor und hinter dem Cursor über die Bedienungshilfen, 200/100 Zeichen, 0,25 s Zeitlimit je Element, nie bei `AXSecureTextField` als Rolle oder Unterrolle). Gelesen wird direkt vor dem Schreiben, nicht bei Aufnahme-Start. `DictationSettings.fitInsertionEnabled` (`dictation.fitInsertion.enabled.v1`, Standard an) und `fitWanted` (nie in `commandCapableBundleIDs`). 23 neue Tests.
- Fokus-Schutz auf Feld-Ebene: `FocusedFieldReader.focusSpot` beim Aufnahme-Ende (nur Felder mit Textcursor), Vergleich direkt vor dem Einfügen in `DictationController+Insertion.swift` (Einfügen dorthin ausgelagert, `file_length`). `FieldFingerprint.isSameField`: dasselbe AX-Element genügt; sonst Rolle gleich und Position relativ zum Fenster (ersatzweise Bildschirm) je Achse höchstens 8 pt verschoben. Blockiert nur ein nachweislich anderes Feld. Kein Enter nach dem Diktat, wenn nicht eingefügt wurde. 10 neue Tests.
- Diktat-Modi: `DictationModes` (Plätze, Belegung als JSON `{"version":1,"slots":{…}}` unter `dictation.modes.assignments.v1`, Hauptschalter `dictation.modes.enabled.v1`, reine Erkennung der Zusatztaste aus den `CGEventFlags` mit Gerätebits links/rechts, die andere ⌥ über das Gerätebit (fn entfällt: auf externen Tastaturen nicht nutzbar), genau eine Zusatztaste zählt). `HotkeyEvent.doubleTap`/`.holdBegan` tragen die Flags im Auslöse-Moment; `DictationSource.mode`. Ablauf in `DictationController+Modes.swift`: gleicher 30-s-Deckel und Rohtext-Rückfall wie die Glättung, MLX-Vorwärmen mit dem Prompt des Modus. `PromptProviderOverride.complete` ist jetzt die eine Stelle für die Anbieterwahl eines Prompts (Pop-up ohne Streaming und Diktat-Modi). `DictationIndicator` bekommt die Quelle statt `isMail`.
- Diktat-Modi: Die Zusatztaste zählt auch, wenn sie erst während des Haltens dazukommt (`HotkeyEvent.holdModifiersChanged`, `DictationController.adoptLateMode`): nur vom normalen Diktat in einen Modus, nie zurück oder zwischen Modi, nur während der Aufnahme. Im Sichttest kam ⇧/⌃ zweimal 0,1–0,5 s nach dem Aufnahmestart, der Modus ging verloren. Messpunkte im Protokoll (öffentlich, ohne Text): `category == "modes"` (Tasten-Bits und erkannter Platz) und `category == "insert-fit"` (Feld lesbar, Leerzeichen gesetzt).
- 822 Tests (61 neu).

## [2.31.0] — 2026-10-22

Deine Notizen lassen sich sortieren, und das Erstellungsdatum bleibt erhalten.

### Neu
- **Notizen sortieren.** Das Pfeilsymbol über der Notizliste sortiert nach Geändert, Erstellt oder Name (A–Z), auf Wunsch umgekehrt. Die Wahl gilt auf allen deinen Macs. Bei „Erstellt“ zeigt jede Zeile das Erstellungsdatum. TippAI sortiert gleich.

### Behoben
- **Erstellungsdatum ging beim Speichern verloren.** macOS setzte es bei jedem Speichern neu (gemessen: bei allen 29 Notizen gleich dem Änderungsdatum). Tippi und TippAI merken es sich jetzt in der gemeinsamen versteckten Datei `.notes-created.json` im Notizordner. Für ältere Notizen ist das echte Datum nicht mehr bekannt; sie bekommen einmalig ihr letztes Änderungsdatum.

### Intern
- `NoteCreationIndex` (gleiche Datei, gleiches Format und gleiche Regeln wie TippAI): `{"version":1,"created":{UUID: Unix-Sekunden}}`, höchstens 1 MiB und 20.000 Einträge, nur gültige UUIDs und Daten zwischen 2000 und morgen; kaputte Datei = leer, neuere Version wird nie überschrieben. Jede Änderung ist ein koordiniertes Lesen-Zusammenführen-Schreiben (`NSFileCoordinator` `.forMerging`), je UUID gewinnt das früheste Datum. Löschen entfernt den Eintrag. Externe Änderungen behalten das bekannte Erstellungsdatum.
- `NoteSortOrder` + `NotesPreferences.sortOrder/sortReversed` (`NSUbiquitousKeyValueStore`). A–Z vergleicht ohne führende Markdown-Zeichen, damit die Reihenfolge der von TippAI entspricht.
- 761 Tests (10 neu).

## [2.30.0] — 2026-10-21

Dein Diktat kann jetzt in der Notch erscheinen, mit Gnotchi.

### Neu
- **Diktat in der Notch mit Gnotchi.** Läuft [Gnotchi](https://github.com/miwixyz/Gnotchi) ab Version 0.2.0 und ist dort „Tippi-Aufnahme anzeigen“ an, zeigt die Notch dein Diktat: rotes Mikrofon mit dem Pegel deiner Stimme, danach „wandelt um“. Tippis eigene Aufnahme-Pille bleibt dann weg. Ohne Gnotchi ändert sich nichts.
- **Live-Vorschau in der Notch (ab Gnotchi 0.3.0).** Ist die Live-Vorschau an, klappt die Insel beim Diktat auf und zeigt die letzten zwei Zeilen deines Texts. Der Text geht über eine eigene, geschützte Verbindung, die nur mit dem echten, signierten Gnotchi zustande kommt. Steht sie nicht, etwa mit Gnotchi 0.2.0, zeigt Tippi wie bisher seine eigene Pille mit dem Text.

### Intern
- `GnotchiBridge`/`DictationIndicator`/`GnotchiBroadcaster`: `DistributedNotificationCenter` `com.tippi.app.aufnahme`, `["v": 1, "state": recording|transcribing|idle, "level": 0…1]`, 10 Hz beim Aufnehmen, 1 Hz beim Umwandeln, `idle` bei jedem Weg zurück (über `state.didSet`). Übergabe nur, wenn ein laufendes `dev.mwlr.gnotchi` mit Team LTKJ6Z2VYB signiert ist (SecCode über die PID), Version ≥ 0.2.0 und Gnotchis Schalter `tippiRecording` nicht aus ist. Nie Text in der Meldung (jeder lokale Prozess kann sie lesen). 6 Tests; ein Test fand, dass Swift im `Any`-Kontext `0` als Ganzzahl ablegte. Gnotchi-Seite: Gnotchi SECURE-DESIGN G17.
- `GnotchiLiveText`/`GnotchiLiveLink`: Live-Vorschau-Text über den Unix-Socket `~/Library/Application Support/Gnotchi/live.sock` (Gnotchi G21), nie über distnoted. Vor dem ersten Byte: Audit-Token des lauschenden Prozesses (`LOCAL_PEERTOKEN`) gegen eine **Developer-ID**-Anforderung für `dev.mwlr.gnotchi`, dann Gnotchis `ok` binnen 0,2 s. Rahmen 4 Byte Länge + JSON `{"v":1,"text":…}`, nur die letzten 300 Zeichen. Schreibpuffer voll → Stand verworfen, Teilrahmen/Fehler → Verbindung zu. Nie Text ins Protokoll. `useGnotchi` ersetzt durch `indicatorMode` (Pille / Gnotchi / Gnotchi mit Text). 8 Tests mit Test-Server am Socket; Gegenprobe ohne Server-Prüfung → `testOpenRefusesServerThatIsNotGnotchi` rot.
- 751 Tests. `rafter run` (Scan 1c6a5bd3): kein Fund im App-Code.

## [2.29.0] — 2026-10-19

Tippi lässt sich pausieren, und das Popup kann Text in Adress-Schreibweise bringen.

### Neu
- **Tippi pausieren.** Im Tippi-Menü „Tippi pausieren“: 15 Minuten, 1 Stunde, bis morgen früh (6 Uhr) oder bis du fortsetzt — oder mit ⌃⌥⌘P an und aus. Pausiert wird, was Tippi von selbst tut: Popup beim Markieren, Autovervollständigung, Textbausteine und Emoji-Ersetzung. Deine Tastenkürzel (Diktat, Übersetzen, Notizen, Bildschirmtext) funktionieren weiter. Während der Pause ist der Punkt am Tippi-Symbol grau, im Menü steht „Tippi fortsetzen (pausiert bis …)“. Eine Pause übersteht einen Neustart von Tippi und endet von selbst.
- **Schnellaktion „Klein + Bindestriche“ (a-b)** im Popup: aus „Bob Trevino likes it“ wird „bob-trevino-likes-it“, wie in Web-Adressen. Umlaute werden umschrieben („Über“ → „ueber“), Satzzeichen fallen weg. Gegenstück zu „Klein + Unterstriche“ (a_b); „Bindestrich“ (A-b) behält die Großbuchstaben.

### Intern
- `TippiPause` (Endzeitpunkt in `tippi.pause.until`, „bis ich fortsetze“ = distantFuture) + 5 Tests; die drei automatischen Funktionen fragen sie in ihren Startwegen ab. Kürzel `HotkeyManager(id: 8)`, ⌃⌥⌘P fest. Sichttest 19.10. (Developer-ID-Testbuild): Kürzel schaltet an/aus, Popup- und Textbaustein-Beobachter aus (Event-Tap-Zählung, `scripts/eventtaps.swift`), Autovervollständigung „off“, befristete Pause endet 1 s nach Ablauf von selbst.
- `LocalTextTransformer.kebab` + 2 Tests; Breitengrenze im Popup-Test 600 → 640 pt (halbe 13-Zoll-Breite), die Leiste ist jetzt 602 pt breit.

## [2.28.1] — 2026-10-15

Verfeinern bleibt in der Sprache deines Textes.

### Behoben
- **Verfeinern mit „cooler“ schrieb deutschen Text auf Englisch um.** Mit dem lokalen Modell Gemma 4 E4B (MLX) wurde aus „Wir freuen uns, Ihnen mitteilen zu können, dass unser Kino ab nächster Woche wieder geöffnet hat.“ der Vorschlag „Our cinema is back open next week.“ (3 von 3). Das Modell hielt das englische Wort für einen Sprachwunsch. Tippi erkennt jetzt die Sprache des Textes (macOS-Spracherkennung) und nennt sie dem Modell: „cooler“ bleibt deutsch (6 von 6), „auf Englisch“ übersetzt weiter (3 von 3). Bei kurzen, unklaren Schnipseln wie „ok“ nennt Tippi keine Sprache, dort bleibt alles wie bisher. Eine allgemeine Regel „Sprache beibehalten“ ohne die erkannte Sprache half nicht (weiter 3 von 3 Englisch).

### Bekannt
- Kurze Sätze lässt „cooler“ mit E4B manchmal unverändert („Danke für deine Nachricht, ich melde mich später.“, 2 von 2).

### Intern
- `RefinePrompt.system(for:text:)` + `RefinePrompt.language(of:)` (Schwelle 0,8, gemessen: echte Sätze 0,96–1,00, „ok“ → Polnisch 0,29); 2 neue Tests in `RefineEchoTests`.
- 731 Tests.

## [2.28.0] — 2026-10-14

Neue Schnellaktion „Groß + Unterstriche“, und Verfeinern ersetzt deinen Text nicht mehr durch den eigenen Befehl.

### Neu
- **Schnellaktion „Groß + Unterstriche“ (A_B)** im Popup: aus „alles soll so dargestellt werden“ wird „Alles_Soll_So_Dargestellt_Werden“. Nur der erste Buchstabe jedes Worts wird groß, „CINEWEB magazin“ bleibt „CINEWEB_Magazin“. Umlaute wie bei den anderen Unterstrich-Aktionen: ä→ae, ß→ss. Das Popup wird dadurch 38 pt breiter (564 statt 526).

### Behoben
- **Verfeinern gab nur den eigenen Befehl zurück.** Mit dem lokalen Modell Gemma 4 E2B (MLX) wurde aus „cooler“ der Vorschlag „Cooler“. „Ersetzen“ hätte den ganzen Text durch ein Wort ersetzt. Gemessen mit Tippis Anfrage direkt am MLX-Server: 3 von 3. Der Auftrag beschreibt einen Kurzbefehl jetzt ausdrücklich als „so soll sich der Text ändern“. Das behebt „cooler“ und „formeller“ bei E2B und E4B, „kürzer“ und „auf Englisch“ bleiben wie zuvor. Wiederholt ein Modell trotzdem nur den Befehl, zeigt Tippi eine Fehlermeldung statt eines Vorschlags.

### Bekannt
- Gemma 4 E2B ist für Verfeinern und gesprochene Befehle zu klein: „kürzer“ und „Fass das zusammen“ geben den Text unverändert zurück (Hinweis „keine Änderung“), egal wie der Auftrag formuliert ist. E4B schafft beides. „antworte darauf“ wiederholt mit E2B und E4B nur den Text.

### Intern
- Auftrag in eigene Datei `RefinePrompt.swift`, neue Prüfung `LLMError.notEcho`, neue Tests `RefineEchoTests`.
- `LocalTextTransformer.capitalizeUnderscore` + 3 Tests; Breitengrenze im Popup-Test 560 → 600 pt.
- 729 Tests.

## [2.27.1] — 2026-10-13

Autovervollständigung (Labs): Der Vorschlag sieht aus wie Apples eigene Vorschläge beim Tippen, sitzt in TextEdit in der richtigen Zeile und bleibt bei einem Bildschirmfoto stehen.

### Neu
- **Neuer Look des Vorschlags:** grauer Text direkt hinter dem Cursor, ohne Hintergrund, dahinter eine kleine Taste mit der Wort-Taste (z. B. ⇥). Bis 2.27.0 war es eine Glas-Kapsel. Das Glas nahm den Hintergrund des Dokuments an, und der graue Text darauf war hell wie dunkel schlecht lesbar. Das Grau ist jetzt ein fester Mittelton, der auf Weiß und auf Fast-Schwarz lesbar ist. VoiceOver liest weiter beide Tasten vor („⇥ Wort · ⇧⇥ alles“).

### Behoben
- **TextEdit: Vorschlag eine Zeile zu hoch.** TextEdit meldet die Cursorposition eine Zeilenhöhe zu hoch (gemessen: Cursor y 430, Zeichen davor y 444). Steht das Zeichen vor dem Cursor direkt daneben, nimmt Tippi jetzt dessen Zeile. Nach einem Zeilenumbruch gilt weiter die Cursorposition.
- **Bildschirmfoto:** ⇧⌘3, ⇧⌘4 und ⇧⌘5 (auch mit ⌃) lassen den Vorschlag stehen, damit er auf dem Foto zu sehen ist. Der Klick zum Aufziehen nach ⇧⌘4/5 verwirft ihn nicht. Jede andere Taste oder 30 Sekunden heben das auf.
- Ohne Kapsel klebte der Vorschlag am Wort davor („dennpassiert?“). Ein führendes Leerzeichen bleibt jetzt als genau eines stehen.

### Intern
- Platzierung in eigene Datei `AutocompleteGeometry.swift`, neue Tests `AutocompletePlacementTests`.
- 723 Tests.

## [2.27.0] — 2026-10-13

Die Autovervollständigung (Labs) kann direkt in Tippi rechnen, bietet mitten im Wort Alternativen an, und Gemma 4 E4B ist wählbar.

### Neu
- **Direkt in Tippi rechnen** (Einstellungen → Autovervollständigung, Labs, ab Werk aus): Tippi rechnet die Vorschläge selbst mit Apples MLX Swift statt über den MLX-Server. Nutzt Gemma 4 E4B, falls heruntergeladen, sonst E2B — Tippi lädt nichts aus dem Netz. Gemessen an 40 Stellen in TextEdit: mitten im Wort 13 statt 9 Treffer von 20, am Wortanfang 3 statt 2, Antwort im Mittel 0,5 s. Der MLX-Server kann dabei nicht mehr hängen. Diktat und Umschreiben laufen weiter über den Server. Belegt solange 3–5 GB Arbeitsspeicher in Tippi.
- **Alternativen mitten im Wort:** ↓ zeigt drei Wörter („1 zwingen   2 zwar   3 zweite"), 1–3 (auch Ziffernblock) setzt eines ein, jede andere Taste schließt die Liste. Gemessen: das gesuchte Wort war in 21 von 40 Fällen der Vorschlag, in 27 unter den drei Wörtern. Gerechnet wird erst, wenn du ↓ drückst.
- **Gemma 4 E4B** unter Anbieter → MLX: treffsicherere Autovervollständigung (über den Server mitten im Wort 24 statt 20 von 40), aber langsameres Diktat (Nachbearbeitung 1,1 statt 0,7 s). E2B bleibt der Standard.

### Intern
- Neue Pakete mit fester Version: mlx-swift 0.32.3, mlx-swift-lm 3.32.3, swift-transformers 1.3.5. Bauen braucht jetzt die Metal-Toolchain von Xcode (`xcodebuild -downloadComponent MetalToolchain`).
- Sicherheitsdesign §10 (`docs/SECURE-DESIGN-autocomplete.md`) vor dem Bau, Code-Prüfung danach.
- Messungen zur Lücke zu Cotypist: Prompt-Varianten und „bestes ganzes Wort" bringen nichts Wesentliches (`scripts/autocomplete-messung/`).
- 715 Tests.

## [2.26.1] — 2026-10-13

Autovervollständigung (Labs): ordentlichere Vorschläge am Wortanfang, ein Eigenes Wort drängt sich nicht mehr vor.

### Behoben
- **Wortanfang:** Nach einem Leerzeichen wiederholte das Modell oft den Satzanfang; Tippi verwarf das, und es kam gar kein Vorschlag. Jetzt bekommt das Modell den angefangenen Satz als Beginn seiner Antwort (wie mitten im Wort) und Tippi zeigt nur Vorschläge, die mit einem neuen Wort beginnen — nicht mehr „hen" nach „Mac " oder einen Punkt nach „laufen ". Gemessen an 40 Stellen: 4 statt 2 Treffer beim ersten Wort. *(Korrigiert am 13.10.: Hier stand zuerst „15 → 8 verworfene Antworten“ — gemessen vor der Neues-Wort-Regel. So wie ausgeliefert bleiben 15 von 40 Stellen ohne Vorschlag.)*
- **Eigene Wörter erst ab 3 Buchstaben:** Bei „…wichtiger als re" schlug Tippi „Rentrak-Nummer" vor, weil der Begriff schon bei 2 passenden Buchstaben ans Modell ging.
- **Kein Hänger des lokalen Servers beim Übernehmen:** Endete die Antwort des Modells an der Längengrenze und übernahm man sie komplett, konnte der MLX-Server danach hängen (Fehler in mlx-lm, gemessen). Tippi lässt in diesem Fall das letzte, meist abgeschnittene Wort weg.

### Intern
- Direktvergleich mit Cotypist (kostenlose Stufe, gleiche Modellgröße) an 40 Stellen in TextEdit: Cotypist Wortanfang 6/20, mitten im Wort 15/20; Tippi mit diesen Änderungen 2/20 und 9/20, in 9 Fällen kein Vorschlag. Skripte `scripts/autocomplete-messung/vergleich.py` + `vergleich.applescript`.
- 703 Tests.

## [2.26.0] — 2026-10-13

Die Autovervollständigung (Labs) ergänzt jetzt angefangene Wörter.

### Neu
- **Vorschläge mitten im Wort.** Bisher überging Tippi ein angefangenes Wort: Aus „ku" wurde „können", aus „lauf" ein neuer Satz. Jetzt ergänzt Tippi zuerst das Wort und schreibt dann weiter („Besch" → „Bescheid geben.", „Antw" → „Antwort."). Gemessen an 80 Stellen in echten deutschen Texten: mitten im Wort 0 von 40 richtig vorher, 20 bis 22 von 40 jetzt; in TextEdit 5 von 6. Funktioniert mit Gemma 4 als lokalem Modell; mit anderen Modellen bleibt es wie bisher.
- **Schnelleres Nachziehen.** Passt ein getippter Buchstabe nicht zum Vorschlag, kommt nach 0,2 statt 0,35 Sekunden ein neuer.

### Behoben
- Schreibt das Modell mitten im Wort Teile seiner Anweisung ab, zeigt Tippi nur das ergänzte Wort.

### Intern
- Neu `AutocompleteWordHealing.swift`: Das Modell bekommt den Satz bis vor das angefangene Wort; beim nächsten Wortstück sind über `logit_bias` nur Stücke erlaubt, die mit dem Getippten beginnen. Wortstücke aus der `tokenizer.json` des Modells, sortiert indiziert (Suche 0,006 ms statt 58 ms, gegen die Komplettsuche an 2265 Wortanfängen ohne Abweichung).
- Umgehung eines Fehlers in mlx-lm 0.31.3 und 0.32.0: Eine Anfrage, die genau die vorige plus das erzeugte Stück ist, hängt den Server dauerhaft auf. Jeder Schritt erzeugt deshalb 2 Stücke (133 Anfragen ohne Fehler); der Prompt-Cache bleibt an, sonst würde Diktat ~0,2 s langsamer.
- Messskripte in `scripts/autocomplete-messung/`. 697 Tests.

## [2.25.0] — 2026-10-13

„Text aus Bildschirmausschnitt“ startet zügiger, zeigt klar, wann es losgeht, und hat ein neues Auswahlfenster.

### Neu
- **Klares Startsignal.** Bisher sah das Auswahlfenster fast genauso aus wie der Bildschirm darunter: leicht abgedunkelt, und das Fadenkreuz kam erst bei der ersten Mausbewegung. Jetzt dunkelt der Bildschirm deutlich ab und blendet dabei kurz ein, das Fadenkreuz ist sofort da, und oben in der Mitte steht „Bereich aufziehen · Esc bricht ab“.
- **Neues Auswahlfenster** im Stil des macOS-Bildschirmfotos: weißer Rahmen mit Schatten und Eckwinkeln, die Maße als Glas-Kapsel unter der Auswahl. Das Aufziehen läuft flüssig, auch auf breiten Monitoren. Vorher wurde bei jeder Mausbewegung der ganze Bildschirm neu gezeichnet.

### Behoben
- **Verzögerter Start.** Tippi fragte bei jedem Tastendruck erst alle offenen Fenster aller Apps ab, obwohl nur die Bildschirme gebraucht werden, und nahm mehrere Bildschirme nacheinander auf. Jetzt merkt sich Tippi die Bildschirme (neu ermittelt, sobald sich die Anordnung ändert) und nimmt alle gleichzeitig auf. Gemessen mit zwei Monitoren (3440 × 1440 und 1920 × 1080): Auswahl nach 0,3 bis 0,5 Sekunden bereit. Einen Vergleichswert der alten Version gibt es nicht.

### Intern
- Messpunkt im System-Protokoll (Kategorie `screen-ocr`): „Eingefroren: … ms“ und „Auswahl bereit nach … ms“. Nur Zeiten und Bildschirmzahl, nie Inhalt.
- 666 Tests.

## [2.24.1] — 2026-10-11

Google hat Gemini 3.7 Flash abgekündigt. Tippi nutzt jetzt den Nachfolger.

### Behoben
- **Gemini 3.7 Flash durch Gemini 3.8 Flash ersetzt.** Google hat 3.7 Flash am 08.10. abgekündigt und beantwortet Anfragen daran stillschweigend mit 3.8 Flash. Das feste Gemini-Modell in der Auswahl ist jetzt 3.8 Flash. Wer 3.7 Flash gewählt hatte, wird beim Start automatisch umgestellt. Gemessen mit den Prüfstand-Fällen: 20 von 20 bestanden.

### Intern
- Kommentare zu Haiku 4.5 berichtigt: Es ist nicht mehr das günstigste Anthropic-Modell, und eine Abschaltung ist nicht angekündigt (nur „nicht vor 15.10.2026“).
- 666 Tests.

## [2.24.0] — 2026-10-09

Tippi braucht nach dem Diktieren keine Rechenleistung mehr im Leerlauf, und die Anbieterliste ist aufgeräumt.

### Behoben
- **Hohe CPU-Last nach jedem Diktat.** Nach dem ersten Diktat blieb Tippi dauerhaft bei rund 20 % CPU, auch ohne sichtbares Fenster (gemessen 09.10.: 0–1 % vor dem Diktat, danach 20–27 %). Ursache war das Häkchen in der „Eingefügt“-Meldung: Es hüpfte nach dem Ausblenden unsichtbar endlos weiter. Jetzt hüpft es einmal, und die Meldung gibt ihren Inhalt nach dem Ausblenden frei. Gemessen per Prüfstand: mit Meldung vorher 7–9 % im Leerlauf, mit Fix 0–0,2 %.

### Neu
- **Claude Haiku 5.5** als Modell wählbar (Anthropic und OpenRouter). Tippi schickt dafür geringen Denkaufwand ohne Vorab-Denken mit, so antwortet es so schnell wie Haiku 4.5. Standard bleibt Haiku 4.5: Bei vier Test-Diktaten ließ Haiku 5.5 öfter Füllwörter stehen.

### Entfernt
- **Kimi, Scaleway, Groq und Nebius.** Die meisten ihrer voreingestellten Modelle hatten die Anbieter selbst abgeschaltet (Kimi alle vier, Scaleway drei von vier). War einer davon gewählt, nimmt Tippi automatisch den nächsten Anbieter mit hinterlegtem Schlüssel. Tippi kennt jetzt 7 Anbieter: OpenAI, Anthropic, Gemini, Mistral, OpenRouter, Ollama und MLX.

### Intern
- 666 Tests (5 neu: entfernte Anbieter, Migration, Haiku-5.5-Parameter).
- Debug-Prüfstand `TIPPI_REPRO_IDLE_CPU=toast|indicator` (nur Debug-Build): zeigt Meldung bzw. Aufnahme-Anzeige einmal und blendet sie aus, danach Leerlauf-CPU messen.
- Claude Opus 5.5 als denkendes Modell gekennzeichnet (wird nie als schnellstes Glättungsmodell vorgeschlagen). Haiku 5.5: Ablehnung (`refusal`) wird als Fehler gemeldet statt leeren Text einzufügen.

## [2.23.3] — 2026-10-07

Die Aktionsleiste erscheint wieder in Tippi-Notizen.

### Behoben
- **Aktionsleiste kam in Tippi-Notizen nicht mehr** (seit 2.23.1, andere Apps nicht betroffen). 2.23.1 wertet erst das Loslassen der Maustaste aus, um eigene Markierungen von Klicks zu unterscheiden. Die Textansicht der Notizen verarbeitet die Maus beim Markieren aber selbst und verschluckt dieses Loslassen. Jetzt prüft Tippi nach einem Klick in eigenen Fenstern, sobald die Textansicht fertig ist. Gemessen per Prüfstand: ohne Fix sah Tippi beim Doppelklick nur die beiden Klicks, mit Fix erschien die Leiste in 5 von 5 Läufen.

### Intern
- 661 Tests. Debug-Prüfstand `TIPPI_REPRO_NOTES_SELECTION=1` (nur Debug-Build): Doppelklick auf ein Wort in einer Notiz per `NSApp.postEvent`, meldet, ob die Leiste erscheint.

## [2.23.2] — 2026-10-07

Diktat in Notizen stürzt jetzt wirklich nicht mehr ab.

### Behoben
- **Absturz beim Diktat in eine Tippi-Notiz, zweiter Anlauf.** Der Fix aus 2.23.1 reichte nicht. Die eigentliche Ursache: Aufnahme-Anzeige und „Eingefügt“-Meldung bestanden direkt aus einer SwiftUI-Ansicht als Fensterinhalt. In dieser Rolle passt sie bei jeder Aktualisierung die Mindest- und Höchstgröße des Fensters an, und macOS bricht die dabei entstehende Layout-Schleife mit einem Absturz ab, sobald Tippi selbst das aktive Programm ist. Die Ansicht sitzt jetzt in einem schlichten Container. Nachgestellt mit einer Testkopie: ohne Fix 2 von 2 Läufen abgestürzt, mit Fix 15 Diktat-Abläufe ohne Absturz.

### Intern
- 661 Tests. Debug-Prüfstand `TIPPI_REPRO_NOTES_DICTATION=1` (nur Debug-Build): legt eine Notiz an, holt das Fenster nach vorn und spielt fünfmal Anzeige → Einfügen → Meldung durch.

## [2.23.1] — 2026-10-07

Diktat in Notizen stürzt nicht mehr ab, und die Aktionsleiste taucht nicht mehr an sinnlosen Stellen auf.

### Behoben
- **Absturz bei jedem Diktat in eine Tippi-Notiz.** Am Ende des Diktats, wenn „Eingefügt“ erschien, brach macOS die App ab. Ursache war das kleine Meldungsfenster: Tippi setzte seine Größe, SwiftUI zog zusätzlich daran — eine Endlosschleife beim Layout. Meldung und Aufnahme-Anzeige haben jetzt eine feste, vorab gemessene Größe.
- **Aktionsleiste an sinnlosen Stellen.** Sie kam nach jedem Mausklick, sobald danach Text markiert war — viele Apps markieren ein Feld beim bloßen Anklicken selbst (z. B. die Uhrzeit in Erinnerungen). Jetzt erscheint sie nur nach einer Markierung, die du selbst machst: Ziehen, Doppel- oder Dreifachklick, Shift-Klick.
- **Aktionsleiste verschwand nicht beim Klick daneben.** Ein einfacher Klick schließt sie jetzt sofort, auch im Notizen-Fenster.

### Intern
- 661 Tests (8 neu): Klick-Erkennung der Aktionsleiste, feste Fenstergröße von Meldung und Aufnahme-Anzeige. `ToastWindowController` ist jetzt an den Main Actor gebunden.

## [2.23.0] — 2026-10-05

Listen im Notizen-Fenster, und der Zähler zählt jetzt auch die Zeilen.

### Neu

- **Listen in Notizen: Aufzählung, Checkliste, nummeriert.** Drei neue Knöpfe unten im
  Notizen-Fenster machen die markierten Zeilen zur Liste; ein zweiter Klick macht sie
  wieder zu normalem Text. Beginnt eine Zeile schon mit `- `, `- [ ] ` oder `1. `, setzt
  Return die Liste fort (Nummern zählen hoch, neue Checklisten-Punkte sind unabgehakt);
  Return auf einem leeren Punkt beendet die Liste. Ein Klick auf `[ ]` hakt ab, ein
  zweiter Klick nimmt den Haken wieder weg. Die Notiz bleibt reiner Text — TippAI zeigt
  dieselben Zeilen als Liste. Wer keine Listen benutzt, merkt nichts davon.
- **Zeilenzahl im Notizen-Fenster.** Rechts unten steht jetzt „Wörter · Zeichen · Zeilen“.
  Eine leere Notiz hat 0 Zeilen; jeder Zeilenumbruch beginnt eine neue Zeile, auch einer am
  Ende, weil der Cursor dort schon in der nächsten Zeile steht.

### Intern

- 653 Tests bestanden (15 neu für die Listen, davon 4 an einem echten Textfeld); Zählregel zusätzlich gegen eine zweite, unabhängige Zählung an
  9 Beispielen geprüft (leer, Umbruch am Ende, `\r\n`, Unicode-Zeilentrenner).

## [2.22.1] — 2026-10-02

Saubere Ränder an der Aufnahme-Anzeige, das Ende des letzten Worts bleibt in der Aufnahme, und Diktat, Popup und Übersetzen kommen sich nicht mehr in die Quere.

### Behoben

- **Eckiger Rand um die Aufnahme-Anzeige und die kurze Meldung danach.** Das Fenster
  war genau so groß wie die Pille und schnitt ihren Schatten zu einem hellen Rechteck
  ab. Jetzt passt der Schatten hinein; die Pille steht an derselben Stelle.
- **Das Ende des letzten Worts fehlte manchmal.** Das Mikrofon liefert etwa alle
  0,1 Sekunden neue Tondaten, und beim Stoppen ging die letzte Lieferung verloren.
  Tippi wartet jetzt kurz darauf (höchstens 0,15 Sekunden) und nimmt auch den Rest aus
  der Umrechnung mit. Gemessen: 57 und 64 ms gewartet, beide Male kam das Stück an.
- **Live-Text nach dem Start von Tippi:** Beim ersten Diktat zählte das Laden des
  Sprachmodells als langsamer Durchlauf, der Live-Text blieb dadurch lange leer. Jetzt
  wartet Tippi auf das Modell. Kann es nicht laden, versucht die Vorschau es nicht mehr
  jede Sekunde neu.
- **Live-Text kürzt vorne:** Braucht der Text mehr als drei Zeilen, fallen die ältesten
  Wörter weg, nie die gerade gesprochenen. Er blendet jetzt sanft ein, VoiceOver liest
  ihn ganz vor, und bei einem Wechsel auf Whisper während der Aufnahme verschwindet er.
- **Diktat, Popup-Mikrofon und Übersetzen teilen sich ein Mikrofon.** Bisher konnte der
  Mikrofon-Knopf im Popup ein laufendes Diktat beenden und dessen Text im Popup zeigen,
  und eine verdrängte Aufnahme blieb als Datei liegen. Jetzt beendet jede Funktion nur
  ihre eigene Aufnahme.
- **Beim Beenden von Tippi** während einer Aufnahme wird die Aufnahme gelöscht, statt bis
  zum nächsten Start im Temp-Ordner zu liegen.
- **Eine Aufnahme ist auf 30 Minuten begrenzt**, damit ein vergessenes Diktat nicht
  stundenlang Arbeitsspeicher füllt.
- **Scheitert ein Mikrofonwechsel**, fällt die Pegelanzeige auf null, statt auf dem
  letzten Wert stehen zu bleiben.
- **Die Aufnahme-Anzeige bleibt auf ihrem Bildschirm**, statt beim Übergang zur
  Erkennung dem Mauszeiger zu folgen.
- **Hilfe und README:** Der Mikrofon-Knopf im Popup wird angeklickt (Start) und noch
  einmal angeklickt (Stopp), nicht gehalten.

### Intern

- Code-Review von 2.22.0 mit drei unabhängigen Prüfungen, jeder Befund am Code
  nachgeprüft. Tests für die Passform des Live-Texts mit echter Breite und Zeilenhöhe
  (Gegenprobe wird rot), Position der Pille zwischen Aufnahme und Erkennung, Obergrenze,
  Warten auf die letzte Lieferung, Resampler-Flush.
- 638 Tests (vorher 629).

## [2.22.0] — 2026-10-02

Beim Diktieren siehst du jetzt mit, was Tippi versteht, und die Aufnahme-Anzeige steht, wo du sie haben willst.

### Neu

- **Text schon während der Aufnahme.** Schalter unter Einstellungen → Diktat →
  „Text schon während der Aufnahme anzeigen“ (ab Werk aus, nur mit Parakeet). Das
  Aufnahmefenster zeigt etwa jede Sekunde, was du bisher gesagt hast, die neuesten
  Wörter am Ende. Erkannt wird mit demselben lokalen Parakeet-Modell, das auch den
  eingefügten Text schreibt, deshalb springt beim Loslassen nichts um. Eigene Wörter
  wirken schon in der Vorschau. Das kostet einen zusätzlichen Erkennungsdurchlauf pro
  Sekunde; wird ein Durchlauf langsam, wartet Tippi von selbst länger. Auf älteren
  Macs besser aus lassen. Gemessen auf einem Mac mini M2 Pro: die ersten Wörter
  erscheinen etwa 2 Sekunden nach Sprechbeginn.
- **Schriftgröße für den Live-Text:** Normal, Groß oder Sehr groß, damit du ihn auch
  mit Abstand zum Bildschirm lesen kannst. Das Fenster wächst mit.
- **Aufnahme-Anzeige an sechs Stellen:** oben oder unten, jeweils links, in der Mitte
  oder rechts (Einstellungen → Diktat → „Position der Anzeige“). Wer bisher „oben“
  oder „unten“ gewählt hatte, landet bei „Oben Mitte“ bzw. „Unten Mitte“.
- **Mikrofon wechseln mitten im Diktat.** Setzt du während der Aufnahme AirPods ein
  oder nimmst sie heraus, nimmt Tippi auf dem neuen Gerät weiter auf. Was du bis dahin
  gesagt hast, bleibt erhalten. Bluetooth braucht zum Umschalten ein paar Sekunden,
  in dieser Lücke kommt nichts an.
- **Deine Stimme liegt während der Aufnahme nur im Arbeitsspeicher.** Die Audiodatei
  entsteht erst beim Stoppen und wird nach der Erkennung gelöscht wie bisher.

### Behoben

- Parakeet v3 trägt in den Einstellungen kein „Beta“ mehr. Es ist seit v1.12.1 die
  Standard-Engine.
- Kimi: Die Beschreibung in den Anbieter-Einstellungen nennt keine veraltete
  Benchmark-Platzierung mehr.
- Hilfe: nennt Parakeet als Standard-Engine und sagt, dass das Mail-Diktat den
  eingeschalteten Diktat-Hotkey braucht.

### Intern

- Aufnahme über `AVAudioEngine` statt `AVAudioRecorder`, die Datei bleibt gleich
  (16 kHz, mono, 16 Bit). Vor jedem Mikrofon-Abgriff prüft Tippi das Format, weil ein
  Tap mit falschem Format eine Ausnahme auslöst, die Swift nicht abfangen kann.
- Modell-Prüfstand für den Nachfolger von Haiku 4.5 (`scripts/modell-pruefstand.py`).
- 629 Tests (vorher 609).

## [2.21.0] — 2026-09-30

Diktieren wie eine Mail, eine Autovervollständigung, die weiterschreibt statt zu antworten, und ein Währungsrechner, der dir das Ergebnis zeigt.

### Neu

- **Diktat für Mails (⌃⌥⌘B).** Ein zweites Diktat-Kürzel, das immer in Mail-Form
  schreibt: Anrede in eine eigene Zeile, jeder Satz in eine Zeile, die Grußformel
  („Vielen Dank und liebe Grüße“) mit Leerzeile abgesetzt, ein Doppelpunkt nach
  „folgende“. Dein normales Diktat bleibt für Chats ohne Absätze. Das Kürzel lässt
  sich unter Einstellungen → Hotkeys ändern. Die Aufnahme-Anzeige zeigt dabei einen
  Umschlag. In Terminals und in Apps mit „Enter nach dem Diktat“ gibt es keine Umbrüche.
  Das Mail-Diktat drückt nie Enter. Es funktioniert, solange der Diktat-Hotkey
  eingeschaltet ist; belegt schon ein anderer Tippi-Hotkey die Kombination, nennt die
  Einstellung ihn, und das Kürzel bleibt aus.
- **Absätze und Satzzeichen auch im normalen Diktat**, als Schalter unter
  Einstellungen → Diktat (ab Werk aus). Das Layout arbeitet mit festen Regeln, ohne KI,
  und trennt „am 3. Oktober“, „Dr.“ oder „z. B.“ nicht.
- **Notizen: Seitenleiste ein- und ausblenden** mit dem Knopf links oben oder ⌃⌘S.
  Tippi merkt sich die Einstellung.
- **Währungsrechner zeigt das Ergebnis und kopiert es.** Der Hinweis an der Markierung
  nennt den Betrag („≈ 26,19 $ · kopiert“), und der Betrag liegt in der Zwischenablage.
  Neuer Standard ist „anzeigen und kopieren“, der Text bleibt dabei unverändert.
  An den Text anhängen gibt es weiter als Option.

### Behoben

- **Autovervollständigung (Labs) schreibt weiter, statt zu antworten.** Sie schaut nur
  noch auf die Zeile, in der du schreibst, meldet sich erst ab ein paar Wörtern, schlägt
  nach einer fertigen Frage nichts vor und verwirft Vorschläge, die deine Wörter nur
  wiederholen („Ich kann dir sagen, wie spät es ist“). Vorschläge kleben nicht mehr am
  letzten Wort („schnelleHilfe“). Gemessen mit dem MLX-Standardmodell: brauchbare
  Vorschläge 18 → 36 von 63, verklebte 12 → 0.
- **Notizen: Jeder Symbol-Knopf erklärt sich beim Überfahren**, auch das Funkel-Symbol
  („Titel von der KI vorschlagen lassen“).

### Intern

- 609 Tests (34 neu seit 2.20.1). Neue Dateien `DictationLayout.swift`, `MailDictation.swift`.

## [2.20.1] — 2026-09-30

Das Prompt-Fenster erscheint dort, wo du schreibst, und die Autovervollständigung hört auf, eigene Wörter in fremde Sätze zu streuen.

### Behoben

- **Das Prompt-Fenster öffnet sich an der Eingabe.** Es erscheint direkt unter dem
  markierten Text bzw. an der Schreibmarke, auch auf einem zweiten Bildschirm, statt
  dort, wo gerade der Mauszeiger steht. Das gilt auch für das Diktat-Pop-up. Kann eine
  App ihre Textposition nicht melden, bleibt es wie bisher bei der Maus.
- **Autovervollständigung (Labs) ohne eingestreute eigene Wörter.** Deine eigenen
  Wörter gehen nur noch ans lokale Modell, wenn du gerade eines davon tippst oder es
  schon im Text steht. Vorher tauchte ein Name aus der Liste in fremden Sätzen auf
  (gemessen mit dem MLX-Standardmodell: 3 von 15 Vorschlägen, jetzt 0 von 15).

### Geändert

- **Snippet-Option „Woche ab Donnerstag (KW)“.** Die Variable für die Kalenderwoche,
  die donnerstags beginnt, hat einen neutralen Namen, die Hilfe neutrale Beispiele.
  Bestehende Snippets laufen unverändert weiter.

### Intern

- 575 Tests (17 neu: Pop-up-Position, Wörter-Auswahl der Autovervollständigung).
- `scripts/record-demo.sh` nimmt ein echtes Demo auf und liest dafür Tastenkürzel
  und Oberflächensprache aus den Einstellungen.
- `scripts/docs-drift-check.sh` prüft jetzt auch die Website: Kachelzahlen, sichtbare
  Versionen, EN/DE-Vollständigkeit, keine fremden Skripte.

## [2.20.0] — 2026-09-29

Neues Design: Tippi bekommt das gemeinsame Aussehen der App-Familie (mit Kalli, TippAI und Qotti).

### Neu

- **Farbwelt „Schiefer“.** Tippis Akzent ist jetzt ein ruhiges Schieferblau
  (hell `#3E5998`, dunkel `#98AEE1`). Auswahl, Hervorhebungen und Knöpfe folgen
  automatisch, in Hell und Dunkel.
- **Neue Schrift Plus Jakarta Sans** in Einstellungen, Auswahlleiste, Prompt-Pop-up,
  Notizen-Fenster und Hinweisen. Symbole und Emojis bleiben Apples Systemschrift,
  Währungs- und Zähler-Chips bleiben Monospace. Die Autovervollständigung passt sich
  weiter der Schrift der App an, in der du schreibst.
- **Ruhigeres Glas:** Auswahlleiste und Pop-ups tragen eine Schiefer-Tönung und nehmen
  die Farben der App darunter nicht mehr an.

### Behoben

- **Hervorgehobene Knöpfe im Dunkelmodus gut lesbar:** Sie bekommen eine eigene, sattere
  Füllung, weiße Schrift hat darauf mindestens 4,6 : 1 Kontrast (mit dem hellen
  Dunkelmodus-Akzent wären es nur 2,2 : 1 gewesen).
- Drei widersprüchliche Angaben zur Akzentfarbe (Code-Kommentar, HANDOVER, Asset)
  vereinheitlicht.

### Intern

- `FamilyTheme.swift` aus dem Design-System der App-Familie, Schrift wird beim Start
  registriert und das Ergebnis protokolliert. Plus Jakarta Sans steht unter der
  SIL Open Font License 1.1, der Lizenztext liegt als `PlusJakartaSans-OFL.txt` im Bundle.
- 558 Tests, SwiftLint strict grün.

## [2.19.0] — 2026-09-28

Währungsrechner, Passwort erzeugen und neue Schnellaktionen in einer kompakteren Auswahlleiste.

### Neu

- **Währungsrechner.** Markierter Betrag wie `23 €`, `62,700 円` oder
  `USD 1,100` → in der Auswahlleiste `€→$`, dann eine Lieblingswährung wählen:
  die Umrechnung wird angehängt, `23 € (≈ 26,19 $)`. Auch im Hotkey-Popup.
  Erkennt Symbole ($, €, £, ¥, 円, 元, ₡ …) und Codes (USD, EUR, TWD, JPY,
  AED …) und beide Zahlenschreibweisen (1,100 / 1.100). 28 Währungen, bis zu
  5 Favoriten (Einstellungen → Allgemein). Kurse von Exchange Rate API, einmal
  täglich abgerufen und zwischengespeichert; gesendet wird nur die Anfrage nach
  den Tageskursen, nie der markierte Text.
- **Passwort erzeugen** (Menüleiste und Hotkey-Popup). 12 Zeichen, garantiert
  Groß- und Kleinbuchstaben, Ziffer und Sonderzeichen, ohne verwechselbare
  Zeichen (I/l/1, O/0). Wird am Cursor eingefügt und bleibt 60 Sekunden in der
  Zwischenablage (für „Passwort wiederholen“) — nur auf diesem Mac, **nicht**
  per Handoff aufs iPhone, für Verlaufs-Werkzeuge verborgen. Danach kommt die
  vorherige Zwischenablage zurück, außer es wurde inzwischen etwas anderes
  kopiert.
- **Markieren, Aufzählung, Anführungszeichen, eckige und geschweifte Klammern**
  als Schnellaktionen. Markieren legt eine gelbe Hinterlegung mit dunkler
  Schrift an (nur in Apps mit Formatierung; TextEdit mit dunklem
  Fensterhintergrund hellt die Schrift zur Anzeige auf). Aufzählung setzt „- “
  vor jede Zeile und lässt schon aufgezählte Zeilen in Ruhe. Anführungszeichen
  folgen der Systemsprache („…“ bzw. “…”).
- **Zeichenzahl ohne Klick.** Die Auswahlleiste zeigt direkt, wie viele
  Zeichen markiert sind, das Hotkey-Popup nennt sie neben „Schnellaktionen“.
- **Auswahlleiste in zwei Reihen.** Oben Formatierung, Markieren, Aufzählung,
  Anführungszeichen, Klammern und Übersetzen, unten Umwandeln, Zählen und
  Währung — 526 statt rund 890 Punkte breit. Im Popup Formatierung und
  Klammern als Symbolraster. Textsymbole statt missverständlicher Icons für
  „Zeilen verbinden“ (`¶→␣`) und „Wörter“ (`123w`).

### Behoben

- **Leere Symbole im Popup.** Die Umwandlungen mit Textsymbol (AA, aa, A_b …)
  zeigten im Hotkey-Popup nur ein leeres Farbkästchen.

### Intern

- 558 Tests (neu: Betragserkennung und Zahlenformate, Kurs-Antwort und
  Abrufregel, Passwort-Klassen und -Zeichensatz, Aufzählung, Klammern,
  Leistenbreite). Sicherheits-Design vorab (`docs/SECURE-DESIGN-currency-password.md`),
  Rafter-Review + `rafter run` ohne neue Funde, unabhängiger Code-Review.
- Reine Formatänderungen (Markieren) werden ohne vorherigen
  Bedienungshilfen-Schreibversuch direkt als Rich-Text über die
  wiederhergestellte Markierung eingefügt — sonst drohte doppelter Text.

## [2.18.0] — 2026-09-28

Alle Berechtigungen auf einen Blick, Snippets in der „:“-Liste, Vervollständigung in Obsidian.

### Neu

- **Reiter „Berechtigungen“.** In den Einstellungen direkt unter „Allgemein“:
  Bedienungshilfen, Eingabeüberwachung, Mikrofon, Bildschirmaufnahme und
  Mitteilungen mit Status „Erteilt“/„Fehlt“, einem Satz, wofür Tippi das Recht
  braucht, und einem Knopf, der die passende Stelle in den Systemeinstellungen
  öffnet. „Erneut prüfen“ liest den Stand frisch ein.
- **Eigene Snippets in der „:“-Liste.** Wer `:` und ein paar Buchstaben tippt,
  sieht passende eigene Snippets jetzt vor den Emojis, mit einer kurzen Vorschau
  des Textes. Leertaste übernimmt den obersten Treffer, ein Klick einen
  beliebigen. Importierte Snippets mit Shell-Befehl erscheinen bewusst nicht in
  der Liste — ihre Freigabe gilt dem vollständigen Kürzel, sie laufen weiter,
  sobald es ausgeschrieben ist. Der Schalter „Vorschläge beim Tippen anzeigen“
  gilt für Emojis und Snippets gemeinsam.

### Behoben

- **Autovervollständigung in Obsidian.** Obsidian (und andere Electron-Apps)
  verraten die Cursorposition nicht auf dem üblichen Weg; Tippi fand deshalb
  „keine plausible Cursorposition“ und zeigte nie einen Vorschlag. Tippi fragt
  jetzt zusätzlich die Textmarker-Position ab, die in Obsidian gemessen die
  echte Cursorposition liefert.

### Intern

- 523 Tests (neu: Reiter-Titel und -Symbole, Snippet-Vorschläge inkl. Shell-Ausschluss,
  Cursor-Erkennung über Textmarker). Rafter-Review vor dem Release, beide
  Funde zur Snippet-Liste behoben.

## [2.17.1] — 2026-09-28

Die Einstellungen sind wieder sichtbar.

### Behoben

- **Einstellungsfenster war leer.** Seit 2.17.0 blieben Seitenleiste und Inhalt
  der Einstellungen leer (auf jedem Mac). Ursache war der neue Hinweistext über der
  Prompt-Liste: Er ließ sich beim Anordnen nicht zusammenstauchen und zog den ganzen
  Inhalt auf rund 2700 Punkt Höhe — weit über den Fensterrand hinaus. Gemessen und
  per Ausschlussverfahren auf diese eine Zeile eingegrenzt.

### Intern

- Keine neuen Tests: reiner Layout-Fix, am echten Einstellungsfenster gemessen
  (Inhaltshöhe 2678 → 748 pt bei 748 pt Fensterhöhe).

## [2.17.0] — 2026-09-28

Prompts und Kürzel gehören jetzt dir: bearbeiten, sortieren, Tasten selbst wählen.

### Neu

- **Eingebaute Prompts bearbeiten.** Titel, Symbol und Anweisung jedes eingebauten
  Prompts lassen sich ändern, bei der Kette auch die Schritte. „Auf Original
  zurücksetzen" stellt den Auslieferungszustand wieder her. Unveränderte Prompts
  bleiben in deiner Sprache.
- **Prompts frei sortieren.** Eingebaute und eigene Prompts stehen in einer Liste
  und lassen sich per Drag & Drop ordnen. Das Pop-up folgt dieser Reihenfolge, die
  Zifferntasten 1–9 gelten für die ersten neun — auch für eigene Prompts.
  Reihenfolge und Änderungen gleichen sich über iCloud zwischen deinen Macs ab.
- **Importierte Snippets bearbeiten.** Espanso-Snippets lassen sich nach dem Import
  ändern. Enthält eines einen Shell-Befehl, muss es nach der Änderung neu
  freigegeben werden. Ein späterer Neuimport überschreibt deine Änderung nicht.
- **Tasten der Autovervollständigung frei wählen.** Eine Taste übernimmt das nächste
  Wort (ab Werk ⇥), eine zweite den ganzen Vorschlag (ab Werk ⇧⇥). Tasten, die
  beim Tippen gebraucht werden, und Tippis eigene Kürzel sind ausgeschlossen; wer
  die Taste der anderen Aktion wählt, tauscht beide.
- **Neues Vorschlags-Pop-up.** Eine Glaskapsel direkt am Cursor mit Tastenhinweis
  („⇥ Wort · ⇧⇥ alles", abschaltbar), weich ein- und ausgeblendet.

### Geändert

- **Einstellungen aufgeräumt.** Autovervollständigung hat einen eigenen Bereich
  (mit dem verwendeten Modell). Der Diktat-Hotkey steht bei den übrigen Hotkeys.
  „Sprache" heißt jetzt „Diktat", „Provider" heißt „Anbieter". Anbieter-Karten
  lassen sich einklappen, MLX-Port und eigenes Modell stehen unter „Erweitert".
- **Löschen fragt nach** — bei eigenen Prompts und Snippets.
- Hilfetexte zu Snippets und Autovervollständigung auf den tatsächlichen Stand
  gebracht.

### Behoben

- Die Umstellung veralteter Modelle erfasst jetzt auch eigene Prompts.

### Intern

- `scripts/autocomplete-pruefstand.py`: Blindvergleich für Anfrage-Varianten der
  Autovervollständigung (Grundlage für die nächste Verbesserung der Vorschläge).
- 516 Tests (vorher 474).

## [2.16.3] — 2026-09-27

Die App-Listen in den Einstellungen sprechen jetzt Klartext.

### Geändert

- **App-Listen zeigen Symbol und Namen statt interner Kennung.** Betrifft „Nie
  lesen in diesen Apps" (Autovervollständigung) und „Enter nach Diktat". Statt
  `com.apple.Terminal` steht dort „Terminal" mit App-Symbol; die Kennung erscheint
  nur noch als Tooltip. Apps, die auf diesem Mac nicht installiert sind, behalten
  die Kennung mit dem Zusatz „nicht installiert".
- **Hinzufügen über ein Menü.** „App hinzufügen…" listet die laufenden Apps mit
  Symbol, darunter „Andere App wählen…" für Apps, die gerade nicht laufen. Das
  Eingabefeld für Bundle-IDs entfällt.

### Intern

- Beide Listen nutzen dasselbe Bauteil (`AppListEditor`) statt zweier Kopien.
- 474 Tests, darunter 2 neue für Namensauflösung und Rückfall.

## [2.16.2] — 2026-09-27

Abschluss der Code-Prüfung vom 27.09.: sieben verbleibende Fehler behoben.

### Behoben

- **KI-Ergebnisse landen nicht in einer inzwischen fremden App.** Ein erfasstes
  Ziel fällt nicht mehr auf das gerade aktive Fenster zurück. Wechselt die App
  unmittelbar vor dem Einfügen, bleibt das Ergebnis zum manuellen Einfügen in
  der Zwischenablage.
- **Offline-Notizen bleiben bei der Rückkehr zu iCloud erhalten.** Unterscheiden
  sich lokale und Cloud-Fassung, legt Tippi eine separate Konfliktkopie an —
  auch wenn die Cloud-Fassung noch nicht heruntergeladen ist. Ein laufendes
  Neuladen verwirft keine zwischenzeitlichen Änderungen oder neuen Notizen.
- **Gelöschte Notizen tauchen nicht durch eine ausstehende Speicherung wieder
  auf.** Speichern und Löschen laufen in derselben Reihenfolge ab.
- **Eine beschädigte Verlaufsdatenbank bringt Tippi nicht mehr zum Absturz.** Der Fehler
  wird im Verlauf angezeigt; ein ausgeschalteter Verlauf bleibt ohne Wirkung.
- **Abgeschnittene Antworten OpenAI-kompatibler Anbieter gelten nicht mehr als
  fertig.** Ein Transportende allein reicht nicht; Tippi verlangt ein
  Abschlusszeichen oder einen regulären Stop-Grund.
- **Die Suche im Bedienungshilfen-Baum ist zeitlich begrenzt**, auch bei sehr
  breiten Fenstern. Ein einzelner Aufruf hat ebenfalls ein Zeitlimit.
- **Die Zwischenablage überschreibt keine neuere Kopie mehr.** Tippi stellt den
  vorherigen Inhalt nur wieder her, solange seine eigene Kopie noch aktuell ist.

### Intern

- 472 Tests, darunter 16 neue Regressionstests für diese Korrekturen.

## [2.16.1] — 2026-09-27

Zweiter Teil der Code-Prüfung vom 27.09.: die mittleren und kleinen Funde.

### Behoben

- **Diktat-Bereinigung läuft jetzt wirklich mit niedriger Temperatur.** Der Wert kam
  bei keinem Anbieter an (gemessen) — die Bereinigung lief mit dem Standard und
  formulierte mehr um als nötig. Neuere Claude-Modelle und Gemini 3 bekommen bewusst
  keinen Wert (lehnen ihn ab bzw. sollen bei 1.0 bleiben).
- **Warnung vor abgeschalteten Modellen funktioniert wieder** bei OpenAI, Mistral,
  Groq, OpenRouter und den übrigen OpenAI-kompatiblen Anbietern.
- **Eigener Anbieter pro Prompt nutzt dein eingestelltes Modell** (Ollama fragte immer
  `llama3.3` an).
- **MLX: ein Modellwechsel startet den Server neu**, statt das alte Modell weiterlaufen
  zu lassen. Kein kurzes Einfrieren mehr beim Start.
- **Snippets:** Beim Weitertippen während einer Shell-Variable werden keine falschen
  Zeichen mehr gelöscht; wechselst du dabei die App, landet die Ausgabe nicht dort.
  Eine defekte Import-Datei wird angezeigt statt Importe still zu verlieren.
- **„Kalenderwoche" heißt jetzt „Kinowoche (KW ab Donnerstag)"** — das Snippet
  lieferte schon immer die Woche ab dem nächsten Donnerstag, nur der Text sagte etwas
  anderes.
- **Notizen:** Speicherfehler werden angezeigt; ⌘Q direkt nach dem Tippen verliert
  nichts mehr; lokal gespeicherte Notizen erscheinen wieder, sobald iCloud da ist;
  Titel aus vielen Emoji verhindern das Speichern nicht mehr.
- **Verlauf:** Nicht mehr lesbare ältere Einträge (etwa nach dem Umzug auf einen neuen
  Mac) blockieren die Liste nicht mehr; „Alle löschen" geht immer.
- **Vorschau:** Ersetzen/Anhängen/Kopieren erst, wenn die Antwort fertig ist.
- **Einstellungen:** Ein neuer Haupt-Hotkey gilt sofort; Kombinationen ohne ⌘ oder ⌃
  und Standardkürzel wie ⌘C werden abgelehnt; ein API-Schlüssel lässt sich entfernen
  (Feld leeren, Speichern); Download-Fehler von Whisper-Modellen werden angezeigt; es
  gibt nur noch ein Einstellungsfenster.
- **Bildschirm-Text:** Esc bricht die Auswahl ab; kein kurzes Einfrieren mehr; Texte auf
  Englisch übersetzt; kurzer Text in großer Auswahl meldet keine fehlende Berechtigung.
- **Sprache:** Die Stummschaltung wird am richtigen Gerät aufgehoben (Wechsel auf
  AirPods während des Diktats); Sprachaufnahmen werden beim Abbrechen sofort gelöscht;
  Whisper-Fehler zeigen den eigentlichen Fehler.
- **Einzelne Sondertaste:** Linke und rechte Umschalttaste werden getrennt erkannt.
- **Kleinigkeiten:** Emoji-Auswahl kapert keine Tasten in anderen Tippi-Fenstern und
  läuft beim Überfahren nicht mehr weg; Hinweise bleiben auf dem Bildschirm; die
  Auswahlleiste erscheint auf dem richtigen Monitor; die Zwischenablage bleibt
  unangetastet, wenn Tippi nichts kopiert hat.

### Intern

- `make test` prüft echte Einstellungen auch bei rotem Test und kennt sechs weitere
  Schlüssel. `release.sh` taggt den gebauten Commit, bricht bei Netzwerk- und
  Signaturfehlern ab; `prepare-binary.sh`, `prune-releases.sh` und
  `docs-drift-check.sh` melden Fehler statt still weiterzulaufen.
- 456 Tests.

## [2.16.0] — 2026-09-27

### Neu

- **Nach dem Diktat Enter drücken — pro App.** Einstellungen → Sprache → „Nach dem
  Einfügen Enter drücken": Apps eintragen (z. B. die Claude-App), und ein Diktat wird
  dort gleich abgeschickt. Ab Werk ist die Liste leer. Enter fällt nur, wenn die App
  beim Einfügen noch vorne ist; brichst du das Diktat ab, entfällt es. In Terminals,
  Code-Editoren und Coding-Agenten (Terminal, iTerm, Ghostty, VS Code, Codex …) drückt
  Tippi nur Enter, wenn die KI-Bereinigung deinen Text nicht verändert hat, und fügt
  dort immer einzeilig ein — ein Befehl kann dort nie von der KI stammen.
- **Tippi sagt, warum ein Diktat unbearbeitet ankommt.** Scheitert die
  KI-Bereinigung (Zeitlimit, Fehler, leere Antwort), fügt Tippi wie bisher dein
  Original ein — und sagt jetzt, warum. Der Hinweis zum „KI hat geantwortet statt
  bereinigt" war bisher sofort überdeckt und ist nun lesbar.

### Behoben

Aus einer Prüfung des gesamten Codes (jeder Fund von zwei unabhängigen Prüfern
gegengeprüft):

- **Notizen: Änderungen vom anderen Mac gingen verloren.** War das Notizen-Fenster
  offen, während dieselbe Notiz auf dem anderen Mac bearbeitet wurde, schrieb ein
  Wechsel der Notiz den alten Stand darüber — auf beiden Macs. Jetzt übernimmt der
  Editor die neue Fassung und speichert nur, was du wirklich geändert hast.
- **Notizen: „Titel generieren" verwarf, was du währenddessen getippt hast.**
- **Eigene Prompts: Der Abgleich zwischen den Macs konnte Prompts löschen.**
- **Ergebnis gleich Auswahl wurde doppelt eingefügt** („Hallo WeltHallo Welt"), etwa
  bei Grammatik auf fehlerfreiem Text.
- **Leere oder abgebrochene KI-Antworten wurden als fertig angezeigt** — Enter auf
  „Ersetzen" löschte dann deine Auswahl. Jetzt erscheint eine Fehlermeldung, die
  Auswahl bleibt unangetastet (Vorschau, Kettenschritte, Übersetzung).
- **Text aus Bildschirmausschnitt stürzte ab**, wenn die Auswahl 1–2 Pixel in einen
  zweiten Monitor ragte. Der Ausschnitt wird jetzt dem Monitor mit der größten
  Überdeckung entnommen.
- **Snippets löschten fremde Zeichen**, wenn zwischen dem Tippen eines Triggers
  geklickt oder ⌘V/⌘Z/⌥⌫ benutzt wurde. Zeichen, die auf der deutschen Tastatur ⌥
  brauchen (`@ | \ [ ] { }`), zählen jetzt mit — `:-|` und `\o/` funktionieren.
- **Diktat im Notizen-Fenster landete in einer anderen App.** Es geht jetzt an die
  Cursorposition der Notiz.
- **Diktat-Kurzbefehl blieb nach dem Laden eines Whisper-Modells tot** bis zum
  Neustart.
- **Sprach-Eingabe im Prompt-Popup verlangte ein Whisper-Modell**, obwohl Parakeet
  (Standard) keins braucht.
- **Emoji-Vorschlag zeigte ⇥**, übernommen wird aber mit der Leertaste (␣).

### Intern

- Toter Code entfernt (Periphery: 31 → 15 Meldungen, der Rest ist bewusst), 29
  ungenutzte Übersetzungen, `default.profraw` aus Git.
- `release.sh`: Absturz beim Start gilt nicht mehr als ✓; fehlende Sparkle-Werkzeuge
  stoppen vor der Veröffentlichung.
- 440 Tests, flackernder Aktivitäts-Test entschärft.

## [2.15.0] — 2026-09-25

### Neu

- **Autovervollständigung beim Tippen (Labs, ab Werk aus).** Nach einer kurzen
  Tipppause schlägt dein lokales Modell den Rest des Satzes vor — grau, direkt am
  Cursor, in jeder App mit normalem Textfeld und in Mail. **⇥ übernimmt Wort für
  Wort**, der Rest bleibt stehen; wer einfach weitertippt und dabei die
  vorgeschlagenen Buchstaben trifft, behält den Vorschlag, alles andere verwirft ihn.
  Deine Eigenen Wörter kennt das Modell mit ihrer Schreibweise. Einschalten über die
  Menüleiste („Autovervollständigung") oder Einstellungen → Allgemein.
  **Alles bleibt auf dem Mac:** Getipptes geht nur an den MLX-Server, den Tippi selbst
  gestartet hat, über `127.0.0.1` — nie an einen Cloud-Anbieter, nie an ein fremdes
  Programm auf demselben Port. Nichts wird gespeichert, das Protokoll kennt nur App,
  Längen und Dauer. Passwortfelder, Secure Input, Passwortmanager und Terminals werden
  nie gelesen. ⇥ wird nur abgefangen, solange ein Vorschlag sichtbar ist — Einrücken
  im Code-Editor bleibt, wie es war. Gemessen mit Gemma 4 E2B: Vorschläge nach im
  Mittel 0,36 s. Sicherheitsdesign: `docs/SECURE-DESIGN-autocomplete.md`.

### Behoben

- **Dein Diktat-Modus bleibt nach Updates erhalten.** Bisher stand nach jedem Update
  „Einzelne Sondertaste" wieder auf „Tastenkombination", und das Diktat schien nicht
  zu reagieren, obwohl der Haken gesetzt war. Ursache: Die Tests liefen in der
  installierten App und schrieben in deren echte Einstellungen. Die Tests nutzen jetzt
  eigene Wegwerf-Einstellungen, und `make test` prüft vor jedem Release, dass die echten
  unverändert bleiben.
- **Eigene Wörter lesbar.** Überschrift, Erklärung und Einträge in normaler
  Schriftgröße statt Fußnote.

### Intern

- `scripts/real-defaults-guard.sh` in `make test` (Schnappschuss vorher, Vergleich
  nachher, bis zu 5 Leseversuche mit sichtbarer Meldung).
- 62 neue Tests, 415 insgesamt.

## [2.14.0] — 2026-09-25

### Neu

- **Aussprache-Varianten in den eigenen Wörtern.** Michael: „Wenn ich Tippi spreche,
  wird nicht Tippi mit zwei p geschrieben." Parakeet hört „Tipi" — ein echtes Wort (das
  Zelt), und die KI-Nachbearbeitung darf echte Wörter bewusst nicht umschreiben. Deshalb
  jetzt ausdrücklich: Einträge wie `Tipi → Tippi` (auch `->`, `=>`, mehrere Varianten mit
  Komma). Tippi ersetzt nach der Erkennung fest, ohne KI, nur ganze Wörter und egal ob
  groß oder klein — mit Parakeet und Whisper und auch bei ausgeschalteter Nachbearbeitung.
  Die KI bekommt weiter nur die Zielschreibweise, die strenge Regel bleibt. Folge: jedes
  gesprochene „Tipi" wird zu „Tippi", auch das gemeinte Zelt.
- **Darstellung: System · Hell · Dunkel.** Einstellungen → Allgemein. Gilt für die ganze
  App — Einstellungen, Notizen, Übersetzungs-Fenster, Emoji-Auswahl. Pro Mac, nicht per
  iCloud synchronisiert, weil es am Bildschirm hängt.
- **Notizen aus dem Dock.** Solange die Notizen offen sind, zeigt Tippi ein Dock-Symbol.
  Angeheftet (Rechtsklick → Optionen → Im Dock behalten) öffnet ein Klick darauf die
  Notizen. Wirkt, solange Tippi läuft; läuft Tippi nicht, startet der erste Klick die App.
  Auch ein erneutes Öffnen per Finder oder Spotlight zeigt jetzt die Notizen.

### Intern

- 23 neue Tests (Varianten-Parser und -Ersetzung, Darstellung, Dock-Weiterleitung),
  353 insgesamt.

## [2.13.0] — 2026-09-25

### Geändert

- **OpenAI-Standard ist jetzt GPT-6 Luna — halb so teuer und ohne Denkpause.**
  `gpt-6-luna` kostet $0.10/$0.50 pro Million Tokens statt $0.20/$1.20 bei
  `gpt-5.6-luna`. Es ist ein Reasoning-Modell und würde ohne Anweisung bei jeder
  Anfrage auf Stufe „medium" nachdenken. Tippi schickt deshalb
  `reasoning_effort: "none"` mit (neues Feld im Request, nur für GPT-6 Luna und
  Sol). Ohne das Feld hätte der Wechsel sogar gar nicht funktioniert: Mit
  Denkstufe lehnt OpenAI die Temperatur ab (HTTP 400). Premium-Preset ist
  GPT-6 Sol, GPT-5.6 Terra bleibt als Mittelweg. Wer GPT-5.6 Luna oder Sol
  ausdrücklich gewählt hat, behält sie — beide laufen weiter.
- **Anthropic-Premium ist jetzt Claude Opus 5.5** (günstiger und schneller als
  Opus 5, das weiter wählbar bleibt).

### Behoben

- **Zwei OpenRouter-Modelle hatten falsche IDs.** `google/gemini-flash-latest`
  gibt es bei OpenRouter nicht (HTTP 404) — richtig ist
  `~google/gemini-flash-latest`. `anthropic/claude-haiku-4-5` lief nur noch als
  Umleitung auf `anthropic/claude-haiku-4.5`. Beide Presets korrigiert; wer eine
  der alten IDs gespeichert hat, wird beim Start umgestellt. Gefunden über die
  Modell-News der Newsletter-Auswertung, einzeln gegen OpenRouters Katalog
  geprüft.
- **Hilfe „Welches Modell?" empfahl ein abgeschaltetes Modell** (Groq Llama
  3.1 8B Instant, seit Juni abgeschaltet) — jetzt GPT-OSS 20B.

### Intern

- **SwiftLint** eingeführt: `make lint`, und `make release` bricht bei einem
  Verstoß ab. 346 Befunde auf 0, ohne Verhaltensänderung.
- Neue Tests: Migration der OpenRouter-IDs, Konsistenz von Presets und
  Migrationszielen, `reasoning_effort` im echten Request-Body (330 Tests).

## [2.12.5] — 2026-09-24

### Behoben

- **Das Update-Fenster lag wieder hinter anderen Apps.** Michael: „Das
  Update-Fenster bei Tippi und Kalli fokussiert wieder oder immer noch nicht im
  Vordergrund. Das irritiert!"

  Der Fix aus 1.24.0 (Fenster abwarten, dann `orderFrontRegardless()`) wirkt
  nur, wenn man selbst auf „Nach Updates suchen…" klickt — gemessen: Fenster auf
  Platz 1. Bei einer **automatischen** Prüfung kann er unter macOS 27 nicht mehr
  wirken: Sparkle zeigt das Fenster bei Apps ohne Dock-Symbol laut eigener Doku
  „behind other running applications", und macOS lässt eine App ohne
  Nutzeraktion nicht nach vorn. Sparkle protokollierte die Lücke selbst („does
  not implement gentle reminders"). Auch direkt nach dem Start, wo Sparkle
  „Fenster vorn" meldete, lag es gemessen auf Platz 3.

  Jetzt: **kein Fenster bei automatischer Prüfung**, sondern die Mitteilung
  „Tippi … ist da" und im Menü „Update auf … bereit". Ein Klick auf eins von
  beiden öffnet das Fenster — als Nutzeraktion, also vorn. Tippi hat dafür
  erstmals einen Mitteilungs-Delegate (vorher tat ein Klick auf eine
  Tippi-Mitteilung nichts außer die App zu aktivieren).

- **Einstellungs-Sync konnte sich endlos selbst aufrufen.** Schreibt iCloud
  nicht mit (Build ohne iCloud-Berechtigung), löste der Zeitstempel-Schreibvorgang
  sofort den nächsten Push aus — Stapelüberlauf beim Start, gefunden an einer
  Testversion. Jetzt mit Wiedereintrittssperre; ein neuer Test mit „tauber"
  iCloud stellt den Fall nach (vor der Sperre: Absturz, danach grün).

## [2.12.4] — 2026-09-24

### Behoben

- **Die Auswahlleiste blieb stehen, obwohl man längst woanders war.**
  Michaels Befund: „Wenn man Text markiert und ein anderes Fenster öffnet oder
  woanders hingeht, bleibt das Pop-up offen. Das sollte schließen, wenn der
  Mauszeiger sich weiter weg entfernt."

  Bisher schloss die Leiste nur bei einem Klick, bei Escape oder nach fünf
  Sekunden ohne Maus darauf. Neu dazu:
  - **Maus weit weg** — mehr als rund 3 cm vom Bereich aus Leiste *und*
    markiertem Text: Die Leiste geht innerhalb einer halben Sekunde zu. Gemessen
    wird bewusst ab beiden zusammen: Am Ende einer langen markierten Zeile steht
    die Maus sonst schon beim Erscheinen zu weit von der mittig sitzenden Leiste
    weg, und man käme nie an sie heran.
  - **App-Wechsel** — ⌘-Tab, Dock, Mission Control: sofort zu. Dabei gibt es
    keinen Klick, den die Leiste hätte sehen können.

- **Nach einem Klick daneben blitzte die Leiste noch einmal auf.**
  „Wenn ich woanders klicke, popt das Pop-up kurz auf. Besser wäre, wenn es bei
  Entfernen gar nicht mehr angezeigt wird."

  Tippi prüft nach **jedem** Loslassen der Maustaste, ob Text markiert ist. Viele
  Klicks — Menüleiste, Dock, eine Symbolleiste — lassen die Markierung stehen,
  also kam die Leiste zurück und wurde gleich wieder zugemacht. Jetzt merkt sich
  Tippi eine Markierung, deren Leiste ohne Aktion geschlossen wurde. Für genau
  diese erscheint sie erst wieder, wenn die Maustaste **auf** dem markierten Text
  losgelassen wird — also beim bewussten Neu-Markieren.

  **Grenze:** Apps, die Tippi nicht sagen, wo die Markierung auf dem Bildschirm
  liegt (manche Electron-Apps), behalten das alte Verhalten — dort lässt sich ein
  Klick auf den Text nicht von einem Klick daneben unterscheiden.

- **„Was ist neu“ zeigte seit 2.12.2 wörtlich `\n\n` zwischen den Einträgen**
  statt einer Leerzeile — in den Strings stand ein maskierter Backslash. Deutsch
  und Englisch repariert.

### Doku

- `make build` signiert seit 2.9.1 mit **Apple Development**, nicht mit Developer
  ID — README und `CLAUDE.md` behaupteten noch das Gegenteil. Neu dokumentiert:
  macOS führt pro Bundle-ID nur einen Bedienungshilfen-Eintrag, lokaler Build und
  installierte Release verdrängen sich darin gegenseitig. Für Tests daneben gibt
  es jetzt `scripts/devid-testbuild.sh` (Developer-ID-Build ohne Veröffentlichung).

## [2.12.3] — 2026-09-22

### Behoben

- **Bildschirm-OCR: Ein Pop-Up war weg, bevor man es auswählen konnte.**
  Michaels Befund: „Wenn ich einen Text aus einem Bild extrahieren würde oder
  aus einem Pop-Up extrahieren würde, darf dieses Pop-Up nicht schließen, sonst
  kann ich keine Auswahl treffen."

  Die Reihenfolge war verkehrt. Das Auswahl-Overlay ruft
  `NSApp.activate(ignoringOtherApps:)` — und das schließt **jedes** Pop-Up, Menü
  und Tooltip. Aufgenommen wurde erst **nach** der Auswahl, also von einem
  Bildschirm, auf dem das Gesuchte nicht mehr war. Bilder funktionierten, weil
  die nicht verschwinden; alles Fokus-Empfindliche nicht.

  **Jetzt freeze-first:** Beim Tastendruck wird sofort jeder Bildschirm
  aufgenommen, und die Auswahl läuft auf dem **Standbild**. Das Pop-Up ist im
  Bild, unabhängig davon, ob es real noch offen ist. Das Overlay zeigt dieses
  Standbild — man sieht also genau, was aufgenommen wurde.

  **Nebengewinn:** Eine fehlende Bildschirmaufnahme-Berechtigung fällt jetzt
  **vor** dem Aufziehen auf statt danach.

  **Grenze, die bleibt:** Echte Menüs (Menüleiste, Kontextmenüs) laufen in einer
  eigenen Event-Schleife und verschlucken globale Tastenkürzel — dort kommt der
  Hotkey mit hoher Wahrscheinlichkeit gar nicht an. Das bräuchte einen Vorlauf
  („in 5 Sekunden aufnehmen"), wie Apples Bildschirmfoto-Werkzeug. Bewusst
  nicht in dieser Version.

### Neu

- **11 Tests für die Koordinaten-Umrechnung** (311 gesamt). Sie prüfen genau die
  Stelle, an der beim ersten OCR-Anlauf ein **Spiegelungsfehler** saß: AppKit
  zählt Y von unten, ein `CGImage` von oben — wer oben auswählte, bekam unten,
  und es fiel nicht als Fehler auf, sondern als „kein Text gefunden".

  Die Umrechnung ist dafür als **reine Funktion** herausgezogen
  (`ScreenTextCapture.cropRect`) und ohne Bildschirm, ohne Aufnahme und ohne
  Berechtigung prüfbar. Durch Mutationsprobe abgenommen: Nimmt man die
  Y-Umkehrung heraus, fallen fünf der elf Tests.

  Mitgeprüft: zweiter Bildschirm rechts und oberhalb (eigener Ursprung), Retina
  und Nicht-Retina, unterschiedliche Skalierung in X und Y, Vollbild-Auswahl,
  Haarlinien-Auswahl (mindestens ein Pixel), Bildschirmframe der Größe Null.

### Geändert

- **`docs/SECURE-DESIGN-screen-ocr.md` (I-3) nachgezogen.** Freeze-first hält
  kurzzeitig **ein Vollbild je Display** im Speicher statt nur des Ausschnitts —
  eine echte Vergrößerung dieses Postens, keine Umsetzungsdetail-Änderung. Die
  Abwägung, die Gegenmaßnahmen und das getragene Restrisiko stehen dort. An
  Vision geht weiterhin **nur der Ausschnitt**, weiterhin nichts auf die Platte.

## [2.12.2] — 2026-09-21

### Added

- **Zeilenumbrüche zusammenführen** (Einstellungen → Hotkeys, ab Werk an).
  Die Texterkennung liefert jede *Bildschirmzeile* einzeln — das ist eine
  Eigenschaft des Layouts, nicht des Textes. Beim Einfügen stand deshalb mitten
  im Satz ein Umbruch.

  Bewusst kein pauschales Löschen aller Umbrüche: Das macht aus einem Text eine
  Wurst, in der Absätze verschwinden und Aufzählungen aneinanderkleben.
  Unterschieden wird, **welcher Umbruch Layout ist und welcher Bedeutung trägt**:
  Leerzeilen, Satzenden, Doppelpunkte, Aufzählungszeichen und nummerierte
  Listen beginnen einen neuen Block; alles andere wird zu Fließtext verbunden.
  Ein Trennstrich am Zeilenende wird zusammengezogen, ohne Leerzeichen
  („Mo-\nnate" → „Monate"), und eine Abkürzung wie „z. B." erzeugt keinen
  falschen Absatz.

  Für Code oder Tabellen abschaltbar — dort trägt jede Zeile Bedeutung.

## [2.12.1] — 2026-09-21

### Fixed

- **Bildschirm-OCR erfasste den falschen Bereich.** Das Auswahlrechteck kommt
  aus AppKit (Ursprung unten links, Y wächst nach oben), `sourceRect` von
  ScreenCaptureKit erwartet CoreGraphics (Ursprung oben links, Y wächst nach
  unten). Ohne Umrechnung wurde ein vertikal gespiegelter Ausschnitt
  aufgenommen — wer oben auswählte, bekam unten. Das meldete sich nicht als
  Fehler, sondern als „In diesem Ausschnitt wurde kein Text gefunden", weil an
  der gespiegelten Stelle meist nichts steht.

- **Fehlende Berechtigung sah aus wie fehlender Text.** ScreenCaptureKit meldet
  einen fehlenden Bildschirmaufnahme-Zugriff **nicht** als Fehler — es liefert
  ein schwarzes Bild. Die Meldung war dadurch dieselbe wie bei einem leeren
  Ausschnitt, und man suchte am falschen Ende. Ein einfarbiges Ergebnis wird
  jetzt erkannt und führt zu einem Dialog mit dem Weg in die
  Systemeinstellungen — inklusive des Hinweises, dass Tippi danach **neu
  gestartet** werden muss, sonst bleibt der Zugriff schwarz.

- **Messpunkt ergänzt:** Die Geometrie des Ausschnitts (Koordinaten, Größe,
  Bildschirm) wird protokolliert. Beim ersten Fehlschlag gab es nichts zu
  messen — nur die Vermutung. Inhalte werden weiterhin nie protokolliert.

## [2.12.0] — 2026-09-21

### Added

- **Text aus einem Bildschirmausschnitt lesen.** Hotkey drücken, Rechteck
  aufziehen, der erkannte Text liegt in der Zwischenablage. Die Erkennung läuft
  lokal über Apples Vision-Framework (Deutsch und Englisch), die Aufnahme über
  ScreenCaptureKit. Standard-Hotkey ⌥⌘2, belegbar.

  **Ab Werk ausgeschaltet** — anders als Übersetzen, Emoji und Notizen. Die
  Funktion verlangt die Berechtigung „Bildschirmaufnahme", und die ist eine
  Dauervollmacht: einmal erteilt, kann Tippi jederzeit den gesamten Bildschirm
  lesen. Zusammen mit dem vorhandenen Bedienungshilfen-Zugriff ergäbe das
  „sieht alles und schreibt überall". Wer die Funktion nicht braucht, soll die
  Vollmacht nie erteilen müssen. Abgefragt wird sie erst beim ersten Auslösen.

  **Das Bild berührt nie die Platte.** Deshalb ScreenCaptureKit statt
  `screencapture -i`: Letzteres schreibt eine PNG-Datei, die bei einem Absturz
  zwischen Aufnahme und Löschen liegen bliebe. Kein Verlauf, kein Cache.
  Protokolliert werden nur Vorgang und Zeichenzahl — **nie der erkannte Text**,
  auch nicht in Fehlermeldungen.

  **Universal Clipboard wird unterdrückt** (`prepareForNewContents(with: .currentHostOnly)`).
  Ohne das synchronisiert macOS die Zwischenablage über Handoff auf iPhone und
  iPad — ein erfasstes Passwort verließe damit das Gerät, obwohl an dieser
  Funktion keine Zeile Netzwerkcode steht. Bewusst ohne Schalter: Eine
  Einstellung, die das aufhebt, macht die Zusage unzuverlässig.

  Optional lässt sich der Text zusätzlich vor Zwischenablage-Verläufen
  (Raycast, Alfred, Paste) verbergen — ab Werk aus, damit er im Alltag
  auffindbar bleibt.

  Drei unabhängige Abbruchwege für das Auswahl-Overlay: ESC, Rechtsklick und
  eine harte Zeitgrenze von 60 Sekunden. Ein unsichtbares Fenster über dem
  ganzen Bildschirm darf bei einer Autostart-App nicht hängen bleiben.

  Entworfen mit `rafter-secure-design` vor der ersten Zeile Code; die
  Abwägungen stehen in `docs/SECURE-DESIGN-screen-ocr.md`.

- **Hilfe in den Einstellungen** erklärt die Funktion, warum sie ab Werk aus ist
  und was die Berechtigung umfasst (Deutsch und Englisch).

## [2.11.9] — 2026-09-20

Nur Dokumentation — die eingebaute Hilfe hinkte den letzten fünf Versionen
hinterher.

### Changed

- **Die Hilfe in den Einstellungen kennt jetzt, was heute dazukam.** „Notizen"
  erklärt den Sync zwischen Macs und warum die Notiz, an der du schreibst, nie
  überschrieben wird. „Fehlersuche" erklärt die neue Anzeige in der Menüleiste
  und die Mitteilung. „MLX" erklärt, was passiert, wenn ein alter Serverprozess
  den Port blockiert. „Sprache" sagt, wie zurückhaltend die Diktat-Glättung
  arbeitet und warum.

- Website, README, Architektur-Übersicht und die Beitragsanleitung auf denselben
  Stand gebracht.

## [2.11.8] — 2026-09-20

### Fixed

- **Markierter Text im Notizfenster zeigt wieder die Aktionsleiste.** Die
  Ausnahme fürs Notizfenster existierte bereits — sie wurde nur eine Ebene
  früher abgefangen und kam nie zum Zug.

### Changed

- **Die Diktat-Glättung arbeitet jetzt deutlich zurückhaltender.** Sie lief
  bisher mit derselben Einstellung wie das Umschreiben von Texten, obwohl ihre
  Aufgabe das Gegenteil ist: möglichst wenig verändern. Das Ergebnis bleibt
  näher an dem, was du gesagt hast. Alle anderen KI-Funktionen sind unverändert.

## [2.11.7] — 2026-09-20

### Fixed

- **„Server starten" scheiterte immer wieder, egal welches Modell.** Ursache war
  nicht das Modell, sondern der Port: Ein Serverprozess aus einem früheren
  Tippi-Absturz hielt ihn besetzt. Er nahm Verbindungen an, antwortete aber nie —
  und blockierte damit jeden neuen Start. Tippi räumt so einen hängengebliebenen
  Server jetzt weg, bevor es einen neuen startet, und prüft danach nach, ob der
  Port wirklich frei ist. Hält ein **fremdes** Programm den Port, wird nichts
  beendet; die Meldung nennt stattdessen Programm und Prozessnummer.

- **Die MLX-Meldungen sind jetzt auf Deutsch.** Sie waren englisch, mitten in
  einer deutschen Oberfläche.

## [2.11.6] — 2026-09-20

Notfall-Korrektur zu 2.11.5. Wer 2.11.5 installiert hat, sollte sofort
aktualisieren.

### Fixed

- **Tippi startete nicht mehr.** Die in 2.11.5 neu hinzugekommene
  Fehlermeldung ließ die App beim Start abstürzen — und zwar genau dann, wenn
  tatsächlich ein Problem zu melden war. Lief alles normal, fiel nichts auf;
  stand dagegen zum Beispiel der lokale Server nicht bereit, beendete sich
  Tippi, bevor das Symbol in der Menüleiste erschien. Ursache war eine falsche
  Annahme darüber, in welchem Ausführungskontext die Rückmeldung des
  Mitteilungssystems eintrifft. Behoben und am laufenden Programm nachgeprüft.

## [2.11.5] — 2026-09-20

Tippi sagt jetzt, was nicht geht und was du dagegen tun kannst — statt nur
„Fehler". Dazu Notizen, die zwischen deinen Macs ankommen, ohne dass du etwas
anklicken musst.

### Fixed

- **Die Menüleiste nennt die Ursache.** Stand dort bisher nur „Fehler", steht
  jetzt zum Beispiel „Fehler — Lokaler Server läuft nicht". Direkt darunter eine
  zweite Zeile mit dem konkreten nächsten Schritt; ein Klick darauf öffnet die
  Stelle in den Einstellungen, an der es behoben wird. Solange alles läuft, ist
  die Zeile nicht da.

- **Tippi meldet sich, wenn etwas ausfällt.** Vorher musstest du zufällig in die
  Einstellungen schauen, um von einem Problem zu erfahren. Jetzt kommt eine
  Mitteilung — einmal pro neuem Problem, nicht wiederholt, und ohne Ton. Wenn du
  Mitteilungen nicht erlaubst, steht weiterhin alles im Menü.

- **Die MLX-Meldung zeigt nicht mehr auf die falsche Ursache.** Ein bereits
  vollständig heruntergeladenes Modell meldete „Model download stalled — prüfe
  die Verbindung", obwohl alle Dateien auf der Platte lagen und der Server in
  einer Sekunde startete. Ein fertig geladenes Modell gibt eine einzige Zeile aus
  und schweigt danach, während mehrere Gigabyte in den Speicher wandern — genau
  dieses Schweigen wurde als Abbruch gedeutet. Tippi unterscheidet jetzt, ob
  tatsächlich Daten geflossen sind, und rät nur dann zur Verbindungsprüfung.

### Added

- **Notizen vom anderen Mac erscheinen von selbst.** Bisher las Tippi den Ordner
  nur beim Öffnen des Fensters, seit 2.11.4 zusätzlich beim Hineinklicken. Jetzt
  kommen Änderungen an, während das Fenster offen steht. Die Notiz, an der du
  gerade schreibst, wird dabei nie überschrieben — die Änderung wartet, und die
  Fußzeile sagt dir, dass eine wartet. Gelöscht wird über diesen Weg nichts: eine
  Datei, die iCloud gerade noch nicht geladen hat, sieht aus wie eine gelöschte,
  und Notizen haben keinen Papierkorb.

## [2.11.4] — 2026-09-20

Zwei Dinge im Notizfenster, die aussahen wie kaputt und es nicht waren.

### Fixed

- **Kürzel funktionieren wieder im Notizfenster.** Tippst du dort `:kürzel`,
  wird es jetzt ersetzt wie in jeder anderen App. Tippi hatte die Ersetzung
  überall unterdrückt, solange ein eigenes Fenster vorne war — gedacht war das
  nur für das Eingabefeld in den Einstellungen, in dem man ein Kürzel gerade
  *anlegt*. Dort bleibt es weiterhin aus, denn dort soll es sich nicht selbst
  ersetzen.

- **Notizen vom anderen Mac erscheinen, sobald du das Fenster anklickst.**
  Die Notizen wurden die ganze Zeit korrekt über iCloud übertragen — die Liste
  hat es nur nicht bemerkt. Sie las bisher ausschließlich beim Öffnen des
  Fensters von der Platte. Stand das Fenster offen, während der andere Mac
  schrieb, blieb die neue Notiz unsichtbar. Jetzt wird beim Wechsel zum
  Notizfenster und beim Wechsel zu Tippi neu gelesen. Auch das Schließen und
  Wiederöffnen zeigt jetzt den aktuellen Stand — vorher blieb dabei die erste
  geladene Liste stehen.

## [2.11.3] — 2026-09-19

Drei Stellen, die dasselbe taten, sind jetzt eine. Dabei kam ein Absturz zum
Vorschein, den vorher niemand gesehen hatte.

### Fixed

- **Tippi stürzt nicht mehr ab, wenn du im Notizfenster löschst, während die
  KI arbeitet.** Tippi merkt sich beim Auslösen, welche Stelle ersetzt werden
  soll. Verkürzt du den Text, während die Antwort noch läuft, zeigt diese
  Stelle ins Leere — und das beendete die App auf der Stelle. Tippi lässt die
  Ersetzung jetzt aus, statt abzustürzen.

- **Die Emoji-Vorschlagsliste sieht wieder aus wie der Rest.** Sie rendert als
  Glas statt als flache helle Fläche. Der Fix dafür gab es seit 2.9.1 schon —
  er war nur in einer von zwei baugleichen Kopien gelandet.

- **Die Aktivitätsanzeige in der Menüleiste leuchtet wieder.** Bei laufender
  KI-Antwort blieb sie dunkel, weil der normale Weg (Antwort wächst live mit)
  die Anzeige nie eingeschaltet hat. Nur der seltenere Weg tat es.

### Internal

- Die drei Kopien der Ersetzungs-Kette (eigenes Notizfenster → Bedienungshilfen
  → Zwischenablage) sind zu einer zusammengeführt: `ReplacementTarget` und
  `ReplacementWriter`. Dieselbe Verdopplung hatte denselben Fehler zweimal
  erzeugt — zuletzt in 2.11.2, als Übersetzungen im Notizfenster in einer
  fremden App landeten. Wohin ein Ergebnis geschrieben wird, entscheidet jetzt
  genau eine Stelle. 11 neue Tests.
- `NonKeyPanel` und `ClickableHostingView` existierten zweimal und waren
  auseinandergelaufen; jetzt geteilt in `NonKeyPanelChrome.swift`.

## [2.11.2] — 2026-09-19

Ein Audit über den gesamten Code vor der nächsten großen Version. Elf Befunde,
alle behoben. Zwei davon hätten dich echtes Vertrauen kosten können.

### Fixed

- **Eigene Prompts wandern wieder auf deinen anderen Mac.** In 2.11.1 hatte
  eine Sicherheitsprüfung, die eigentlich die Wörter schützen sollte, die
  Prompts versehentlich komplett blockiert — die beiden werden intern
  unterschiedlich gespeichert, die Prüfung kannte nur die eine Form. Wörter
  kamen an, Prompts nie. Beide Macs schoben sich dabei endlos Daten zu, die
  keiner annahm.

- **Tippi schickt keine alten Zwischenablage-Inhalte mehr an die KI.** In
  Apps, die ein Kopieren zwar bestätigen, aber nichts schreiben, konnte statt
  deiner Auswahl der **vorherige** Inhalt deiner Zwischenablage verarbeitet
  und eingefügt werden — im ungünstigsten Fall ein kurz zuvor kopiertes
  Passwort. Tippi verlangt jetzt einen Beweis, dass wirklich kopiert wurde,
  und gibt lieber gar nichts zurück.

- **Tippen öffnet nicht mehr das Mikrofon.** Im Modus „Tippen oder Halten"
  reichte es, die rechte Umschalttaste beim Schreiben länger gedrückt zu
  halten — beim Markieren mit Umschalt+Pfeil oder in Großbuchstaben-Passagen —,
  um unbemerkt eine Aufnahme zu starten, die beim Loslassen in den Text
  geschrieben wurde.

- **Notizen können nicht mehr verschwinden.** Zwei Speichervorgänge, die sich
  überlappten, konnten sich gegenseitig die Datei löschen. Am wahrscheinlichsten
  genau dann, wenn du die erste Zeile änderst — also den Titel.

- **Übersetzen im Notizfenster schreibt dorthin, wo du bist.** Bisher landete
  die Übersetzung in der App, die vorher im Vordergrund war, und wurde auch
  von dort gelesen.

- **Das Übersetzen-Fenster bleibt offen.** Ein zweiter Tastendruck, während es
  noch lud, schloss es sofort wieder.

- **Der Modellwechsel bei lokalen Modellen findet wirklich statt.** Bisher
  konnte Tippi den alten, gerade beendeten Server für den neuen halten und
  weiterbenutzen — gemeldet wurde Erfolg, gewechselt wurde nichts.

- **Tippi bremst große Apps nicht mehr aus.** Beim Erfassen von Text in sehr
  verschachtelten Fenstern (Electron-Apps, große Projekte) konnte die
  Menüleiste samt aller Fenster für die Dauer der Suche einfrieren. Die Suche
  hat jetzt ein Zeitlimit.

- **Kein Mitschreiben deiner Klicks mehr.** Die Auswahl-Leiste hat bei
  aktivem Feature jeden Mausklick dauerhaft ins Systemprotokoll geschrieben,
  inklusive der App, in der er stattfand.

### Internal

- Beide verbliebenen Compiler-Warnungen behoben, darunter eine, die unter der
  nächsten Swift-Version den Build gebrochen hätte.
- Die Adresse des lokalen Modell-Servers ist jetzt fest auf `127.0.0.1`
  gesetzt, statt sie vom Standardwert einer Fremdkomponente zu erben.
- 227 Tests (von 221), alle grün. Sicherheitsprüfung über Abhängigkeiten und
  Code: ohne Befund.

## [2.11.1] — 2026-09-19

### Fixed

- **Eigene Wörter, die es schon vor 2.11.0 gab, wandern jetzt wirklich mit.**
  Der Abgleich sprang bisher nur an, wenn sich etwas *änderte*. Wer seine
  Wörter längst eingetragen hatte und dann auf 2.11.0 aktualisierte, änderte
  aber nichts mehr — die Liste wurde nie hochgeladen. Auf dem anderen Mac kam
  entsprechend nie etwas an. Beide Rechner waren in Ordnung, iCloud war in
  Ordnung, und genau deshalb war der Fehler so schwer zu sehen: Es sah aus,
  als wäre alles synchronisiert. Ab sofort lädt Tippi den vorhandenen Bestand
  beim Start hoch, ohne dass du etwas anfassen musst.

- **Beim allerersten Abgleich gehen keine Wörter mehr verloren.** Hatten beide
  Macs eigene Listen, gewann bisher der, der zuerst dran war — der andere fand
  seine Wörter ersetzt vor. Jetzt werden die Listen zusammengeführt. Eine
  Schreibweise, die du hier ergänzt hast, entwertet keine, die du dort ergänzt
  hast. Ab dem zweiten Abgleich gilt wie bisher: die jüngere Änderung zählt.

- **Ein unerwarteter Wert aus iCloud löscht die Wörter nicht mehr.** Stand dort
  etwas, das keine Wortliste ist, wurde es übernommen — und die Liste war
  danach leer, ohne Hinweis. Tippi lehnt solche Werte jetzt ab und behält, was
  auf diesem Mac liegt.

### Added

- **Tippi schaut nach einem Update noch einmal nach, ob schon das nächste
  bereitsteht.** Sparkle bietet immer den Stand an, den es im Moment der
  Abfrage vorfindet. Erscheinen zwei Versionen kurz hintereinander — 2.10.0
  und 2.11.0 lagen 42 Minuten auseinander —, landet man auf der älteren und
  merkt es nicht: Der Neustart sagt nichts dazu, und die nächste planmäßige
  Prüfung kann einen Tag entfernt sein. Die Nachprüfung läuft im Hintergrund
  und meldet sich nur, wenn es tatsächlich etwas gibt.

## [2.11.0] — 2026-09-15

### Added

- **Eigene Wörter und eigene Prompts wandern über iCloud auf deine anderen
  Macs.** Eine Hausschreibweise ist eine Eigenschaft deines Schreibens, kein
  Merkmal eines Geräts — sie zweimal einzutippen war schlicht überflüssige
  Arbeit. Nichts einzurichten: Bist du auf beiden Macs mit derselben Apple-ID
  angemeldet, passiert es von selbst.

  **Was bewusst nicht mitwandert**, jeweils aus einem konkreten Grund:

  - **API-Schlüssel.** Sie liegen im Schlüsselbund und bleiben dort. Apple
    synchronisiert den Schlüsselbund über iCloud — das ist der Kanal, der für
    Geheimnisse gebaut wurde. Der Einstellungsspeicher ist es nicht.
  - **Die Freigabe von Shell-Kürzeln.** Der Schlüssel, mit dem sie signiert
    wird, ist an das jeweilige Gerät gebunden. Wanderte er mit, würde eine
    Freigabe auf einem Mac überall gelten — auch von einem Rechner aus, der
    kompromittiert ist. Ein synchronisiertes Shell-Kürzel fragt auf dem zweiten
    Mac deshalb erneut nach. Das ist beabsichtigt.
  - **Die Wahl des lokalen Modells und der MLX-Port.** Beide hängen an der
    Hardware. Ein Modell, das auf einem Mac mit viel Speicher die richtige Wahl
    ist, ist auf einem kleineren nicht dieselbe Wahl, sondern die falsche.
  - **Alles, was einen Pfad enthält** — der überwachte Kürzel-Ordner, die Liste
    importierter Dateien. Ein Pfad ist eine Aussage über genau ein Dateisystem.

  Bei gleichzeitigen Änderungen auf zwei Macs gewinnt die neuere. Der
  iCloud-Speicher würde von sich aus stumpf den zuletzt geschriebenen Wert
  nehmen und die andere Seite verwerfen; jeder Wert trägt deshalb einen
  Zeitstempel, und ein ankommender Wert wird nur übernommen, wenn er wirklich
  neuer ist als das, was dieser Mac zuletzt gesehen hat.

### Fixed

- **Die Modell-Liste sagt jetzt, worauf sich „6 Fehler" bezieht.** Die Zahl kam
  aus zehn echten deutschen Diktaten, stand aber ohne Bezugsgröße da. Jetzt
  „fehlerfrei bei 10 Testdiktaten" beziehungsweise „6 Fehler bei 10
  Testdiktaten".

- **Der Beschreibungstext über der Modell-Auswahl nannte Modelle, die es nicht
  mehr gibt.** Dort stand weiterhin „Standard: Llama 3.2 3B" mit dem Hinweis auf
  „8B/14B-Presets" — keines dieser drei Modelle steht seit 2.10.0 noch zur
  Wahl, und voreingestellt ist Gemma 4 E2B. Der MLX-Hilfetext war ebenso
  veraltet. Beide beschrieben damit eine App, die es nicht gibt, gegenüber
  genau dem Publikum, das es am wenigsten nachprüfen kann.

## [2.10.0] — 2026-09-15

### Added

- **Eigene Wörter.** Eine Liste von Begriffen, die genau so geschrieben werden
  sollen, wie du sie einträgst — Marken, Produkt- und Eigennamen, Fachbegriffe.
  Zu finden unter Einstellungen → Wörterbuch & Snippets → Eigene Wörter.

  Die Liste fügt nie Wörter ein, die nicht gesagt wurden, und ändert keine
  anderen Wörter, damit sie den Einträgen ähneln. Sie korrigiert ausschließlich
  Schreibweise und Groß-/Kleinschreibung der eingetragenen Begriffe.

  Hintergrund: Sprachmodelle hören einen Namen korrekt, normalisieren aber
  dessen Schreibweise auf das, was wie ein gewöhnliches Wort aussieht — aus
  CINEWEB wird CineWeb. Eine Hausschreibweise lässt sich nicht erraten, sie
  muss hinterlegt werden.

- **Espanso-Kürzel importieren statt nur referenzieren.** Kürzel wandern in
  Tippis eigenen Speicher und überleben damit Pfadänderungen. Kürzel ohne
  Shell-Befehle sind sofort aktiv; Kürzel mit Shell-Befehl fragen einmal nach —
  pro Kürzel, mit dem Befehl im Klartext. Die Freigabe wird kryptografisch an
  genau diesen Befehl gebunden und vor jeder Ausführung erneut geprüft. Ändert
  sich der Befehl, fragt Tippi erneut.

- **Fortschrittsanzeige beim Laden lokaler Modelle.** Bisher lud der erste
  Start eines MLX-Modells mehrere Gigabyte, ohne dass die App etwas anzeigte,
  und meldete anschließend fälschlich einen Serverfehler.

### Changed

- **Standard-Modell für die lokale Diktat-Bereinigung ist jetzt Gemma 4 E2B.**
  Gemessen an zehn echten deutschen Diktaten, mit Tippis eigenem Prompt und auf
  demselben Weg, den die App produktiv nutzt:

  | Modell | Beanstandungen | ⌀ Zeit | Download |
  |---|---|---|---|
  | Gemma 4 E2B | 0 | 0,52 s | 3,6 GB |
  | Qwen 3.5 4B | 0 | 0,89 s | 3,1 GB |
  | Qwen 3.5 2B (bisher Standard) | 6 | 0,68 s | 1,7 GB |

  Bewertet wurde Füllwort-Entfernung, Substantiv-Großschreibung, Kommasetzung,
  Selbstkorrekturen, Markenschreibweise und ob das Modell den Text bereinigt
  statt darauf zu antworten. Eine bereits getroffene Modellwahl bleibt
  unangetastet — nur die Voreinstellung für Neuinstallationen ändert sich.

  Qwen 3.5 2B bleibt für 8-GB-Macs wählbar, mit benanntem Kompromiss: Es ließ
  Füllwörter stehen, behielt verworfene Satzteile, vergaß zweimal das
  Satzendezeichen und ignorierte die eigene Wortliste, welche die beiden
  größeren Modelle zuverlässig umsetzten.

- **Die Modell-Liste nennt jetzt Messwerte statt Adjektive** und zeigt die
  echte Downloadgröße direkt bei der Auswahl. Sechs von sieben Einträgen waren
  eine bis drei Modellgenerationen alt; ausgerechnet der als „Premium"
  empfohlene war der schlechteste Kompromiss der Liste.

- **Importierte Kürzel zeigen ihre Herkunftsdatei**, und ein Kürzel, das von
  einem gleichnamigen aus einer anderen Datei verdrängt wird, ist als
  „Überschrieben" gekennzeichnet. Zwei Dateien dürfen dasselbe Kürzel
  definieren — bisher war weder erkennbar, dass es eine Überschneidung gab,
  noch welcher der beiden fast identischen Einträge tatsächlich wirkt.

- **Einstellungen als Seitenleiste, und größenveränderbar.** Neun Tabs in einem
  auf 640×580 festgenagelten Fenster waren unübersichtlich geworden, und lange
  Bereiche scrollten in einem Kasten, der nicht wachsen konnte — das Fenster
  ließ sich nie vergrößern. Jetzt dasselbe Layout, das macOS für die
  Systemeinstellungen verwendet. Inhaltlich wurde nichts entfernt.

### Removed

- **Espanso-Dateien werden nicht mehr direkt ausgeführt.** Bisher konnte Tippi
  eine Match-Datei im Ordner live mitlesen, sobald du sie einmal freigegeben
  hattest. Diese Freigabe war fälschbar: Sie beruhte auf einem Fingerabdruck
  der Datei, den jedes Programm unter deinem Benutzer selbst berechnen und in
  die Einstellungsdatei schreiben konnte — die Rückfrage erschien dann nie und
  die hinterlegten Befehle liefen. Im Pre-Release-Audit an zwei echten
  Freigaben nachgestellt.

  **Was das für dich bedeutet:** Deine Dateien werden weiterhin angezeigt, aber
  du musst sie einmal über „Importieren" übernehmen, damit ihre Kürzel wieder
  funktionieren. Danach gilt der stärkere Schutz: Zustimmung pro Kürzel,
  kryptografisch an den konkreten Befehl gebunden.

### Fixed

- **Kürzel aus älteren Tippi-Versionen werden beim Update mitgenommen.**
  Versionen bis 2.3.0 schrieben Wochentags-Kürzel ohne Angabe der Sprachumgebung.
  Die neue Prüfung, die nur noch selbst erzeugte Befehle ausführt, hätte genau
  diese Kürzel wortlos stillgelegt: Der Trigger hätte nichts mehr getan, das
  Kürzel aber unverändert in den Einstellungen gestanden. Sie werden jetzt beim
  Laden auf die aktuelle Schreibweise gebracht, was nebenbei einen englischen
  Monatsnamen in deutschen Datumsangaben behebt.

- **Ein lokal gewähltes Modell schickt keinen Text mehr in die Cloud.**
  War MLX oder Ollama als Anbieter eingestellt und der lokale Server lief nicht,
  wich Tippi auf den nächsten Anbieter mit hinterlegtem Schlüssel aus — und das
  war ein Cloud-Dienst. Ohne Rückfrage und ohne Hinweis. Wer lokal wählt, wählt
  damit, dass der Text das Gerät nicht verlässt; das gilt jetzt auch, wenn der
  lokale Server ausfällt. Der Wechsel zwischen zwei lokalen Anbietern bleibt
  erlaubt.

- **Shell-Befehle in Kürzeln laufen mit festgelegtem Suchpfad.** Bisher erbten
  sie die Umgebung des Systems. Wer diese Umgebung verändern konnte, konnte
  damit bestimmen, welches Programm bei einem harmlosen Datums-Kürzel
  tatsächlich startet — die Freigabe bezog sich auf den Befehlstext, nicht auf
  das ausgeführte Programm. Im Audit an einer eigens gebauten App nachgewiesen.

- **Der Pfad zum Spracherkennungs-Programm ist nicht mehr von außen setzbar.**
  Er ließ sich über die Systemeinstellungen-Datenbank überschreiben, ohne dass
  es in Tippi eine Oberfläche dafür gab. Damit konnte fremde Software bestimmen,
  welches Programm beim nächsten Diktat startet — innerhalb einer App mit
  Mikrofon-, Bedienungshilfen- und Eingabeüberwachungsrecht.

- **Eine beschädigte Kürzel-Datei löscht nicht mehr alle Kürzel.** „Datei fehlt"
  und „Datei unlesbar" wurden gleich behandelt: Die Liste kam leer hoch, das
  nächste Speichern überschrieb den unlesbaren Inhalt endgültig. Beide Dateien —
  eigene und importierte Kürzel — melden den Fehler jetzt sichtbar, verweigern
  das Speichern und legen eine Kopie des Originals daneben. Ein Knopf lädt neu,
  sobald die Datei repariert ist.

- **Tippen ist spürbar flüssiger, wenn freigegebene Shell-Kürzel vorhanden sind.**
  Bei jedem Tastendruck wurde deren Signatur gegen den Schlüsselbund geprüft.
  Gemessen: 1,21 ms pro Kürzel und Anschlag, bei zehn Kürzeln also rund zwölf
  Millisekunden — mitten im Eingabepfad. Jetzt 0,008 ms.

- **Die Testsuite lief seit vier Monaten nicht mehr durch.** Zwei eigene
  Signierungsfehler: Debug-Builds erbten `get-task-allow=false` aus der für die
  Notarisierung gedachten Entitlements-Datei, woraufhin der Test-Host nicht
  gesteuert werden konnte und der Lauf ohne Zeitlimit hing; zusätzlich war das
  Test-Bundle ad-hoc ohne Team-ID signiert und ließ sich deshalb nicht laden.
  Ausgelieferte Builds waren nie betroffen.

- **Sicherheitslücke geschlossen:** Ein Shell-Befehl, der von außen in Tippis
  Kürzel-Datei geschrieben wurde, lief bisher ungeprüft. Es laufen jetzt nur
  noch Befehle, die Tippi selbst erzeugt haben kann.

## [2.9.1] — 2026-09-14

> **2.9.0 was never published.** It was built and installed locally on 2026-09-14
> but the release pipeline turned out to be broken (see *Build and release* below),
> so its changes ship here. The 2.9.0 section further down still describes what it
> contained.

### Fixed

- **The selection action bar stopped appearing until Tippi was restarted.** At
  launch macOS often reports Accessibility as not-yet-granted for a moment, and
  all three consumers of that permission give up. The observer that reacts when
  the permission does arrive restarted two of them — the global key monitor and
  the snippet/emoji keystroke watcher — but not `selectionPopupMonitor`. The
  selection bar therefore stayed dead for the rest of the session while hot keys
  and snippets worked, which is exactly the combination that makes a bug look
  like "sometimes it just doesn't work". Measured in the log: at 16:50:50 all
  three reported *not trusted*, at 16:51:20 only the first two came back.
- **Replacing a selection could duplicate the text instead of replacing it.**
  Writing to `kAXSelectedText` overwrites the current selection — with no
  selection it *inserts at the caret*. Tippi restored the captured range first,
  but discarded the result of that call. When an app declined the restore, the
  write appended a second copy next to the original (`Wichtig ist nurWichtig ist
  nur`). The success check afterwards asked only "did the document change at
  all", which appending satisfies just as well as replacing — so the log happily
  reported `replaced`. The range restore is now checked *and* read back, because
  a `.success` status only means the app accepted the message, not that the
  selection moved; Electron-based apps answer success and keep a collapsed
  caret. If the selection cannot be confirmed, Tippi no longer writes and falls
  back to the clipboard path, which uses the app's own real selection.
- **A transform that changed nothing appended a copy of the selection.**
  "Convert umlauts" on text without umlauts, "split underscores" on text without
  any, lowercase on already-lowercase text: the replacement was identical, so
  the document was byte-for-byte unchanged afterwards — which the no-op detector
  reads as "the app ignored the write", falling through to a clipboard paste
  that appended. Identity results are now recognised before anything is written
  and reported as *Nothing to change*.
- **The selection bar appeared in the bottom-left corner of the screen in
  Obsidian and other Electron apps.** They answer the bounds query with an
  all-zero rectangle instead of failing it. The plausibility check only rejected
  bounds that were *too tall*, and a height of zero passes that — so the bar was
  anchored at the screen origin, which on macOS is the bottom-left corner.
  Bounds must now have positive width and height and intersect an actual screen;
  otherwise the pointer position is used.
- **The "underscore" button was invisible and had been since it shipped.**
  `underscore` is not an SF Symbol, so the button rendered as empty space. The
  existing test asserted that all icon names are *unique* — not that they
  *exist*. Users clicked the neighbouring button by mistake. All case and
  separator transforms now render typographic labels instead of icons, and a new
  test verifies every remaining symbol name actually resolves.
- **"Lowercase" showed an icon reading "Aa"** (`textformat`), which reads as the
  opposite of what it does. Labels are now literal: `AA`, `aa`, `Aa`, `A_b`,
  `a_b`, `A b`, `A-b`, `äöü`.
- **The German UI called "Unterstriche verbinden" by its English name**
  ("Underscore").
- **Dictation was unavailable in locally built copies.** `whisper-cli` was not
  in the bundle: `make build` could not run at all (see below), so builds came
  from Xcode, which does not perform the Makefile's copy step. The binary is
  bundled and verified again.
- **Every keystroke was written to the persistent system log.** The diagnostic
  instrumentation added while chasing the snippet bug logged at `.notice`, so
  `log show` replayed hours of key codes for anything typed while Tippi ran.
  Lowered to `.debug`, which is only materialised while someone is actively
  streaming the log. The timestamp-only `lastKeystrokeAt` keeps the diagnostic
  value without recording what was typed.
- **Unit tests booted the full menu-bar app.** The test bundle loads into the
  real app, so every test run started the global key monitors, the Accessibility
  watcher and provider network calls. The app read real keystrokes from whatever
  the developer was typing, and the test runner hung before it could connect.
  The app now skips startup when running as a test host.

### Added

- **Split underscores** (`A b`) — the inverse of *join with underscores*.
  Deliberately touches only underscores: `snake_case.and-dots` becomes
  `snake case.and-dots`, and line breaks survive.
- **Lowercase + underscores** (`a_b`) — `Wichtig ist nur` → `wichtig_ist_nur` in
  one click, the combination that previously needed two in the right order.
- **The selection bar hides itself after five seconds.** It used to stay until
  something was clicked or Escape was pressed, so selecting text and then just
  reading it left a bar covering the next line. The countdown resets while the
  pointer is over the bar — the one moment it must not vanish is while someone
  is reaching for it.

### Changed

- **The selection bar's width is derived from the action list** instead of being
  a hand-maintained constant. Adding the fourteenth action clipped the translate
  button off the trailing edge: the arithmetic needed 591 pt against a
  hard-coded 590. The generous allowance is kept, because SwiftUI's rendered
  control widths are not exactly the numbers in the layout.

### Build and release

None of this is visible in the app, but it is why 2.9.0 never shipped.

- **`make build` was unusable.** Four separate faults, each silent: `project.yml`
  set no `DEVELOPMENT_TEAM`, so automatic signing worked in Xcode (which reads
  the team from its UI) but not from the command line; a manually specified
  provisioning profile conflicted with automatic signing; the single
  `codesign --deep --entitlements` call handed `whisper-cli` the app's iCloud
  entitlements, for which a helper binary has no profile, so macOS killed it the
  moment dictation started; and re-signing without `--options runtime` dropped
  the hardened-runtime flag Xcode had set. Signing is now inside-out, with
  `whisper-cli` signed separately and without entitlements.
- **The release pipeline would have produced an app that could not launch on any
  other Mac.** `release.sh` built with manual signing and no profile specifier,
  which embeds no provisioning profile at all. That was harmless until 2.3.0
  added iCloud entitlements on 2026-09-13: entitlements no embedded profile
  authorises make `amfid` refuse the launch with -413 *No matching profile
  found*. Releases before that carried no entitlements, which is why it never
  showed. The pipeline now builds via `archive` + `exportArchive`, so Xcode
  fetches (and if necessary creates) the Developer ID profile — valid on every
  Mac rather than only registered ones — and embeds it. Re-signing uses the
  entitlements the export actually produced rather than the source file, because
  `--entitlements <file>` replaces the whole set and would drop the
  `application-identifier` key the profile is matched on. A new gate verifies
  the finished bundle carries its profile, keeps its entitlements, and survives
  being launched.
- **Local builds sign with the Apple Development identity**, matching the
  development profile Xcode embeds. Distribution keeps Developer ID; the two are
  different trust paths and must not be swapped.

### Known issues

- The test suite cannot be executed on macOS 27 with the current Xcode
  installation: the runner hangs before establishing its connection. Compilation
  succeeds. Everything above was verified by hand instead.

## [2.9.0] — 2026-09-14

### Fixed
- **Changing any hot key had no effect until Tippi was restarted.** The root cause was one line repeated in 21 places: `(NSApp.delegate as? AppDelegate)?`. With `@NSApplicationDelegateAdaptor`, `NSApp.delegate` is not guaranteed to be the `AppDelegate` instance — SwiftUI may return its own wrapper. The cast then evaluated to `nil` and, because of optional chaining, the call **did nothing at all, silently**: the new combination was written to `UserDefaults`, but `restart…Hotkey()` never ran. On the next launch Tippi read the stored value and registered it, which is exactly why a new hot key only ever worked after a restart. All call sites now go through `AppDelegate.shared`. The same dead cast also disabled "Test trigger" and the permission button.
- **Granting Accessibility while Tippi was running went unnoticed.** `PermissionsManager` polled for 15 seconds after launch and never checked again — but walking to System Settings, ticking the box and coming back takes longer. The permission was live while Tippi still reported it missing, and only a restart helped. Permissions are now re-checked whenever Tippi becomes the active app, which is precisely the moment the user returns from System Settings. The observer that restarts the key monitor was already correct; it simply never got told.
- **The hot-key status never refreshed.** It read `AXIsProcessTrusted()` directly — a plain function call cannot trigger a SwiftUI update, so the warning stayed on screen after the permission had been granted. It now observes `PermissionsManager`.
- **Windows looked like fog, not glass.** Settings, Notes and Welcome were `.clear` windows with a translucent material across their entire content. Any full-window translucency blurs the wallpaper down to its **average colour** — on a purple desktop the windows turned pink, with the wallpaper's pattern nowhere visible. Swapping `glassEffect` for `.regularMaterial` changed nothing, because the translucency itself was the problem, not the material providing it. This also contradicted the scope note in `GlassBackground.swift` ("nothing in the content layer uses it") and Apple's HIG, which puts Liquid Glass in the functional layer only. Window bodies are solid again, sidebars stay translucent — the split Finder, Mail and Notes.app use. Liquid Glass remains on the floating panels, popups, toasts and indicators. Reported on macOS 27; macOS 26 rendered the same code far less obtrusively, which is why it went unnoticed.
- **Notes window: seam under the title bar.** `titlebarAppearsTransparent` alone (tried in 2.8.x) only moved the edge down, because the toolbar paints its own opaque strip across the full window width. Title bar **and** toolbar background are now both transparent, so the window body runs uninterrupted.
- **Settings window needed two clicks.** In a menu-bar-only app `makeKeyAndOrderFront` leaves the window visible but unfocused when another app is frontmost — the first click only activated Tippi. Now uses `orderFrontRegardless()` plus activation after the window exists, the same remedy the Sparkle path already used.

### Added
- **Reset, "Test trigger" and a live status line for the Translate, Emoji and Notes hot keys** — previously only the main trigger had them. The status line shows the actual registration state including the error reported by `RegisterEventHotKey`, which until now was recorded and thrown away. A hot key that never registered looked exactly like one that worked.
- **"Grant permission …" button** next to permission errors. A message telling the user to go somewhere is not enough; it is now one click away. Shown only while the permission is actually missing.

### Changed
- **Correct System Settings path for macOS 26+.** The in-app help pointed to "Privacy & Security → Accessibility", which no longer exists — the section is called "Gerätesteuerung und Datenzugriff" ("Device Control and Data Access"). Users were sent looking for an entry that isn't there.
- **Seven user-visible error messages are now localized.** Accessibility failures in `GlobalKeyMonitor`, `SnippetKeystrokeMonitor` and `SelectionPopupMonitor`, plus the monitor and hot-key registration failures, were hardcoded English and appeared verbatim in the German UI.
- Secondary hot keys no longer reuse the main trigger's labels: the reset button had "(⌥⌘T)" baked into its text, and the inactive state told users to grant Input Monitoring — a permission Carbon hot keys do not need at all.
- Reset and test buttons now match the main hot key's styling (bordered / prominent, default control size).

### Documentation
- `docs/BRANDKIT.md` documents the web contrast variant (`#1565C0` / `#0D4FA0`) as an intentional accessibility variant. Signal Blue `#3B8CFF` reaches only 3.29:1 on white — below WCAG AA for white body text on a filled button. Values computed, not estimated.

## [2.8.4] — 2026-09-13

### Fixed
- **The toast pill ("Formatting removed", "Dictation inserted", …) could still get stuck on screen** even after the v2.7.0 generation-counter fix. `NSAnimationContext`'s fade-out completion handler isn't guaranteed to fire in every situation (e.g. the display sleeping mid-fade) — there was nothing left to ever call `orderOut` if it didn't. A hard-deadline safety net now force-hides it regardless, independent of whether the animation's own completion handler ran.

## [2.8.3] — 2026-09-13

### Fixed
- **Tippi's own AI/formatting tools didn't work inside its own Notes editor.** The selection action bar never appeared over Notes (it deliberately stays away from Tippi's own windows, to avoid popping up over Settings), and the ⌥⌘T popup's local actions and AI prompts resolved "which app to write the result back into" via logic built entirely around "find some OTHER app" — which can never mean Notes itself. A local action like Bold ended up appending its result after the original text instead of replacing it. Notes now gets a direct, native path (no Accessibility involved) for both the auto-popup and the manual-trigger popup, so selecting text in a note and running any local action or AI prompt on it now replaces correctly.

## [2.8.2] — 2026-09-13

### Fixed
- **Choosing a font in Notes could silently do nothing.** `changeFont(_:)` only reaches the editor's text view via the responder chain if it's already the window's first responder — clicking the "Aa" toolbar button without having clicked into the note body first left nothing to receive the change. The button now focuses the editor before opening the Font Panel.

## [2.8.1] — 2026-09-13

### Fixed
- **A note could appear twice, most visibly in the new Favorites section.** Renaming a note's file when it got a title (e.g. via "Generate title with AI") could silently fail to delete the old filename — both ended up on disk, both parsing to the same note, so it rendered as two rows everywhere the list is shown. Already-affected notes clean themselves up automatically the next time the Notes window opens; no manual fix needed.

## [2.8.0] — 2026-09-13

### Added
- **Favorite notes** — star a note from the list row or its context menu; starred notes sort into their own "Favorites" section above the rest. Synced via the same small iCloud key-value store as other Notes window settings — never note content.
- **Menu bar icons** — every item now has a small SF Symbol icon (translate, notes, updates, dictation language, settings, …), and the readiness header ("Ready" / "Loading model…" / "Error") shows a matching colored icon and label instead of plain gray text.
- **Local Quick Actions popup redesign** — each action (bold, uppercase, join lines, …) now has a small colored icon badge grouped by category, with tighter spacing and hover feedback, replacing the flat gray-pill grid.

### Fixed
- **The "Insert Today" variable could render month names in English instead of German** (`%B` → "June" instead of "Juni") — the same locale bug already fixed once for the weekday variable, found in a second code-review pass and missed the first time because it uses a different code path.
- **Favorited notes could go stale on a second Mac** until the app was relaunched — the Favorites section now re-reads on every Notes window open, matching how note content itself already refreshes.

## [2.7.0] — 2026-09-13

### Added
- **Export a note as `.txt`** — toolbar button in the editor opens a save panel, for sending a copy somewhere outside iCloud Drive.

### Fixed
- **Toast notifications ("Formatting removed", dictation confirmations, …) could get stuck on screen.** A fast second toast could race an earlier one's fade-out animation — `Task` cancellation can't stop an `NSAnimationContext` animation already in flight. Fixed with a generation check.
- **Notes window titlebar** no longer looks unnaturally transparent — reverted to a standard Mac titlebar; only the content area is glass.
- **Notes editor text and word/character counter** were cramped against the window edges — more breathing room.

## [2.6.0] — 2026-09-13

### Added
- **Notes show their title in Finder.** Files in `iCloud Drive → Tippi → Notes` are now named after the note's first line (e.g. "Meeting notes — 3F2A1B….txt") instead of a bare UUID, and rename automatically when the title changes.
- **Choosable font + size in Notes**, via the standard macOS Font Panel (toolbar button).
- **Notes window now appears in ⌘Tab** while open, with a temporary Dock icon — Tippi's normal menu-bar-only mode otherwise excludes every window from the app switcher entirely, with no way to opt just one in. Reverts the moment Notes closes.

## [2.5.0] — 2026-09-13

### Added
- **Liquid Glass on every Tippi window.** Settings, Welcome, Preview, and Notes now use the same glass material as the floating panels (Notes, Translate, emoji picker, toast) instead of a solid brand-navy background — one consistent look across the whole app, on macOS 26 and later (`.regularMaterial` unchanged below that).
- **AI-generated note titles.** A sparkles button in the Notes editor asks your configured AI provider for a short title and inserts it above your text — nothing you wrote is replaced or touched.

## [2.4.1] — 2026-09-13

### Changed
- **Notes are now a visible "Tippi" folder in iCloud Drive** (`iCloud Drive → Tippi → Notes → <file>.txt`), not just a synced-but-invisible app container. No data moved — same files, same path inside the container, now exposed to Finder.

## [2.4.0] — 2026-09-13

### Added
- **Pin the Notes window.** A toolbar button keeps it floating above every other app's windows — switch apps with ⌘Tab, move to a different Space, or open a full-screen app, and it stays visible instead of getting buried like a normal window. Off by default; the toggle state is remembered across launches.

## [2.3.1] — 2026-09-13

### Fixed
- **Letter-ending emoticons (`:o`, `:O`, `:p`, `:P`) no longer fire mid-word.** `:ot` converted to "😮t" — `:o` completed and converted the instant "o" was typed, destroying a real snippet trigger (`:ot`) before it ever got a chance to match. These now wait for one more non-word character (space/punctuation) before converting, then re-insert it. Punctuation-ending emoticons (`:)`, `<3`, `XD`) are unaffected — they never had this problem.
- **The "Insert Variable" weekday picker rendered month names in the wrong locale.** A generated variable like "Thursday, day + month" showed "June" instead of "Juni" — the underlying command never set `LC_TIME=de_DE.UTF-8`. Fixed; day-only/year-only formats were never affected (no month name to mistranslate).

## [2.3.0] — 2026-09-13

### Added
- **Notes window (⌥⌘N)** — a resizable notes window, separate from the main hotkey flow: a list on the left, a plain-text editor on the right. Hotkey and enable toggle are configurable in Settings → Hotkeys, same as Translate and the emoji picker.
- **Notes sync via iCloud.** Each note is its own plain `.txt` file in the app's iCloud container — readable directly in Finder, no proprietary format, no lock-in. Falls back to local storage when iCloud isn't available (not signed in, Documents & Data off), and migrates automatically into iCloud the first time it becomes available. Window size/position and sort order sync too, via `NSUbiquitousKeyValueStore` — note content never touches that store, and neither do API keys or any other credential.
- **Clean paste, always.** Paste an email, a web page, a styled document — it lands as plain text automatically, with a quiet "Formatting removed" toast confirming it happened. No menu, no extra step.
- **Native spell check** in the notes editor.
- **Live word/character counter** under the editor.

### Notes
- Sync is deliberately simple: the list refreshes when the Notes window opens, not continuously — no long-lived background query. Conflict handling is last-write-wins by modification time, which is the right tradeoff for one person's quick notes across two Macs, not for simultaneous multi-device editing.
- Storage format is plain `.txt`, one file per note — `createdAt`/`modifiedAt` come from the file's own filesystem attributes rather than being embedded, so a note file really is just its own content and nothing else.
- Requires the app's iCloud container entitlement (added via Xcode Signing & Capabilities) — first build after pulling this needs a fresh `xcodegen generate` and a signing team with iCloud capability enabled on the App ID.

## [2.2.0] — 2026-09-10

### Added
- **Dictation on a single key: double-tap to toggle, hold to talk.** Settings → Voice → Dictation now offers a second hot key style next to the classic key combination: one modifier key, right Shift by default. Tapping it twice starts and stops recording; holding it records only while you keep it down and inserts on release. A single tap does nothing on purpose — a deliberate keypress runs anywhere from 100 to 500 ms and cannot be told apart from a short hold reliably, so a single-tap toggle both misfired and missed. Both gestures share one key, so short dictations no longer need a two-handed combination — your hand simply stays put.
- The key combination style remains the default, so nobody's configured hot key changes on update. Any of the eight modifier keys can be chosen for the single-key style.

- **A modifier used *with* another key is not a tap.** Shift down, letter, Shift up looks exactly like a tap to gesture detection — so without this, every capital letter would have started a recording, and ⌘C would have too. The tap now watches ordinary key presses as well and ignores the release when the modifier was part of a combination. A hold that already started recording is still always ended, so a stray keypress can never leave the microphone on.
- **The key for the single-key style is recorded, not picked from a list.** Click the field, press the key, done. A menu of eight names asked you to know which key under your fingers is called "Left Control" — and the first real test of it failed exactly that way: the setting read Left Control while the key being pressed was left Command, so the hot key did nothing and gave no hint why. Pressing the key cannot go wrong like that, and it works on remapped keyboards, which a fixed list never would.
- **The recording pill shows how long you have been speaking.** A running m:ss counter next to the waveform, in monospaced digits so the pill does not twitch on every tick. Beyond an hour it switches to h:mm:ss.
- **The recording indicator can sit at the top of the screen.** Settings → Voice → Dictation → Indicator position. Bottom stays the default; both edges keep the same distance from menu bar and Dock.
- **Liquid Glass on the floating surfaces.** The recording indicator, the cursor popup, the selection action bar, the emoji picker and suggestion list, the toast and the Translate panel now use Apple's Liquid Glass material on macOS 26 and later. Below that they render exactly as before — the deployment target stays at macOS 15, so no install loses the app over a look. Scope follows Apple's HIG: glass belongs in the functional layer (controls, navigation, transient UI), never in the content layer.

- **Espanso's `$|$` cursor marker now works instead of being typed out.** A snippet like `:verl` → "…Kinoauswertung von: $|$" put the literal characters `$|$` into the text. Tippi reads Espanso's match files, so it has to understand Espanso's marker: it is stripped before insertion and the caret moves back to that spot afterwards. Only the first marker counts, as in Espanso; a stray `$` or `|` is left alone.
- **The emoji suggestion list closes when a snippet expands.** Typing `:verl` replaced the text but left the emoji list hanging over it, offering matches for a prefix that no longer existed. Closing now happens once in the shared expansion path rather than per branch — two branches had simply forgotten it.

### Notes
- The glass/material choice lives in one modifier (`Tippi/UI/GlassBackground.swift`), not scattered across seven views. The pre-26 branch is a one-for-one replacement of the previous `.background(.regularMaterial, in:)` call, so older systems are unchanged by construction.
- The menu bar item and its menu are drawn by macOS, not by Tippi — they follow the system appearance and cannot be restyled by the app.
- A hold that never receives a release event — a physically stuck key, or a release swallowed while another app owned the event tap — stops itself after five minutes. "Record while held" must not be able to mean "record until the disk is full".
- Implemented on the existing `flagsChanged` event tap rather than a new key-down/key-up tap. Modifier keys report both press and release through that tap already, which is why this landed far below the original estimate — but it also means the gesture only works with modifier keys, not with ordinary letters.
- The gesture timing itself (press → threshold → hold → release) is covered by manual testing, not unit tests: it lives behind a CGEventTap and a Timer. The persisted half — defaults, round-tripping, and backwards compatibility of previously saved hot keys — is unit-tested.

## [2.1.0] — 2026-09-09

### Added
- **Emoji picker (⌥⌘E) — search and insert emoji from anywhere.** A Spotlight-style panel: type to filter, arrow keys to move, Return to insert. The emoji lands wherever your cursor was, in whatever app you were in. Recently used emoji appear first, because the same handful covers most real usage. Search works in **German and English** — `rakete` and `rocket` both find 🚀, `kino` finds 🍿 — so you can type the word you were already thinking in.
- **`:name:` shortcodes while typing.** Type `:rakete:` and it becomes 🚀 instantly, anywhere on the Mac, using the same keystroke engine as text snippets. 1906 emoji with German and English names, plus 135 hand-picked shortcuts for everyday words (`:daumen:` → 👍, `:herz:` → ❤️, `:danke:` → 🙏). Unknown names are left exactly as typed — a wrong guess never silently rewrites what you wrote. Your own snippets take precedence if a trigger collides.
- **Emoji from text emoticons.** Typing `:-)`, `;-)`, `:(`, `<3`, `XD` and ~25 other classics converts them to the matching emoji as you type. Separate toggle (Settings → Snippets → Emoji); switching it off leaves the `:name:` shortcodes and the picker exactly as they are.
- **Live suggestions while typing.** From `:e` onwards a short list of matching emoji appears next to the cursor. **Space** accepts the top match, a click picks any of them, typing more narrows the list, Escape dismisses it. Arrow keys and Return deliberately do nothing: this popup never takes keyboard focus, so everything you type keeps going to the app you're actually writing in. Space is the accept key precisely because it can be taken back — Tab moves focus to the next field in Mail and Slack, and Return would send the message.
- Emoji data is generated from pinned Unicode sources (Emoji 16.0 + CLDR 48.2.1) by `scripts/generate-emoji-data.py`, with a `--check` mode so a stale database fails loudly instead of shipping quietly. The release script now enforces it.

### Fixed
- **The Translate Quick Panel clipped multi-line text and had no way to apply a result.** The input was a single-line field from when this panel was only ever typed into by hand; since v2.0.0 it pre-fills with your current selection, so multi-paragraph input is the normal case — and the overflow rendered outside the field's bounds, bleeding over the result below it. The panel height was also hard-coded, cutting off longer translations with no way to reach the rest. The input now grows to six lines, the height follows the content, the result scrolls, and the panel keeps its top edge anchored while growing instead of jumping upward.
- **Translate Quick Panel: new Replace button (⌘⏎)** writes the translation back over the text it came from, using the same Accessibility/clipboard ladder as the popup's local quick actions. It appears only when the panel was opened on an actual selection — with hand-typed input there is nothing to replace. This reverses the original "result is read-only" decision on purpose: the panel now starts from your selection, so writing back is the obvious next step.

### Notes
- The picker deliberately **does** become the key window — the opposite of the v2.0.1 fix for the selection action bar. That bar is buttons only and had no business taking keyboard focus; this panel owns a real search field and cannot work without it. Same rule, opposite outcome.
- Inline expansion refuses to fire on anything that isn't clearly an emoji name: a shortcode must contain at least one letter, so a timestamp (`12:30:`) or a score line (`10:1:` — CLDR really does list "1" as a keyword for 👍) can never turn into an emoji mid-sentence. Two-letter keywords are excluded for the same reason, which is what keeps the ordinary German word `:an:` from inserting a mathematical symbol.
- Emoticons carry the same concern one step further, since `:(` has no closing delimiter and appears verbatim in Python slicing (`a[:(b)]`), C format strings (`"%s:(%d)"`) and every `http://`. They only expand when preceded by whitespace or the start of a line, and a known emoticon that fails that check aborts the scan rather than falling through to a shorter match. All three cases are pinned by tests.
- Skin-tone variants are not included: they multiply every human emoji by six and flood search results with near-duplicates. Tippi inserts the neutral form.

## [2.0.1] — 2026-09-09

### Fixed
- **Critical: the selection action bar (v2.0.0's auto-popup) could make text editing impossible in the app you were selecting text in.** It was set up to become the *key window* — the one macOS spot system-wide that receives keyboard input — the same pattern used for the Translate panel's text field. But the action bar has no text field, only buttons: once it became key, ⌘C/⌘V/⌘X, Delete, typing, and even Escape all stopped reaching the app you were actually working in, silently swallowed by a panel with nothing to do with them. It now never becomes key; buttons still respond to the very first click via `acceptsFirstMouse`, and Escape is watched for directly and closes the bar without needing key-window status.

## [2.0.0] — 2026-09-09

### Added
- **Text Snippets — Espanso-style live-typing expansion, built in.** Type a trigger anywhere on the Mac (`:mlg`, `:nl`, …) and it expands instantly, no hotkey needed. Reads real Espanso match files (`~/Library/Application Support/espanso/match/*.yml`) directly — existing setups migrate with zero file changes. Simple triggers can also be created right in Settings → Snippets, no YAML required. Dynamic values (today's date, a weekday this week ± N days, the current calendar week) are built with an "Insert Variable" picker — no shell syntax ever typed or shown. Every match file, not just ones using shell commands, needs one-time approval before its triggers go live, so nothing with write access to the watched folder can silently redefine an existing trigger.
- **Auto-popup on text selection (PopClip-style).** Select text in any app and the local quick-actions bar appears right next to it automatically — off by default (Settings → General). Position is configurable (below/above/left/right) and auto-flips to the opposite side when the preferred one doesn't fit, so it never has to collide with another app's own selection popup (Safari's "Look Up", Pages' formatting bar). A Translate icon opens the Translate Quick Panel with the selection pre-filled.
- **Translate Quick Panel: source/target language pickers.** Previously fixed to auto-detected German ⇄ Spanish only; now a proper source/target pair (German, English, Spanish, French, Japanese) with a one-click swap button, and the hotkey/menu trigger pre-fills the panel with whatever's currently selected instead of always starting empty.
- **"Convert umlauts" local action**, plus the existing Underscore/Hyphenate actions now transliterate umlauts (ä→ae, ö→oe, ü→ue, ß→ss) before joining words — a filename/URL candidate like "Über uns" now correctly becomes "Ueber_uns", not "Über_uns".
- **Help tab restructured**: 19 entries grouped into 7 collapsible categories with a live search field, instead of one long scroll. New "Hilfe…"/"Help…" menu-bar item jumps straight to it.

### Fixed
- **A hanging shell command in a snippet's dynamic variable could permanently disable snippet expansion.** `Process.waitUntilExit()` had no timeout — a command that never returns (blocked on stdin, an unreachable network call, an infinite loop) left the keystroke engine's re-entrancy guard stuck `true` forever. Shell variables now hard-timeout at 5s; the guard also gained a `defer` as a second line of defense.
- **Espanso's real default config path is usually a symlink** (into a dotfiles repo, a synced vault, …) — `FileManager.contentsOfDirectory(at:)` silently returned an empty list through one instead of following it, so imported snippets never loaded with zero error trace. Now resolves symlinks first and logs a real error if listing still fails.

### Security
- Every Espanso match file — not only ones with `type: shell` vars — now needs one-time approval before its triggers go live (content-hash-gated, re-prompts if the file changes later). Originally only shell-containing files were gated; a plain text-only file could otherwise have silently redefined an existing trigger the moment anything else with write access to the watched folder dropped one there.
- Dynamic snippet variables built via the in-app picker never expose or accept raw shell syntax — Tippi generates the underlying command from a fixed, reviewed template (weekday + offset + format), so they skip the file-approval gate entirely: there's no externally-authored command to review.
- Pre-release audit (`code-audit --deep` + `rafter run`): one Rafter finding (`R-F7958`, "deprecated API version" on OpenRouter's `/v1/` endpoint) verified as a false positive and documented in `.rafter.yml` — `/v1/` is OpenRouter's current, stable namespace, same pattern as the existing OpenAI provider.

## [1.24.2] — 2026-09-04

### Fixed
- **Dictation cleanup could cold-start the local MLX server after transcription had already finished.** `MLXServerManager` only auto-starts the server at app launch when MLX is the *global* default provider — a dictation-only override to MLX (with a different global default elsewhere) left the server unstarted until the first real polish request, which then paid the full cold-start cost (process launch + weight load + Metal-kernel compile) squarely in the perceived-latency path. The dictation engine already warms itself while you're still speaking (`SpeechTranscriber.prewarm()`); the MLX polish server now does the same whenever the resolved post-process provider is MLX — global default or per-prompt override — so loading overlaps with the recording instead of stacking after it.

## [1.24.1] — 2026-09-03

### Changed
- **Small icon polish.** Two success checkmarks now use SF Symbols' built-in `.symbolEffect(.bounce)` animation instead of appearing static: the copy-toast checkmark and the two success checkmarks in the local-model (MLX) setup sheet. Deliberately left the error state (xmark) and the menu-bar status dot untouched — the dot is intentionally understated and the existing pulse animation on it already does what a symbol effect would.

## [1.24.0] — 2026-09-02

### Fixed
- **The update window could open behind other windows and never be seen.** In a menu-bar-only app there's no Dock icon to bounce, so an update prompt that lands behind a full-screen editor or browser is simply invisible. `NSApp.activate()` alone didn't fix it because Sparkle's delegate fires *before* the window exists — there was nothing to raise yet. Tippi now waits for the window to actually appear and forces it forward with `orderFrontRegardless()`, the one AppKit call that works while another application is frontmost. Applies to Sparkle's alerts ("You're up to date", errors) as well. The window is not pinned on top afterwards — it's raised once, then behaves normally so it can be left open while you work.

### Added
- **One-click fix for a retired model.** The "Model may be outdated" warning in Settings → Providers now offers a "Switch to <model>" button instead of leaving you to find a replacement yourself. The suggested model is verified against the *same* live catalogue that flagged the problem, so it can never propose another dead id; if no curated preset is live either, no button is shown rather than a bad guess.
  Deliberately one click rather than a silent auto-switch: models differ in price and output quality, and the automatic path already exists for the cases that were curated and verified (`retiredModels`, applied at launch). Everything reaching this warning is a model Tippi only knows is *absent* — swapping that without asking would change what you pay and what you get.

## [1.23.0] — 2026-09-02

Model catalogue audit. Every shipped model id was checked against its provider's own current documentation — four of the nine cloud providers were serving stale or already-deprecated defaults.

### Fixed
- **OpenAI: the entire model line-up was outdated.** `gpt-4o-mini` (the default), `gpt-4o`, `gpt-5-nano`, `gpt-5-mini` and `gpt-5` are all gone from OpenAI's current model list — the catalogue is now the gpt-5.6 trio. Defaults and presets moved to `gpt-5.6-luna` / `terra` / `sol`, with Luna (cheapest, fastest) as the recommended pick. Worth knowing: all three current OpenAI models do some reasoning, so a local model or Claude Haiku is still snappier for short rewrites.
- **Groq: both shipped models were deprecated in June 2026.** `llama-3.3-70b-versatile` (the default) and `llama-3.1-8b-instant` (the "fastest" pick, and the one recommended for dictation polish) are both retired. Replaced with the models Groq's own migration notice names: `openai/gpt-oss-20b`, `openai/gpt-oss-120b`, `qwen/qwen3.6-27b`.
- **Anthropic: two presets were a generation behind.** `claude-sonnet-4-5` and `claude-opus-4-5` are legacy; now `claude-sonnet-5` and `claude-opus-5`. Haiku 4.5 stays the ⭐ pick — it's still the fastest and cheapest model Anthropic sells — but note its announced retirement is "not sooner than October 15, 2026", and there is no Haiku 5 yet.
- **Documentation recommended dead models.** The setup wizard, the OpenAI/Groq provider hints, README and HANDOVER all still pointed at `gpt-5-mini` and the retired Llama models.

### Changed
- **Auto-updating aliases instead of pinned versions where providers offer them.** Gemini's default is now `gemini-flash-latest` (Google hot-swaps these on every release) rather than a pinned generation — the same property that made `mistral-small-latest` the only provider default that never broke through three separate retirement waves. Pinned `gemini-3.7-flash` remains available for anyone who wants a fixed target.
- **All of the above are registered in the retirement-migration table**, so an existing selection is rewritten on next launch instead of silently 404ing — updating a default alone never reaches a user who already picked a model.
- `ProviderModelPresets` now documents the three-layer strategy for staying current (aliases first, migration table second, live availability check as the safety net) rather than relying on manual upkeep, which this audit showed does not keep pace.

## [1.22.1] — 2026-09-02

### Fixed
- **"Model may be outdated" falsely flagged working models — including Claude.** The v1.21.0 availability check requested each provider's model list without a page-size parameter. Anthropic's `/v1/models` defaults to **20 results, newest first**, so `claude-haiku-4-5` simply wasn't in the response and got reported as retired while working perfectly. The check now requests the documented maximum (Anthropic `limit=1000`, Gemini `pageSize=1000`), and — more importantly — **refuses to warn at all when a catalogue comes back paginated or partial**: an incomplete list can only produce false alarms, never a trustworthy verdict. Matching is also alias-tolerant now, so a configured `claude-haiku-4-5` still counts as served when the catalogue lists a pinned `claude-haiku-4-5-20251001` (or vice versa).

### Added
- **"Which model for what?" Help section.** Concrete recommendations instead of a bare provider list: short tasks local / long fact-dense text in the cloud, why Mistral and Claude handle German better, why reasoning models are the wrong pick for "fix this sentence", and a specific starting configuration.

### Changed
- The Help section on prompt filtering said "22 built-in prompts"; the real count has been 24 for a while.

## [1.22.0] — 2026-09-02

### Fixed
- **Short text could make a prompt order the AI into the wrong language.** `{language}` — used by 21 of the 24 built-in prompts as "Stay in {language}" — trusted Apple's language detector without checking how confident it was. On short inputs that misfires badly: "LG Michael" was detected as Polish (confidence 0.21), "CINEWEB" as Polish (0.43), "Hi" as Catalan (0.80). Worse, when nothing was detected at all the placeholder resolved to an empty string, so the prompt literally read "Stay in . — do not translate." Detection now requires 0.85 confidence — measured against real short inputs, genuine German scores 0.93–1.00 while every misclassification scored ≤ 0.80 — and falls back to the valid instruction "the same language as the input" instead of an empty value. Verified against 10 real-world cases, all now correct.

### Changed
- **Few-shot examples for the most-used prompts.** Shorten, Summarize, Email reply, Make Formal and Humanize now carry concrete before/after examples, matching what the translation prompts and Improve already had. Small local models (the MLX 2B default) follow demonstrated behaviour far more reliably than described rules — this is the same change that fixed Improve in v1.20.0, applied to the rest of the core set. Email reply additionally got explicit instructions to match the original's formality and never invent facts, prices or commitments.
- **Privacy warning for `{clipboard}`.** The variables Help section now states plainly that clipboard contents become part of the prompt and are sent to your AI provider, with the advice to use a local provider (MLX/Ollama) for such prompts — the variable was documented, the data-flow consequence wasn't.

## [1.21.1] — 2026-09-02

### Changed
- The launch-time model-availability check (v1.21.0) now runs at explicit `.background` task priority instead of an inherited default, so it can never compete with a hotkey press for CPU/thread time right after launch — the actual network I/O wait was already off the main thread either way, this just removes any theoretical scheduling contention on machines with several cloud providers configured.

## [1.21.0] — 2026-09-02

### Added
- **OpenRouter provider (11th provider).** One API key, 300+ models across every major vendor (OpenAI, Anthropic, Google, Meta, xAI, DeepSeek, …) behind an OpenAI-compatible endpoint. Model field takes `vendor/model` ids, e.g. `openai/gpt-4o-mini` (the default). Pass-through pricing — no markup up to 1M requests/month, 5% beyond.
- **Proactive model-retirement warning.** Tippi now checks, in the background at launch, whether each configured provider still serves the model you have selected — catching a retirement (the gemini-2.5-flash-lite incident, v1.20.4) before a real task fails on it instead of after. Shows a "Model may be outdated" badge in Settings → Providers. Best-effort: a failed check is silently skipped, never blocks or slows down an actual transform.

### Changed
- **Model-retirement migration generalized.** The Nebius-only remap table became `ProviderModelPresets.retiredModels`, a shared list any provider's dead ids can be added to — already covers both the mid-2026 Nebius retirements and the Gemini 2.5→3.5 migration (v1.20.4), and now also rewrites a stale selection inside a per-prompt provider override (v1.20.2), which the old Nebius-specific version didn't reach.

## [1.20.4] — 2026-09-01

### Fixed
- **Gemini requests could fail with HTTP 404 "no longer available to new users."** Google is retiring the 2.5 generation ahead of its official October 2026 shutdown date. The default model (`gemini-2.5-flash`) and the "fastest" preset (`gemini-2.5-flash-lite`) now point to the confirmed GA replacements, `gemini-3.5-flash` and `gemini-3.5-flash-lite`. `gemini-2.5-pro` is left as-is — no reliable 3.x replacement could be confirmed — and flagged in the picker as possibly affected too.

## [1.20.3] — 2026-09-01

### Added
- **Switch provider directly from the result.** The preview window now has a "Switch provider" menu in the footer — pick a different AI provider right where you're looking at an unsatisfying result, and it reruns immediately with that provider. Persists the same way as the Settings → Prompts → Built-in picker (same underlying override, keyed by prompt), so you don't have to leave the result to fix it and it stays fixed next time. Not shown for prompt chains, which resolve each step's provider independently.

## [1.20.2] — 2026-09-01

### Added
- **Per-prompt AI provider override.** Settings → Prompts → Built-in now shows a provider picker for each of the 24 built-in prompts (previously just a "read-only" label) — pin a specific prompt to a different provider/model than your global default. Fixes a real case: a small local model (MLX Qwen3.5 2B) that's great for fast dictation polish returned a multi-paragraph business email completely unchanged when asked to run "Improve" on it — reproduced against the live model, not a prompt-wording issue. The override lets that one prompt route to a stronger provider without changing the default everyone else uses.
- **"No change" indicator in the preview.** If a prompt's result comes back character-for-character identical to the input, the preview now shows a neutral badge instead of letting it look like a normal completed transform — most relevant for prompts meant to actively rewrite text (Improve, Shorten, Make Formal, …), where an unchanged result is worth noticing rather than silently accepting.

## [1.20.1] — 2026-09-01

### Fixed
- **Dictation cleanup could silently change meaning or skip languages it should have handled.** The post-process prompt (Settings → Voice → Post-process) used one mixed German/English filler-word list, so English "also" (meaning "in addition") could be stripped as if it were the unrelated German filler use — changing what a sentence said. Filler removal is now language-aware (German/English/Spanish/French/Japanese, matching the dictation language picker) and never removes a word that carries real meaning in context.
- **German nouns weren't reliably capitalized** by the cleanup step — "sensible capitalization" is now spelled out to explicitly cover German noun capitalization, not just sentence starts.
- **Stutter-style word repeats from hesitation** ("the the file", "ich ich wollte") were left in the cleaned transcript — the prompt had no rule for this distinct-from-filler artifact. Now removed.

### Changed
- Self-correction cleanup ("no wait, I mean…") now only drops the earlier part when the speaker clearly abandoned it — two options being compared are both kept instead of one being guessed away.
- README, the one-pager, the website and in-app Help now document the v1.20.0 system-audio-mute option and the sharpened "Improve" prompt (previously shipped but never written up), and the built-in-prompt counts are corrected to the actual 24 (previously inconsistently stated as 22 or "11 ready-to-use" in places).

## [1.20.0] — 2026-09-01

### Added
- **Mute system audio while recording (opt-in).** New toggle under Settings → Voice → System Audio: while Tippi records (dictation, the voice-command popup, or the translate panel — all three share the same recorder), it can now mute your Mac's audio output for the duration of the take, then restore the exact previous state afterward — if your speakers were already muted, they stay muted. Off by default. If Tippi is quit or crashes mid-recording with the option on, the next launch automatically un-mutes system audio rather than leaving it stuck.

### Changed
- **Sharper "Improve" text prompt.** The built-in *Improve* transform now names concrete edits (cut filler and redundant phrases, tighten wordy constructions, fix awkward phrasing, vary sentence length, replace vague words with precise ones, smooth transitions) instead of vague guidance, and explicitly allows trimming filler instead of holding the text to its original length. Two before/after examples anchor local models that used to make only cosmetic changes.

## [1.19.0] — 2026-07-29

### Added
- **Menu-bar readiness status.** A small colored dot on the Tippi menu-bar icon now shows at a glance whether Tippi is ready to process a request: **green** when ready, **yellow** while a local model is still loading, **red** when the active local server isn't reachable. Cloud providers show green immediately (no warm-up needed); local MLX shows yellow during the cold-start weight-load and flips to green only once the model is actually *warm* — not just when the server answers `/v1/models`. The menu also shows the status in words ("Status: Ready / Loading model… / Error"), and there's a new **What's New** section under Settings → Help.

### Changed
- **MLX server now tracks true warmth.** `mlx_lm.server` reports healthy before its weights are loaded, so Tippi now distinguishes "server up" from "model warm" (proven by a successful warm-up completion). A real completion self-heals the warm flag if the background warm-up probe failed transiently, and an unexpected server exit is surfaced as an error rather than a silent stop.

## [1.18.1] — 2026-07-29

Maintenance release — a full-codebase audit surfaced a number of latent bugs; every fix below was independently verified against the code.

### Fixed
- **"Delete all history" and the full reset did nothing.** The cleanup ran a `VACUUM` inside the same database transaction as the delete, which SQLite rejects — so the whole operation rolled back and no rows were removed while an error was raised. History deletion and reset now work.
- **The global hotkey could silently stop working — while reporting itself as active.** Without Accessibility permission the monitor was created but never received key events, yet Tippi showed it as running. It now checks the permission directly, so you get a clear "grant Accessibility" hint instead of a dead shortcut.
- **Local MLX could run against the wrong model.** When more than one MLX model was downloaded, requests could target whichever model the server listed first instead of the one you selected, forcing a slow model swap. Tippi now always uses the configured model.
- **The UI could briefly freeze while grabbing selected text** from some apps (the Electron/Chromium fallback path). That lookup now runs off the main thread, so the menu bar and popup stay responsive.
- **Starting a new voice recording while one was still running** could orphan the earlier recording (with your audio in it) and confuse recorder state. A new recording now cleanly finalizes the previous one first.
- **Saving one provider's settings could discard unsaved edits in another provider row.** Rows with in-progress edits are no longer reloaded when a sibling row is saved.
- **Custom prompts could be lost** if their stored data ever became unreadable — the next edit would overwrite it. The unreadable data is now preserved under a backup key instead of being destroyed.
- **Cancelling a model download and immediately starting another** could let the two race and write one model's data under the other's filename. Downloads are now generation-tracked so a cancelled one can't clobber a new one.
- **The clipboard could be cleared instead of restored** for certain promise-backed clipboard content after a copy/paste round-trip. Restore now only clears the clipboard when it actually has something to put back.
- **Security: Tippi no longer sends your text to an unrelated local server.** If another server was already listening on the MLX port, Tippi could adopt it and post your selected text to it. It now only reuses a server that serves the configured model, and reports a clear error otherwise.
- **Clearer errors for empty/blocked AI responses.** Providers returning a null message body now surface a clean message instead of a cryptic decoding error.
- **No more false "Saved ✓".** A failed keychain write, a failed prompt export, or an invalid MLX port now shows an actual error instead of a success flash.
- **The dictation indicator no longer vanishes** if you stop and immediately restart within the fade-out.

### Changed
- Migrated off a window-activation API deprecated in macOS 14.

## [1.18.0] — 2026-07-28

### Added
- **New fast local model — Qwen 3.5 2B (4-bit), now the MLX default.** A 2B-class model that runs the dictation-polish / text-cleanup path in roughly ~0.6 s warm on Apple Silicon. In side-by-side testing on German dictation it was both the fastest preset and the most faithful — unlike the previous 3B default it does not drift the meaning of the input. Available at the top of Settings → Providers → MLX; existing installs keep whatever model they already selected.

### Changed
- **Default local MLX model is now Qwen 3.5 2B (4-bit)** (was Llama 3.2 3B). Only affects fresh installs and anyone who never picked a model; explicit selections are untouched.
- **Server warm-up now actually warms the model.** `mlx_lm.server`'s `/v1/models` answers before the weights are loaded, so the first real transformation used to pay the full cold-start cost (~2 s of weight load + Metal-kernel compilation). Tippi now fires a tiny throwaway completion right after the server reports healthy, so the model and kernels are ready before your first dictation.

### Fixed
- **Thinking models returned no usable text.** Qwen 3.x are thinking models: over `mlx_lm.server` they emit their chain-of-thought in `reasoning` and leave `content` empty, which made the polish fail. Local MLX requests now send `enable_thinking=false`, so these models return the cleaned text directly. Verified harmless for non-thinking models (Llama/Gemma/Phi) — their chat template ignores the flag.

## [1.17.0] — 2026-07-24

### Added
- **Prompt chains (multi-step pipelines).** A prompt can now run several prompts in a row instead of one — each step's output becomes the next step's input, all behind a single hotkey. In the prompt editor switch the type from *Single step* to *Chain* and add two or more steps; any built-in or custom prompt can be a step (chains can't nest). Reorder with ↑/↓, remove with the trash icon. The preview header shows live progress ("Step 2/3: …") and the **final step streams** token-by-token so the finished result builds instead of hanging on a spinner. If a step fails — an error or a deleted referenced prompt — the chain stops and the last good intermediate result stays editable, with a note explaining what broke. Chains need a configured AI provider (no local-only fallback). A ready-made **"Cleanup → English"** chain (fix grammar, then translate) ships built in. Help section added under Settings → Help.

### Fixed
- **Nebius model presets were stale and 404'd.** The curated Nebius list pointed at model ids the provider has since removed — including the "fastest ⭐" default (`Meta-Llama-3.1-8B-Instruct-fast`), which broke both chat transforms and dictation polish with an HTTP 404. Presets are now verified against the live catalog: fastest is `Qwen/Qwen3-30B-A3B-Instruct-2507` (MoE, ~3B active params — fast without a separate `-fast` sku), plus `Llama-3.3-70B-Instruct`, `Qwen3-235B-A22B-Instruct-2507`, and `DeepSeek-V4-Pro`. A one-time launch migration remaps any persisted selection (chat model + dictation-polish override) that still points at a removed id, so existing installs self-heal on next start.
- **"Custom…" model entry snapped shut.** Choosing *Custom…* in a provider's model picker cleared the model field, which made the picker immediately revert to the default and hide the text field before you could type. It now sticks in custom mode via explicit state, so the field stays open for editing.

## [1.16.0] — 2026-07-23

### Added
- **Ambient prompt filtering in the popup.** The prompt list narrows live while you type, from either input path — no extra shortcut, no mode switch. With text selected, the instruction field's text mirrors into the filter behind the scenes (Return still runs the instruction verbatim, unchanged; `↓` then Return picks from the pre-filtered list). Without a selection there's no instruction field, but you can type directly at the popup — the query surfaces in the header with a 🔍 glyph and a live match-count. `⌫` shrinks the query one character at a time. `⎋` is two-stage: first press clears an active query, second closes the popup. Digit shortcuts `1–9` still fire when nothing is typed, preserving muscle memory. Case-insensitive substring match on the prompt title. Works over built-in and custom prompts alike. Help section added under Settings → Help.

## [1.15.0] — 2026-07-03

### Added
- **Translate Quick Panel.** New dedicated hotkey (default ⌥⌘L, configurable in Settings → Hotkeys) opens a Spotlight-style floating window — type or paste text, press Return, get an instant translation. Auto-detects German ⇄ Spanish and translates to the other language, no picker needed. Independent of the main "selected text" flow: no AX capture, works with nothing selected anywhere. Runs through the existing `LLMRouter`, same provider fallback as everywhere else.
  - **Voice input** — a mic button transcribes speech locally (same Whisper/Parakeet engine as dictation) straight into the field and auto-translates it.
  - **Spoken output** — a speaker button reads the translation aloud with a natural macOS voice, auto-picking a German or Spanish voice to match the result (prefers an installed Enhanced/Premium voice). Offline, via `AVSpeechSynthesizer`.
  - **Read-only result** — shown for manual copy only (⌘C or Copy button); nothing is auto-pasted or auto-copied, so it never clobbers your clipboard.
  - **Live light/dark** — the panel matches the system appearance and switches live if you toggle the theme while it is open.
  - Menu bar gains a **Translate…** entry as an alternative to the hotkey.

### Fixed
- **Nebius default model updated.** Nebius renamed `meta-llama/Meta-Llama-3.3-70B-Instruct-fast` to `meta-llama/Llama-3.3-70B-Instruct` (verified live against their `/v1/models`); the old ID had started returning HTTP 404. Users with a stale `defaultModel.nebius` override should clear it in Settings → Providers.

## [1.14.0] — 2026-07-02

### Added
- **Kimi (Moonshot) provider.** Moonshot's Kimi K2 — a 1T-parameter MoE model that leads SWE-Bench Pro (58.6) ahead of GPT-5.4 and Claude Opus 4.5. OpenAI-compatible API, 256K context, ~15× cheaper than Opus at comparable coding quality. Get a key at platform.moonshot.cn.
- **Nebius provider (EU).** Nebius AI Studio — OpenAI-compatible inference API with 100% EU data residency (Amsterdam, NASDAQ: NBIS). DSGVO-compliant alternative to Groq for latency-sensitive European use cases. Hosts Llama 3.x, Qwen 3 and DeepSeek V3. Very competitive pricing (~$0.10–0.30 / 1M tokens). Get a key at studio.nebius.ai.
- Both providers support real streaming (token-by-token preview) and fall back seamlessly via the existing provider fallback system.
- Tippi now supports **10 AI providers** — 8 cloud BYOK + 2 fully local (Ollama, MLX).

## [1.13.0] — 2026-06-24

### Added
- **Provider name in the dictation indicator.** When AI cleanup is enabled, the floating pill now shows the actual provider handling the polish step (e.g. "· ✨ Groq", "· ✨ Anthropic", "· ✨ Ollama") the moment cleanup starts — no more generic "· ✨ AI". The provider is resolved synchronously from your settings before the LLM call begins, so there is zero extra latency.
- **Menubar icon pulses while Tippi is waiting for AI.** Any in-flight LLM request — popup transformation or dictation cleanup — causes the Tippi menubar icon to breathe softly (opacity 1.0 → 0.3 → 1.0, ~0.75 s cycle). Stops the moment the response arrives or the request fails. Works for all 8 providers; concurrent requests (popup + dictation) keep the animation running until the last one finishes.

## [1.12.2] — 2026-06-24

### Added
- **Waveform indicator while recording.** The dictation pill now shows an animated 8-bar waveform driven by the live microphone level instead of a pulsing red dot — you can see how loud you're speaking in real time.
- **AI-polish badge in the indicator.** When the post-process setting is on, the pill shows a subtle "· AI" (or "· KI") suffix during transcription and an "AI cleanup…" label while the LLM is polishing, so it's always clear which step Tippi is on.

### Changed
- **Cleanup minimum raised 20 → 50 characters.** Weak local models (llama3.2:3B and similar) were misinterpreting short utterances as conversational prompts and replying instead of cleaning. Very short dictations are now inserted as-is — the latency saving outweighs any cleanup benefit anyway.
- **Hardened cleanup prompt.** The default post-process system prompt now locks the model into a "text cleanup tool only" role with an explicit "NEVER respond conversationally" instruction and five few-shot examples (DE + EN). Prevents instruction-light models from going off-script.

### Fixed
- **AI-cleanup fallback when model responds conversationally.** Tippi now detects when the cleanup LLM replied instead of cleaned (length blowup or known conversational openers in DE/EN) and falls back to the raw transcript with a visible toast. Previously, a misbehaving local model would silently replace your dictation with an AI reply.

## [1.12.1] — 2026-06-23

### Changed
- **Parakeet v3 is now the default speech engine.** It transcribes markedly faster than Whisper small with about half the word-error rate for German and other European languages, stays in memory after first load (no per-dictation cold start), and self-downloads its ~600 MB CoreML model on first use. You can switch back to Whisper any time in Settings → Voice → Speech engine; if you had already picked an engine, your choice is preserved.

## [1.12.0] — 2026-06-23

### Added
- **Give Tippi a free-form instruction — typed or spoken.** With text selected, the popup now has an input field at the bottom: type an instruction (e.g. "reply to this email politely", "translate to Spanish") and press Return, or tap the mic and speak it. Tippi follows it literally — transform instructions (translate, summarize, shorten) operate on the text as-is, reaction instructions (reply, respond) produce an answer. The field auto-focuses so you can type immediately; press ↓ to jump back to the prompt list. (The spoken path existed before; typing is new, and the underlying instruction prompt was rewritten to distinguish transform-vs-react so "translate a question" no longer answers the question.)
- **Streaming preview.** Results now stream in token by token in the preview window instead of appearing all at once after a wait — perceived latency drops sharply. Real streaming for OpenAI, Mistral, Scaleway and Groq; other providers show the result in one piece.
- **Iterative refine.** Once a result is ready, refine it in place: type a follow-up ("shorter", "more formal", "add a greeting") in the new Refine field and it rewrites the current result. Chain as many as you like.
- **Preview keyboard shortcuts.** Return = Replace, ⌘C = Copy, ⌘Return = Append, ⌘R = Regenerate, Esc = Cancel.
- **Optional provider fallback.** Providers tab → "Fall back to other providers on error": if the chosen provider fails (rate limit, server or network error), Tippi retries the next configured provider. Off by default (it sends your text to a second provider).

### Changed
- **Smarter default provider.** With no explicit default set, Tippi now uses the first provider you've actually added a key for, instead of always trying OpenAI first and falling through to a cold-starting local model.
- **Truncated results are no longer discarded silently.** When a model hits its output length limit mid-stream, the partial text is kept and flagged "Cut off" so you can decide, rather than failing outright.
- **Cloud request timeouts raised 30 s → 60 s** to accommodate reasoning models.
- **Faster text capture/insertion.** Replaced fixed 150 ms focus-switch sleeps with an early-exit poll on the source app becoming active (≈15–30 ms for snappy apps; capped for slow ones).
- **Faster repeat dictation.** The Whisper model cache is no longer re-read on every recording start once warmed; language detection only samples the first 500 characters.

### Fixed
- **Provider ordering used an invalid sort predicate** (undefined behaviour in Swift's `sort`) — replaced with a stable reorder.
- **Truncated cloud responses were inserted silently.** OpenAI, Mistral, Scaleway, Groq and Gemini now detect `finish_reason`/`MAX_TOKENS` and surface a truncation instead of pasting a cut-off rewrite (previously only Anthropic and MLX did). Gemini no longer crashes on a SAFETY-blocked response.
- **Mach port leak** in the Input-Monitoring permission probe (one leaked per check, run up to 10× at startup).
- **Two separate audio recorders** (dictation hotkey vs. popup mic) could collide on the same hardware/temp file — now a single shared recorder.
- **Cancelling a dictation left whisper-cli running** (CPU/Metal) until it finished; cancellation now reliably terminates it and a cancel-before-launch can't spawn an orphan.
- **Temp recording WAVs could be orphaned** on certain exit paths; the recorder now clears its URL after handoff and stale recordings are swept at launch.
- **MLX** no longer inserts a thinking model's raw reasoning text as the result, and warns when an already-running server on the port serves a different model than configured.
- **Whisper model deletion** during an active download no longer races the download writing the file back.
- Removed dead code and a deprecated `activate(ignoringOtherApps:)` call; replaced the brittle `objc_setAssociatedObject` download-progress retainer with a real property; hardened Accessibility type casts. The four OpenAI-compatible providers were de-duplicated into a shared request path (~200 LOC removed).
- Removed an emoji from a UI status string (pictogram/text policy).

## [1.11.1] — 2026-06-12

### Fixed
- **Built-in and custom prompts no longer answer your selected text instead of processing it.** Whenever the text you selected looked like a message addressed to the model — a greeting, a question, a request — small local models in particular would drop the prompt's actual instructions and just reply to it. "Hello, how are you?" + Translate → DE returned "Hallo! Ich bin okay, danke. Und du?" instead of the translation; "Hey team, kannst du das kurz lesen?" + Shorten returned "Klar, gerne!" instead of a shortened version. The fix is structural: every prompt sent through Tippi (built-in + custom prompts you create in Settings) is now prefixed with a universal role-boundary preamble that tells the model the user's message is INPUT to be operated on, never a conversation turn directed at it. The three translation prompts additionally carry worked examples per language (greeting / question / exclamation) so they handle these edge cases cleanly.
- **Insertion in non-AppKit apps now works without manual ⌘V.** Triggering a transformation while text was selected in VS Code, Cursor, Chrome, Slack, Discord, Figma or any other Electron / Chromium / web-based app would either silently drop the result or only stage it on the clipboard, forcing you to paste by hand. Both the picker popup AND the preview window explicitly activated Tippi when they appeared, which stole focus and collapsed the source app's selection; by the time you confirmed an action there was nothing left to replace, so every fallback path was broken.
  - Both the picker popup and the preview window are now true non-activating panels. Tippi never becomes the frontmost app during the prompt-selection or AI-result-preview flow — the source app stays active and its selection stays intact, so AX-based replacement and clipboard-paste fallback both have something to write into when you click **Einfügen** / Replace.
  - When Accessibility text writes are silently discarded by an app (Electron's typical behaviour), Tippi now activates the source app and synthesises ⌘V instead of just putting the result on the clipboard. The text lands where it should without any extra keystroke.
  - The no-op detection inside `replaceViaElement` and `setSelectedText` was extended to cover apps that don't expose `kAXValueAttribute` at all; previously those returned a false-positive "replaced" and the user saw nothing happen.

## [1.11.0] — 2026-06-10

### Added
- **Parakeet v3 speech engine (beta) for dictation.** Settings → Voice → **Speech engine** now offers a second, fully-local transcription engine alongside Whisper: NVIDIA's Parakeet TDT 0.6B v3, running on the Apple Neural Engine via [FluidAudio](https://github.com/FluidInference/FluidAudio) (CoreML). In our testing it transcribes German roughly **7× faster** than Whisper small with **about half the word-error rate** (FLEURS: 5.0 % vs 10.2 %), and — unlike Whisper — it does not hallucinate phrases during silence. It supports 25 European languages.
  - **Whisper remains the default.** Parakeet is opt-in. Its ~600 MB CoreML model downloads from Hugging Face on first use; the engine section shows a live status row (not downloaded / downloading with progress / ready) and a **Download now** button so the download never surprises you mid-dictation. Once loaded, the model stays in memory for the app's lifetime, so there is no per-dictation cold start.
  - Picking Parakeet no longer requires a Whisper model to be installed.
  - The toast after each dictation now names the engine that transcribed.
  - Licenses: FluidAudio is Apache 2.0; the Parakeet model is CC-BY-4.0 (© NVIDIA). FluidAudio links statically and the model is fetched at runtime — nothing model-related is bundled. See `NOTICES.md` and the About tab.

### Changed
- The Voice help section documents the engine switch, the model-download status, cancelling a dictation in progress, and the polish timeout.

This release also carries forward everything in 1.10.3 (16 review fixes + the faster Whisper pipeline) for anyone updating from 1.10.2 or earlier.

## [1.10.3] — 2026-06-10

Hardening release: 16 fixes from a full code review of the Core/App, LLM, UI, and Voice layers, plus a faster dictation pipeline. No new features.

### Fixed — privacy & data loss
- **Local-provider timeouts no longer fall through to the cloud.** When Ollama/MLX timed out (easy with large non-streaming models), the router treated the provider as "unavailable" and silently retried with the next configured provider — which could be OpenAI. Text the user deliberately routed to a local model never leaves the Mac on a timeout anymore; the error is surfaced instead. The Ollama request timeout was also raised 20 s → 120 s to accommodate cold model loads.
- **Voice recordings no longer linger in the temp directory.** The dictation WAV cleanup only ran after a successful transcription; any failure (missing binary/model, whisper-cli error, timeout) left the recording on disk. Cleanup now runs on every exit path.
- **Truncated AI answers are never inserted.** Anthropic (max_tokens 2048 → 8192) and MLX (cap 768 → 2048) responses now check `stop_reason`/`finish_reason`; a cut-off rewrite throws a clear error instead of silently destroying the tail of the selection.
- **Clipboard managers no longer archive Tippi's paste roundtrips.** The transient pasteboard writes used for inserting results now carry the `org.nspasteboard.ConcealedType` marker respected by Maccy, Paste, Alfred & co.
- **History CSV export neutralizes spreadsheet formula injection** (`=`, `+`, `-`, `@` field prefixes).

### Fixed — crashes & hangs
- **Settings hotkey recorder crash (SIGSEGV).** Stopping a recording and then clicking any recorder again called `NSEvent.removeMonitor` twice on the same token (over-release). The cleanup hook now holds the token itself with identity-checked, idempotent removal. This was the cause of the crash logs from 2026-06-03 and 2026-06-10.
- **Dictation can be cancelled.** Pressing the dictation hotkey while "Transcribing…" is shown cancels the in-flight pipeline (toast: "Dictation cancelled"). Previously the press was silently ignored.
- **The AI polish step is capped at 30 seconds.** A slow polish provider (e.g. a large local model cold-starting) could hold "Transcribing…" for minutes; past the cap the raw transcript is inserted.
- **whisper-cli gets SIGKILL if it ignores SIGTERM** — a hung Metal call can no longer leave dictation stuck in "Transcribing…" forever.
- **An unresponsive target app can no longer freeze Tippi.** Accessibility calls are capped process-wide at 2 s.
- **The ⌘, Settings scene no longer crashes** on the Hotkeys tab (missing GlobalKeyMonitor environment object).
- **The MLX server is stopped on app quit** — it used to outlive Tippi, holding the model in RAM and blocking its port.

### Fixed — reliability
- **Whisper model downloads no longer race the temp file.** The URLSession download is staged synchronously before the async hop; intermittent "file doesn't exist" failures are gone. Cancelling a download no longer reports a spurious error, and deleting the active model now falls back to auto-detecting other installed models.
- **Double-press at dictation start fixed** — a second hotkey press while the mic-permission prompt was open started a second recording on the same recorder.
- **Gemini no longer crashes on a malformed model name** (free-form settings field is now percent-encoded instead of force-unwrapped).
- **`make build` dev builds now bundle whisper-cli** — dictation in locally built (non-DMG) installs silently did nothing because the binary was only injected by the release pipeline.

### Changed
- **Dictation transcribes ~15 % faster:** whisper-cli now runs with `--flash-attn` (mathematically exact — output verified identical). The Whisper model file is additionally pre-warmed into the OS cache while you are still speaking, hiding the multi-second cold load on the first dictation after launch.

All notable changes to Tippi will be documented in this file.

## [1.10.2] — 2026-06-03

### Fixed
- **App froze for 2–5 s on every hotkey press.** Tippi registers three redundant trigger paths by design — a Carbon main hotkey (id 1), a Carbon safety hotkey (id 99, hardcoded ⌃⌥⌘T for "always works without Input Monitoring"), and an `NSEvent` global+local monitor. When the user-configured combo coincides with the safety, or when the same combo is reachable through several paths, a single keystroke dispatched several async `handleTriggered` calls in parallel. The existing `popupController.isOpen` guard didn't help, because all racing callers reached it before any of them had actually opened the popup. The competing calls then collided on the Accessibility selection-capture and the popup-open phase, and the UI stalled until the losers gave up. Tippi now sets a synchronous in-flight flag on `@MainActor` before any `await`, with a `defer` that releases it on every return path. A future repro can be diagnosed straight from Console.app — the ignore branch logs `in-flight=…`, `popup=…`, `preview=…`.

## [1.10.1] — 2026-06-03

### Fixed
- **Hotkey recorder swallowed keystrokes after switching settings tabs.** SwiftUI's `TabView` mounts every tab eagerly. If you had ever opened the recorder in one tab (e.g. **Hotkeys**) and then moved to another (e.g. **Voice** → Dictation), the first recorder's `NSEvent.addLocalMonitor` was still installed and — because monitors dispatch LIFO — silently consumed the keystroke you meant for the second recorder. The visible field stayed in "press now" forever. New behavior: starting a recording forces any previously-started recorder to release its monitor first, so only the recorder you actually clicked is listening.
- **Recording a dictation hotkey no longer overwrites your prompt hotkey.** The recorder used to hardcode `KeyComboStore.save(combo)` — the prompt-hotkey store — regardless of which combo binding it was attached to. Setting a new dictation combo in **Voice** therefore wiped out the prompt-hotkey in `tippi.hotkeyCombo.v1` as a side-effect (the dictation store got written via the parent's `.onChange`, so the dictation combo itself was correct, but the prompt combo silently followed it). The recorder no longer touches any store; persistence is fully delegated to the parent view's `.onChange` handler, where it already happened.

## [1.10.0] — 2026-06-02

### Added
- **Defuse mode** (23. built-in prompt) — turns an emotionally written or spoken message into a calm, respectful, and solution-oriented version. Removes insults, threats, sarcasm, and unnecessary escalation while preserving facts, urgency, and the actual goal. Symbol: `flame.fill`. Title: "Defuse" / "Dampf ablassen". Lives in the Communication group of the cursor popup. System prompt adapted from `cmagnussen/blitztext-app` (MIT) — see `NOTICES.md` for attribution.
- **Add emojis mode** (24. built-in prompt) — places fitting emojis throughout the text at medium density (roughly every 1–2 sentences), preserves style and meaning, fixes obvious typos. Symbol: `face.smiling`. Title: "Add emojis" / "Emojis einfügen". Lives in the Tone & style group. System prompt adapted from `cmagnussen/blitztext-app` (MIT, medium-density variant) — see `NOTICES.md` for attribution. Users wanting lighter/heavier emoji density can copy this as a Custom prompt and adjust the wording.

### Technical
- New top-level `NOTICES.md` documenting third-party prompt adoptions (MIT-licensed work from cmagnussen/blitztext-app).

## [1.9.0] — 2026-06-01

### Added
- **Encrypted local History (opt-in)** — every AI transformation can now be logged to a local SQLite database, with the `input` and `output` fields encrypted at rest using AES-GCM (CryptoKit). The 256-bit key is generated lazily on first use and lives in your macOS Keychain (`com.tippi.app` / `history.encryption.key`, `WhenUnlockedThisDeviceOnly`, **no iCloud sync**). Default OFF — Tippi writes nothing to disk until you toggle it on.
- **Settings → History tab** — turn recording on/off, browse the 200 most recent entries (newest first), open any entry in a side-by-side input/output detail sheet, delete individual rows from a context menu, or wipe the whole store with a confirmation dialog.
- **JSON + CSV export** — full decrypted dump from the History tab via standard `NSSavePanel`. Files are named `tippi-history-YYYY-MM-DD-HHMMSS.{json,csv}`. CSV escaping is RFC 4180-compliant (fields with commas, quotes, or newlines are double-quoted).
- **In-app Help section for History** (EN + DE) — explains the opt-in design, where the key lives, and how to wipe or export.

### Changed
- **Privacy claim updated**: "No request history saved" is no longer correct now that opt-in history exists. The README and About tab now say "No request history by default — opt-in encrypted local History (AES-GCM, Keychain key, no cloud)".
- **`CompletionResult` exposes `providerID` and `model` separately** in addition to `providerDisplay`, so callers (PreviewView, DictationController) can log structured metadata to History without parsing the human-readable display string.

### Technical
- **GRDB 7.x added as SPM dependency** (`groue/GRDB.swift`, `from: 7.0.0`) for the SQLite layer. System SQLite is used — **not SQLCipher**, because GRDB+SQLCipher SPM integration would require either CocoaPods, a GRDB fork, or manual `xcframework` linking. Field-level CryptoKit encryption gives the same effective security for Tippi's threat model (Keychain is the single point of failure either way), keeps the build pipeline clean, and adds zero non-Apple crypto code.

## [1.8.2] — 2026-05-24

### Added
- **In-app Help: new "Links & resources" section** listing every Tippi resource in one place — GitHub repository, landing page (miwixyz.github.io/Tippi/), one-pager (docs/ONE-PAGER.md), changelog, and latest release with DMG download. All entries render as clickable Markdown links.
- **About tab now exposes three links** — GitHub · Landing page · One-pager (was: GitHub only).

### Changed
- **Voice Help section expanded** to cover the v1.8.0 dictation polish (opt-in LLM smoothing, polish-provider override, skip-short heuristic, graceful fallback) and the v1.8.1 menubar dictation-language quick switcher. Previously these features only existed in the CHANGELOG and the Settings UI — now they're discoverable from the in-app Help where users actually look.
- **Help bodies are now rendered as inline Markdown** via `AttributedString`. URLs formatted as `[label](url)` are clickable; plain text remains selectable. Falls back to verbatim text on parse failure — no crashes if a localization slip introduces malformed Markdown.

## [1.8.1] — 2026-05-24

### Added
- **Menubar quick switcher for the dictation language**: a new "Dictation Language" submenu in Tippi's menubar lets you change Whisper's source language (Auto / Deutsch / English / Español / Français / 日本語) in one click — no more opening Settings just to switch between German calls during the day and Spanish calls in the evening. The active language is checkmarked; the picker in Settings → Voice → Language continues to work and stays in sync.

## [1.8.0] — 2026-05-24

### Added
- **Dictation polish** (opt-in): after Whisper transcribes your dictation, Tippi can send the raw text through an LLM provider to remove filler words ("um", "uh", "äh", "ähm", "halt", "also"), add punctuation, and fix obvious self-corrections — then insert the polished text at your cursor. Toggle in **Settings → Voice → Dictation Mode → "Polish transcript with AI"**. Default OFF. The polishing prompt is fully editable and language-agnostic (keeps your source language).
- **Polish-provider override**: pick a separate provider + model just for the polish step (e.g. Groq for dictation, OpenAI for everything else). Default "use active provider"; switching to Groq + Llama 3.1 8B Instant typically takes polish latency from 2–5 s down to well under 1 s — Pismo-class speed.
- **Groq provider** (new): OpenAI-compatible chat completions on Groq's LPU hardware. Llama 3.1 8B Instant (~800 tok/s) and Llama 3.3 70B Versatile (~270 tok/s) preset out of the box. Free tier available at console.groq.com.
- **Scaleway provider** (new, **EU-hosted Paris**): OpenAI-compatible chat completions on Scaleway's Generative APIs. Llama 3.1 8B Instruct (~300 tok/s), Llama 3.3 70B Instruct (~250 tok/s) and Mistral Nemo 12B preset out of the box. Combines Groq-class speed with GDPR/DSGVO compliance — the right default for German-language dictation polish that must not leave the EU. Free tier ~1M tokens/month at console.scaleway.com.
- **Curated model picker**: every hosted provider (OpenAI / Anthropic / Gemini / Mistral / Groq) now offers a dropdown of current, suitable models with a fastest/balanced/premium label, plus a "Custom…" option for IDs Tippi doesn't ship yet. Deprecated IDs (gpt-3.5, claude-3, gemini-1.5) removed.
- **Graceful fallback**: if the LLM call fails (no API key, network error, empty response) the raw Whisper transcript is inserted instead — dictation never breaks because of LLM trouble.
- **Skip-short heuristic**: utterances shorter than 20 characters ("ja", "ok", "danke") bypass the polish step entirely, so single-word dictations stay instant.

### Changed
- **OpenAI default model is now `gpt-4o-mini`** (was `gpt-5-mini`). The gpt-5 reasoning family adds thinking-token latency that's wrong for Tippi's "fix this short text, return the result" UX. Users who want reasoning can still pick gpt-5/gpt-5-nano/gpt-5-mini from the model dropdown.

### Fixed
- **OpenAI reasoning-family models (gpt-5*, o1*, o3*, o4*) no longer fail with `400 Unsupported value: 'temperature' does not support 0.3 with this model`.** Tippi previously hardcoded `temperature=0.3` for every OpenAI call; reasoning models only accept the default value. The `temperature` field is now omitted for those models and kept at 0.3 for gpt-4o*, gpt-4*, gpt-3.5*. Affected every Tippi feature using the OpenAI provider — not just the new dictation polish.

## [1.7.3] — 2026-05-22

### Changed
- **Transforming a selection in apps that ignore Accessibility writes** (Electron/Chromium: Obsidian, Claude, ChatGPT, Slack, VS Code) no longer appends the result next to the original. Tippi detects the ignored write, copies the result to the clipboard, and shows a "Copied — press ⌘V to insert" toast — so nothing unexpected is written into the document. Native apps still replace in place; dictation still inserts at the cursor everywhere.

## [1.7.2] — 2026-05-22

### Fixed
- **Double paste in Electron/Chromium apps** (Obsidian, Claude, ChatGPT, Slack, VS Code): the synthetic ⌘V was posted to two event taps, so those apps pasted the text twice. Dictation and the clipboard fallback now post a single ⌘V. **Dictation now works correctly in Electron apps.**
- **Stale clipboard mistaken for the selection**: when a synthetic ⌘C produced no copy (nothing selected, or the app ignored it), capture returned whatever happened to be on the clipboard. Capture now checks the clipboard change-count and discards a no-op copy instead of handing back unrelated content.
- **AX writes that report success but do nothing** (Electron/Chromium ignore them): insertion now verifies the element value actually changed and falls back to the clipboard path instead of silently failing.

### Known limitation
- Transforming and **replacing selected text in Electron/Chromium apps is not reliable** — those editors drop the live selection the moment the action picker appears and ignore Accessibility text writes, so the result is appended rather than replacing. Dictation (insert at cursor) and replacing in native apps (Mail, Notes, TextEdit, Pages, Word) work as expected.

## [1.7.1] — 2026-05-22

### Fixed
- **Voice Instruction answered the text instead of transforming it**: the spoken instruction is now wrapped in a hardened system prompt that treats the selected text strictly as content to transform and never answers or replies to a question contained in it.
- **"Replace" appended instead of replacing in the AI preview**: the preview's Replace/Append now reuse the selection range captured at trigger time and replace via the Accessibility API (the same fix already applied to local quick actions in 1.6), instead of falling back to a clipboard paste after the preview window stole focus and collapsed the selection.

## [1.7.0] — 2026-05-22

### Added
- **Dictation mode**: a dedicated hot key (default **⌃⌥⌘M**) starts recording, pressing it again stops recording, transcribes locally via Whisper, and inserts the text at the cursor — no popup, no text selection required.
- **Recording indicator**: a floating, non-activating indicator shows "Recording…" (pulsing) and "Transcribing…" status at the bottom of the active screen during dictation.
- **Dictation settings** (Settings → Voice): enable toggle plus a configurable hot key, gated on a downloaded Whisper model.

### Fixed
- **Carbon hot keys now check their `EventHotKeyID`**: handlers previously fired for every hot-key event, which would have caused the new dictation key and the main trigger to cross-fire. Each handler now reacts only to its own id (main = 1, dictation = 2, safety = 99).

## [1.6.0] — 2026-05-22

### Added
- **PopClip-style local quick actions** in the Tippi popup for selected text: Bold, Italic, Underline, Strikethrough, Uppercase, Lowercase, Capitalize Words, Underscore, Hyphenate, Brackets, Join Lines, Character Count, and Word Count.
- **Rich-text formatting path** for Bold/Italic/Underline/Strikethrough using RTF pasteboard data, with Markdown/plain-text fallback for apps that do not accept rich text.
- **Quick action counts** show character and word counts inline without changing the selected text.
- **Settings toggle** (Settings → General) to show or hide local quick actions.
- **Help tab section** (EN + DE) explaining local quick actions, permissions, and troubleshooting.

### Changed
- **Default modifier hotkey** for legacy `HotkeyManager` is now **⌥⌘T combo mode** instead of double-tap Option, so the documented shortcut works without Input Monitoring.
- **Text capture order**: clipboard `⌘C` runs before activating the source app, while the front app still owns the selection (immediately after hotkey).
- **Text insertion** targets the source app via Accessibility tree search, then falls back to dual-tap `⌘V` paste.

### Fixed
- **“No text captured”** when selection was visible: capture no longer waits on mic permission before reading text; pasteboard detection accepts identical clipboard content after copy; System Events + full window AX tree for TextEdit and similar apps.
- **Greyed-out / no-op quick actions**: popup closes before paste; selection is re-captured after closing the popup when the initial capture failed; paste runs synchronously in the action handler.
- **Popup showed quick actions without working text**: orange hint when capture failed; buttons stay clickable and retry capture on tap.
- **Local quick actions appended instead of replacing on macOS 26**: the popup steals focus and collapses the source app's selection, so the clipboard `⌘V` fallback pasted after the original text. The focused element and selection range are now captured at trigger time (selection still live) and the result is re-selected and replaced via the Accessibility API — works cross-app without bringing the source app to front.
- **Accessibility permission lost on every rebuild**: `make build` now signs with the Developer ID certificate instead of ad-hoc, giving a stable TCC identity (Team ID + bundle ID) so the granted Accessibility permission persists across local builds instead of resetting with each new code hash.

## [1.5.7] — 2026-05-22

### Changed
- **Local MLX speed optimized**: the default local MLX model is now Llama 3.2 3B Fast/Balanced instead of the slower 8B quality preset.
- **Local generation budget capped dynamically** so MLX transformations avoid slow runaway completions while still allowing longer rewrites when the selected text is longer.
- **Local provider timeouts tightened** for faster fallback when Ollama or a running local model does not respond.

### Added
- **Preview latency badge** now shows how long the AI generation took, making local model speed visible while testing presets.
- **MLX Help and README guidance** now explain the Fast/Balanced default and when to choose larger quality presets.

## [1.5.6] — 2026-05-22

### Fixed
- **Local build output path**: `make build` now stops a running local Tippi, writes to `build/Build/Products/Release`, and ad-hoc signs the app so Sparkle loads correctly during local testing.
- **Sparkle version ordering** fixed for local builds: `CURRENT_PROJECT_VERSION` is now higher than the public `1.5.6` appcast build, so update checks no longer offer an older public release over a newer local build.
- **Runtime safety hardening** for text capture, pasteback, voice recording, local provider fallback, MLX server detection, and release publishing.
- **Voice recording cleanup** now stops recordings when the popup closes and prevents `whisper-cli` subprocess hangs with cancellation, stderr draining, and timeout handling.
- **Local provider fallback** now skips unavailable Ollama/MLX providers instead of blocking the local demo fallback.
- **Release pipeline** now derives the default version from `project.yml`, parses notarization JSON robustly, fails closed on GitHub release upload errors, and avoids fragile `head` pipes in signing checks.
- **Release version drift protection** now fails the release if `release.env VERSION` does not match `project.yml` `MARKETING_VERSION`.
- **Localization drift** fixed for the English update-menu label and duplicate Voice model title.

## [1.5.5] — 2026-05-15

### Added
- **6 more built-in prompts**, bringing the total to 22:
  - **Explain like I'm 10** — for a 10-year-old, one everyday analogy, no jargon
  - **Email reply** — friendly professional reply, matched formality, neutral closing (no hard-coded name)
  - **LinkedIn post** — first-person hook, short paragraphs, 2–3 hashtags, no "Thoughts?" cliché
  - **Instagram caption** — emotional, max 150 words, hook works after the "...more" truncation, 3–5 hashtags
  - **Facebook post** — conversational storytelling, sparing hashtags, no marketing-speak
  - **Translate → ES** — natural modern Spanish

## [1.5.4] — 2026-05-15

### Added
- **5 new built-in prompts**:
  - **Humanize** — strips AI tells (corporate buzzwords, hedge phrases, em-dash flow, bombastic adjectives) so text reads like a human wrote it
  - **TL;DR** — 1–2 plain-prose sentences, no labels, no bullets
  - **Bullet points** — converts every distinct thought into its own bullet, no condensing
  - **Key points** — extracts max 5 short essence-bullets (verdichtet)
  - **Action items** — pulls every to-do, each bullet starts with an action verb

### Changed
- **All 11 existing built-in prompts rewritten** for sharper, more reliable output on smaller local models:
  - Explicit negative instructions (no `Here is the improved text:` intros, no quote-wrapping, no commentary)
  - Hard `{language}` enforcement to prevent accidental English translation
  - Concrete thresholds where vague before (`max 5 points`, `1–2 sentences`, `roughly 30% shorter`)
  - Tighter `Return ONLY …` clauses for single-block parseable output
- **`Adapt for App` renamed to `Für App anpassen` (DE) / `Adapt for App` (EN)** for clarity; expanded its built-in app list (Slack/WhatsApp/Telegram/Discord/iMessage · Mail/Outlook/Gmail/Spark · Notes/Notion/Obsidian/Bear · LinkedIn).

### Total
16 curated built-in prompts. Custom prompts in the Prompts tab are unaffected.

## [1.5.3] — 2026-05-15

### Changed
- **MLX model presets expanded from 3 to 6**, all instruct (no chain-of-thought reasoning), spread across the three RAM tiers:
  - 8 GB Mac: **Llama 3.2 3B** ⭐ fast · **Phi-4-mini 3.8B** (Microsoft, 23 languages)
  - 16 GB Mac: **Gemma 3 4B** (Google, 140+ languages) · **Llama 3.1 8B** ⭐ recommended · **Qwen 2.5 7B** (multilingual, strong German)
  - 32 GB Mac: **Qwen 2.5 14B** ⭐ premium
- Each tier has at least one specialist alternative (multilingual coverage, Microsoft license) so users can match the model to their workflow without leaving the curated picker.

## [1.5.2] — 2026-05-15

### Changed
- **MLX model presets curated for text rewrites**: removed 4 presets that emit chain-of-thought "reasoning" tokens before any usable content (Qwen3.5 0.8B/2B/9B, DeepSeek-R1) — these are unsuitable for Tippi's "fix this text, return only the result" interaction. Kept 3 presets, one per RAM tier:
  - Llama 3.2 3B (8 GB Mac, fast)
  - Llama 3.1 8B ⭐ (16 GB Mac, recommended default)
  - Qwen2.5 14B (32 GB Mac, best quality)
- The Custom field is still available for power users who want a different model.

### Note
- If you previously selected one of the removed presets (e.g. Qwen3.5 0.8B), Settings will fall back to "Custom" with your old repo ID. Switch to one of the curated presets above for better results.

## [1.5.1] — 2026-05-15

### Fixed
- **MLX transformations hung at "AI is thinking…"** when more than one model existed in the HuggingFace cache:
  - `MLXProvider` was deriving the request's `model` field from `/v1/models[0].id`, which mlx_lm.server populates with *every* cached model in arbitrary order — not the model we explicitly launched the server with. The fix sends `MLXServerManager.model` (the configured HF repo ID) directly, so requests always match the loaded model.
- **Zombie mlx_lm.server processes** from previous Tippi sessions could survive an app quit and silently block port 8080 for the next launch. `MLXServerManager.start()` now runs `pkill -f mlx_lm.server` before spawning, so each new session begins with a clean server bound to the user's currently configured model.

## [1.5.0] — 2026-05-15

### Added
- **In-app MLX installer** — MLX is no longer Terminal-only. When you pick MLX as your provider in Settings and the toolchain isn't installed yet, Tippi shows a prominent "Install MLX…" button. A guided sheet handles the rest:
  - Phase 1: installs `uv` (Astral's Python tool installer) via the official installer if missing
  - Phase 2: installs `mlx-lm` via `uv tool install mlx-lm`
  - Live log, status indicators per phase, copyable fallback command if anything fails
  - No Terminal required for the typical happy path

Makes the fastest local AI backend on Apple Silicon (~1.5–2× faster than Ollama) accessible to non-technical users.

## [1.4.2] — 2026-05-15

### Changed
- **In-app Help** — Settings → Help now has a dedicated MLX section and the AI providers list mentions all 6 providers (was: 5)
- **About tab** — feature line corrected to "6 AI providers (4 cloud + 2 local)" (was: 5)

### Internal
- `scripts/release.sh` now runs a pre-build drift check: refuses to release when shipped providers don't appear in Help / About strings (EN + DE). Prevents future "the app says 5 providers but ships 6" type drift.

## [1.4.1] — 2026-05-15

### Changed
- **MLX server now auto-starts** — no more manual start required:
  - Pre-warmed on app launch when MLX is your preferred provider — first transformation is instant instead of waiting 30–60s
  - Auto-starts when you switch to MLX in Settings
  - Auto-restarts with new settings when you change model or port and save
- **Temperature 0.3** for MLX completions — more consistent rewrites, less creative drift
- Manual Start / Stop button in Settings remains for power users (e.g. to free RAM)

## [1.4.0] — 2026-05-15

### Added
- **MLX provider** — 6th AI backend: Tippi manages a local `mlx_lm.server` process on-demand
  - No Ollama required, ~1.5–2× faster than Ollama on Apple Silicon
  - OpenAI-compatible API to localhost
  - 7 RAM-tiered model presets (8 / 16 / 32 GB) plus a custom field
  - Configurable port, status indicator, manual Start / Stop in Settings
  - Model ID resolved automatically from the running server via `/v1/models` — works with both HuggingFace repo IDs and local cache paths
  - Fallback decoding for thinking-style models that return `reasoning` instead of `content`
  - Default model: `Meta-Llama-3.1-8B-Instruct-4bit` (no chain-of-thought overhead, fast on M2 Pro 16 GB and up)

## [1.3.0] — 2026-05-15

### Added
- **5 new built-in prompts** — Make Formal, Make Casual, Simplify, Summarize, Adapt for App
- **Import / Export for custom prompts** — share your prompts as `.tippipack` files; import merges or replaces; export all or a single prompt; fresh UUIDs on import to avoid collisions
- All built-in prompts now use `{language}` variable to stay in the detected language of the selected text

## [1.2.0] — 2026-05-15

### Added
- **Prompt Variables** — Custom prompts can now include dynamic placeholders that are resolved at trigger time:
  - `{clipboard}` — current clipboard content
  - `{app_name}` — name of the source application (e.g. Mail, Safari)
  - `{language}` — detected language of the selected text (e.g. German, English)
  - `{selected_text}` — the captured text itself (useful when building context-aware system prompts)
- **Variable hint** in Settings → Prompts editor — available variables are shown below the instruction field

## [1.1.11] — 2026-05-14

### Changed
- **Brand Colors** — Accent `#3070F0`, Navy `#020B1D`, Surface `#E5DEDA` (aus Brand Guide extrahiert)
- **Fenster-Hintergrund** — adaptiv: `#020B1D` im Dark Mode, System-Standard im Light Mode
- **Sparkle Update-Fenster** — liegt jetzt immer im Vordergrund (LSUIElement-Fix via `SPUStandardUserDriverDelegate`)
- **Swift Concurrency** — Timer-Closure in `AudioRecorder` und `FileManager`-Capture in `WhisperModelManager` gefixt

## [1.1.10] — 2026-05-14

### Changed
- **Über-Tab Icon** — zeigt jetzt das Tippi-Maskottchen statt des SF Symbols

## [1.1.9] — 2026-05-14

### Changed
- **Neues App-Icon** — Tippi-Maskottchen (Roboter mit Sprechblase)
- **Neues Menübar-Icon** — Custom Tippi-Icon statt SF Symbol, Template Image (passt sich automatisch an Light/Dark Mode an)

## [1.1.8] — 2026-05-14

### Changed
- **Brand Kit** — Signal Blue Akzentfarbe, überarbeiteter About-Header, neue Brand Color Assets
- **Popup selection color** — selektierter Eintrag nutzt jetzt `selectedMenuItemTextColor` (korrekte Systemfarbe)
- **Texte poliert** — alle UI-Texte für Public Release überarbeitet
- **Copyright** korrigiert

## [1.1.7] — 2026-05-13

### Fixed
- **App unresponsive after one use** — when the preview window was closed via the native close button (red ✕ or Cmd-W), the internal `isOpen` flag stayed `true` permanently, blocking every subsequent trigger. Fixed by wiring `NSWindowDelegate.windowWillClose` to reset state regardless of how the window is closed.

## [1.1.6] — 2026-05-13

### Fixed
- **Dictation prompt picker** — after dictating, the popup now highlights the first AI prompt by default (not "Insert directly"). Pick any AI prompt to process the transcript, or click "Direkt einfügen" explicitly to paste as-is.

## [1.1.5] — 2026-05-13

### Fixed
- **Sparkle updates not delivered** — `CFBundleVersion` (build number) was hardcoded to `1` in every release. Sparkle compares the build number to decide if an update is available, so all versions looked identical. Build number now derives from `git rev-list --count HEAD` and increments automatically with every release.

## [1.1.4] — 2026-05-13

### New
- **Direkt einfügen** — after dictation, the popup now shows an "Insert directly" row at the top (default, press Return). Dictated text is pasted immediately without going through an AI prompt.
- **Voice instructions for selected text** — when text is selected, the mic button changes to "Speak your instruction…". Speak a custom command (e.g., "make this shorter and more formal") and Tippi applies it directly via AI — no prompt picker needed.

## [1.1.3] — 2026-05-13

### Fixed
- **About tab version display** — version was hardcoded to "1.0.0" instead of reading from the app bundle. Now displays the real installed version via `CFBundleShortVersionString`.

## [1.1.2] — 2026-05-13

### Fixed
- **Whisper model crash fixed** — root cause: Homebrew's whisper-cpp 1.8.4 uses GGML 0.11.1 which loads GPU/CPU backends as separate `.so` plugins from a hardcoded Homebrew path. With Hardened Runtime, macOS blocks these plugins (Team ID mismatch). whisper-cli was crashing with `GGML_ASSERT(device) failed` before even processing audio. Fix: whisper-cli is now built from source (whisper.cpp v1.7.4) with all backends compiled in statically (`GGML_BACKEND_DL=OFF`, `GGML_METAL_EMBED_LIBRARY=ON`). The binary is fully self-contained — no Homebrew, no external `.so` files, no runtime plugin lookup.
- **Whisper output file path fixed** — `whisper-cli --output-txt` writes `<input>.wav.txt`, not `<input>.txt`. The transcriber now reads the correct sidecar filename. (Was silently producing no output even on successful runs.)
- `libwhisper.1.dylib`, `libggml.0.dylib`, `libggml-base.0.dylib` removed from the app bundle — superseded by the static build.

## [1.1.1] — 2026-05-13

### Fixed
- **Welcome screen on every launch** — setup wizard now appears only once; completing it sets a persistent flag so it is never shown again on subsequent launches.
- **Hotkey inactive on first launch** — root cause was the welcome screen being shown every time; after one-time setup the hotkey activates normally. The wizard's final step now shows the correct localized message ("restart required") instead of a raw internal error string when Input Monitoring requires an app restart.
- **API key "lost" on every launch** — not actually lost; the welcome wizard was re-opening and showing an empty key field. The API-key step now displays a "Key already saved" badge on open when a key is already in the Keychain.
- **Whisper model download silently saves HTML** — the download completion handler now validates the HTTP status code and file size. Downloads that return a CDN error page (< 10 MB) are rejected with a clear error message instead of saving a corrupt model file.

## [1.1.0] — 2026-05-13

### New
- **Voice Input** — dictate text instead of selecting it. Tap the mic button in the popup, speak, and Tippi transcribes locally using Whisper. No internet needed, no cloud, runs on-device.
- **In-app model download** — Settings → Voice → choose a model (Tiny/Base/Small, English or Multilingual), click Download. Progress bar, no Terminal required.
- **Accessibility permission survives restarts** — startup polling + auto-observer ensure Tippi picks up its Accessibility permission after a reboot without needing to re-grant it manually.
- **Microphone permission** managed in Settings → Voice alongside all other voice setup.

### Improved
- Hotkey with no text selected now opens the popup with a mic button instead of a dead-end alert — start dictating immediately.
- Popup shown even when no text is selected (mic entry point).

### Fixed
- Accessibility permission lost after Mac restart (TCC timing race at login, no retry logic).
- Popup sizing fix committed (was described in v1.0.1 but missing from that commit).

## [1.0.1] — 2026-05-13

### New
- **Auto-Updates via Sparkle** — check for updates from the menu bar icon (✏️ → Nach Updates suchen…)
- **Help tab** in Settings — quick reference for hotkey, custom prompts, providers, and troubleshooting
- **Close button** (✕) in the prompt popup header
- **Expanded About tab** — description, feature highlights

### Improved
- Custom prompts now sortable via **Drag & Drop** in Settings → Prompts
- Hotkey settings: added restart hint for cases where new hotkey needs an app restart
- Popup window now positions correctly when cursor is near the bottom of the screen
- Removed outdated "Phase 3 Demo" footer text from popup

## [1.0.0] — 2026-05-12

First public release.

### Highlights

- System-wide AI writing assistant — mark text in any app, hit a hotkey, transform via AI
- Cursor-positioned popup menu with 6 built-in prompts: Improve, Fix Grammar, Translate→DE, Translate→EN, Shorten, Lengthen
- Custom prompts with SF Symbol icons and per-prompt AI instructions
- Preview window with Replace / Append / Copy / Regenerate
- 5 AI providers (defaults as of May 2026):
  - OpenAI — `gpt-5-mini`
  - Anthropic Claude — `claude-haiku-4-5`
  - Google Gemini — `gemini-2.5-flash`
  - Mistral — `mistral-small-latest`
  - Ollama — `llama3.3` (local, no key)
- Per-provider model override
- Default global hotkey: ⌥⌘T (configurable in Settings)
- Autostart at login
- DE + EN UI
- API keys stored in macOS Keychain (BYOK — bring your own key)
- No telemetry, no history, no cloud storage

### Requirements

- macOS 15 Sequoia or later
- Apple Silicon (M1+)
- API key for at least one AI provider (or local Ollama)
