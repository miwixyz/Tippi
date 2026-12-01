# Bausteinsuche (⌥⌘B) – Sicherheitsentwurf

Stand 2026-12-01. Wunsch Michael: Ein Kürzel öffnet aus jedem Programm ein kleines Fenster. Man tippt ein paar
Buchstaben, wählt einen Textbaustein mit Enter, und der Text wird eingefügt. Je Baustein gibt es „förmlicher“ und
„lockerer“: Die KI formuliert um, das Ergebnis erscheint im Fenster, und erst Enter fügt es ein.
Entscheidungen (01.12.): Kürzel ⌥⌘B ab Werk (⌥⇧B fällt weg, weil es in der Belegung „Deutsch“ „‹“ tippt, gemessen),
erst ansehen, dann einfügen, Einfügen direkt an der Schreibstelle statt nur in die Zwischenablage.

## Was gebaut wird

- `AppSnippet.title` und `ImportedSnippet.title` (optional, alte Dateien laden weiter): Name des Bausteins für die Suche.
  Bei Importen ist er reine Tippi-Angabe: nicht Teil der signierten Freigabe (`trigger` + Befehl), wird nie ausgeführt.
  Eine reine Namensänderung lässt die Freigabe stehen und markiert den Eintrag nicht als bearbeitet. Ein erneuter
  Import übernimmt den Namen.
- `SnippetStore.searchableSnippets()`: Liste für das Fenster, gebaut aus `activeTriggers()` und
  `action(forTrigger:)`, also nur aktive, freigegebene Bausteine.
- `SnippetSearch.rank(query:in:)`: reine Such- und Sortierfunktion.
- `SnippetRewriter`: löst die Variablen auf, entfernt die Cursor-Marke und schickt den Text mit dem eingebauten Prompt
  „makeFormal“ oder „makeCasual“ über `PromptProviderOverride.complete` an den gewählten Anbieter.
  Die Wartezeit ist auf 30 s begrenzt.
- `SnippetSearchPanel`, `SnippetSearchModel` und `SnippetSearchView`: Fenster nach dem Vorbild des Emoji-Pickers.
- `SnippetSearchSettings`: Schalter (an) und Kürzel (⌥⌘B).

## Antworten (`rafter-secure-design`: Ingestion, Data Flow, Threat Model)

**Klassifikation.** Bausteintext ist Nutzerinhalt (Anrede, Adressen, Kontodaten möglich). Aufgelöste Variablen sind
Datum und Wochentag.

**Was ausgeführt wird.** Shell-Variablen laufen nur über `store.resolve(action)`, mit derselben Prüfung wie beim
Tippen des Kürzels:
- Eigene Bausteine nur, wenn `DynamicVariableBuilder.canGenerate` den Befehl kennt.
- Importierte Bausteine mit Shell-Variable **erscheinen gar nicht** in der Suche, auch wenn sie freigegeben sind. Das
  ist dieselbe Regel wie in der „:“-Liste (Rafter-Review 2026-09-28): Die Freigabe gilt dem bewusst getippten
  vollständigen Kürzel, nicht einem Treffer in einer Liste.
- Vor dem Auflösen holt das Fenster den Baustein **erneut** über `action(forTrigger:)`. Ein zwischen Öffnen und Enter
  widerrufener oder veränderter Baustein läuft nicht.

**Datenfluss zum Anbieter.** Nur bei „förmlicher“ oder „lockerer“, also nur auf ausdrücklichen Klick oder Tastendruck.
Gesendet wird der aufgelöste Bausteintext an den Anbieter, den Tippi für diesen Prompt ohnehin nutzt (Überschreibung
pro Prompt oder Standardanbieter, lokal oder Cloud). Das Fenster nennt den Anbieter während der Anfrage. Ohne Klick
verlässt kein Text den Mac.

**Was nie geschieht.**
- Einfügen in ein Passwortfeld: Bei `IsSecureEventInputEnabled()` öffnet das Fenster nicht, es kommt ein Hinweis.
- Ungeprüfte KI-Ausgabe: Der umformulierte Text erscheint zuerst im Fenster. Leere Antworten werden abgewiesen
  (`LLMError.nonEmpty`). Der Offline-Ersatz `transform` wird nie eingefügt.
- Mehrzeilige KI-Ausgabe in ein Terminal: In Befehls-Apps (`DictationSettings.commandCapableBundleIDs`) geht
  umformulierter Text einzeilig hinein (`DictationController.singleLine`). Ein Zeilenumbruch aus der KI kann dort
  nichts ausführen. Der unveränderte Baustein verhält sich wie beim Tippen des Kürzels.
- Return: Das Einfügen drückt nie Return.
- Zwischenablage: `TextInsertion.insertViaClipboard` sichert sie, markiert den Inhalt als vertraulich und stellt sie
  wieder her, wie bei jedem Einfügen aus Tippi.
- Falsche App: Ziel ist die App, die beim Öffnen vorn war. `paste` prüft `isExpectedFrontmost` und schickt sonst
  kein ⌘V.

**Bedrohungen.**
| Bedrohung | Maßnahme |
|---|---|
| Fremdes Programm schreibt `AppSnippets.json` mit eigenem Shell-Befehl | `isAppSnippetSafeToExpand` greift unverändert, der Baustein fehlt in der Liste und läuft nicht |
| Freigegebener Shell-Import wird über die Liste ausgelöst | Ausgeschlossen (siehe oben), Test `testApprovedShellImportIsNotSearchable` |
| Freigabe wird widerrufen, während das Fenster offen ist | Erneute Prüfung per `action(forTrigger:)` direkt vor dem Auflösen |
| KI liefert Anweisungen statt Text (Prompt-Injection im Baustein) | Text wird nur angezeigt und erst auf Enter eingefügt, nichts wird ausgeführt |
| Kürzel kollidiert mit einem anderen Tippi-Kürzel | `MailDictationSettings.takenCombos` kennt ⌥⌘B, Test gegen alle Kürzel |
| Fenster nimmt der Ziel-App dauerhaft den Fokus | Panel nur key, solange offen (echtes Suchfeld). Schließt bei Escape, Klick außerhalb, Fokusverlust |

**Nicht geprüft (2026-12-01).** Ob ⌥⌘B in Michaels anderen Apps belegt ist. In Safari und Chrome öffnet dasselbe
Kürzel die Lesezeichen, Tippi hat dort Vorrang (bewusst entschieden).
