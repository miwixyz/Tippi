#!/usr/bin/env python3
"""Builds the Stream Deck profiles the Tippi plugin ships (Michael 17.11.: "ein fertiges Profil mit allen Funktionen").

Format as Stream Deck's own export (measured by Gnotchi on the profile Elgato's Codex plugin ships): ZIP with `package.json`
and `Profiles/<UUID>.sdProfile/{manifest.json, Profiles/<page>/manifest.json}`. Fixed UUIDs, so every run gives the same file.
Two pages for Stream Deck + and Neo (they switch pages on the device itself: touch strip swipe / Neo's page buttons),
six topic pages for the MK.2 with Start · ← · → keys in the bottom row.

Run:  python3 -I tools/deck-profiles.py TippiDeck/dev.mwlr.tippi.deck.sdPlugin/profiles
      (--home <profile UUID> before the folder: own install, Start key returns to that profile)
"""
import base64
import hashlib
import json
import sys
import uuid
import zipfile
from pathlib import Path

PLUGIN = {"Name": "Tippi", "UUID": "dev.mwlr.tippi.deck", "Version": "2.40.2.0"}
NS = uuid.UUID("2b7f0c4e-91d3-4f6a-8c55-0d3e7a1b9f42")   # namespace for fixed UUIDs
STAMP = (2026, 11, 17, 0, 0, 0)


def fixed(name):
    return str(uuid.uuid5(NS, name))


def key_state():
    return [{"FontFamily": "", "FontSize": 10, "FontStyle": "", "FontUnderline": False, "OutlineThickness": 2,
             "ShowTitle": True, "TitleAlignment": "top", "TitleColor": "#ffffff"}]


NAMES = {"dictation": "Diktat", "prompt": "Prompt", "tool": "Werkzeug", "toggle": "Schalter"}


def action(kind, settings, slot):
    return {"ActionID": fixed(f"{slot}-{kind}-{json.dumps(settings, sort_keys=True)}"), "LinkedTitle": True,
            "Name": NAMES[kind], "Plugin": PLUGIN, "Resources": None, "Settings": settings, "State": 0,
            "States": key_state(), "UUID": f"dev.mwlr.tippi.deck.{kind}"}


def dictation(slot, kind="dictation", press="toggle", mode="standard"):
    return action("dictation", {"kind": kind, "press": press, "mode": mode}, slot)


def prompt(slot, pid=""):
    return action("prompt", {"prompt": pid}, slot)


def tool(slot, name):
    return action("tool", {"tool": name}, slot)


def toggle(slot, name):
    return action("toggle", {"toggle": name}, slot)


def writing_keys(p):
    return {
        "0,0": dictation(p + "00"), "1,0": dictation(p + "10", kind="mail"), "2,0": dictation(p + "20", kind="voiceNote"),
        "3,0": prompt(p + "30"),
        "0,1": prompt(p + "01", "improve"), "1,1": prompt(p + "11", "translateEN"), "2,1": prompt(p + "21", "shorten"),
        "3,1": toggle(p + "31", "language"),
    }


def tool_keys(p):
    return {
        "0,0": tool(p + "00", "translate"), "1,0": tool(p + "10", "emoji"), "2,0": tool(p + "20", "notes"),
        "3,0": tool(p + "30", "quickNotes"),
        "0,1": tool(p + "01", "screenText"), "1,1": tool(p + "11", "password"), "2,1": toggle(p + "21", "autocomplete"),
        "3,1": toggle(p + "31", "pause"),
    }


def dials(p):
    return {"0,0": dictation(p + "d0"), "1,0": prompt(p + "d1", "improve")}


IMGS = Path(__file__).resolve().parent / "deck-profile-imgs"   # Glas key images for Elgato's own actions (144 px)
NO_KEY = {"KeyCmd": False, "KeyCtrl": False, "KeyModifiers": 0, "KeyOption": False, "KeyShift": False,
          "NativeCode": -1, "QTKeyCode": 33554431, "VKeyCode": -1}


def elgato(slot, uuid_, name, plugin, settings, image):
    """One of Stream Deck's built-in actions, as measured in Michael's ProfilesV3 (03.12.). The image carries the label."""
    return {"ActionID": fixed(f"{slot}-{uuid_}"), "LinkedTitle": True, "Name": name,
            "Plugin": {"Name": plugin, "UUID": uuid_.rsplit(".", 1)[0] if plugin == "Pages" else uuid_, "Version": "1.0"},
            "Resources": None, "Settings": settings, "State": 0, "UUID": uuid_,
            "States": [{"Image": image, "ShowTitle": False}]}


def nav(p, last, home):
    """Bottom row of every MK.2 page: Start (back to the profile `home`, empty = Michael picks it once) · ← · →."""
    keys = {"0,2": elgato(p + "home", "com.elgato.streamdeck.profile.rotate", "Switch Profile", "Switch Profile",
                          {"DeviceUUID": "", "PageIndex": 1, "ProfileUUID": home}, "standardprofil.png")}
    if p[-1] != "1":
        keys["3,2"] = elgato(p + "prev", "com.elgato.streamdeck.page.previous", "Previous Page", "Pages", {},
                             "seite-zurueck.png")
    if not last:
        keys["4,2"] = elgato(p + "next", "com.elgato.streamdeck.page.next", "Next Page", "Pages", {},
                             "seite-weiter.png")
    return keys


def snippet_search(slot):
    """⌥⌘B Snippet search: not a deck command, so Elgato's own key-command action (option + command = 12, B = 11)."""
    combo = {"KeyCmd": True, "KeyCtrl": False, "KeyModifiers": 12, "KeyOption": True, "KeyShift": False,
             "NativeCode": 11, "QTKeyCode": 66, "VKeyCode": 11}
    return elgato(slot, "com.elgato.streamdeck.system.hotkey", "Hotkey", "Activate a Key Command",
                  {"Coalesce": True, "Hotkeys": [combo, NO_KEY, NO_KEY, NO_KEY]}, "textbausteine.png")


def mk2_pages(home=""):
    """Stream Deck MK.2 (5 x 3): one page per topic, every function of the plugin plus every built-in prompt.
    Top two rows + 1,2 and 2,2 hold functions, the bottom row ends in Start · ← · → (Michael 03.12.)."""
    P = "mk"
    pages = [
        ("Sprechen", {
            "0,0": dictation(P + "1a"), "1,0": dictation(P + "1b", kind="mail"),
            "2,0": dictation(P + "1c", kind="voiceNote"), "3,0": dictation(P + "1d", kind="reply"),
            "4,0": tool(P + "1e", "lastDictation"),
            "0,1": dictation(P + "1f", mode="shift"), "1,1": dictation(P + "1g", mode="control"),
            "2,1": dictation(P + "1h", mode="command"), "3,1": dictation(P + "1i", mode="option"),
            "4,1": toggle(P + "1j", "language"),
            "1,2": dictation(P + "1k", press="hold"), "2,2": tool(P + "1l", "popup")}),
        ("Umschreiben", {
            "0,0": prompt(P + "2a", "improve"), "1,0": prompt(P + "2b", "fixGrammar"),
            "2,0": prompt(P + "2c", "shorten"), "3,0": prompt(P + "2d", "lengthen"), "4,0": prompt(P + "2e", "humanize"),
            "0,1": prompt(P + "2f", "makeFormal"), "1,1": prompt(P + "2g", "makeCasual"),
            "2,1": prompt(P + "2h", "simplify"), "3,1": prompt(P + "2k", "leadWithPoint"),
            "4,1": prompt(P + "2j", "addEmojis"), "2,2": tool(P + "2l", "popup")}),
        ("Zusammenfassen", {
            "0,0": prompt(P + "3a", "summarize"), "1,0": prompt(P + "3b", "tldr"),
            "2,0": prompt(P + "3c", "bulletpoints"), "3,0": prompt(P + "3d", "meetingNotes"), "4,0": prompt(P + "3e", "todos"),
            "0,1": prompt(P + "3g", "linkedinPost"), "1,1": prompt(P + "3h", "instagramCaption"),
            "2,1": prompt(P + "3i", "facebookPost"), "2,2": tool(P + "3l", "popup")}),
        ("Nachrichten", {
            "0,0": prompt(P + "6a", "emailReply"), "1,0": prompt(P + "6b", "followUp"),
            "2,0": prompt(P + "6c", "declinePolitely"), "3,0": prompt(P + "6d", "defuse"),
            "4,0": prompt(P + "6e", "adaptForApp"), "2,2": tool(P + "6l", "popup")}),
        ("Übersetzen", {
            "0,0": prompt(P + "4a", "translateDE"), "1,0": prompt(P + "4b", "translateEN"),
            "2,0": prompt(P + "4c", "translateES"), "3,0": prompt(P + "4d", "chainCleanupEN"),
            "4,0": tool(P + "4e", "translate"), "2,2": tool(P + "4l", "popup")}),
        ("Werkzeuge", {
            "0,0": tool(P + "5a", "emoji"), "1,0": tool(P + "5b", "notes"), "2,0": tool(P + "5c", "quickNotes"),
            "3,0": tool(P + "5d", "screenText"), "4,0": snippet_search(P + "5e"),
            "0,1": tool(P + "5f", "password"), "1,1": toggle(P + "5g", "autocomplete"), "2,1": toggle(P + "5h", "pause"),
            "2,2": tool(P + "5l", "popup")}),
    ]
    out = []
    for i, (name, keys) in enumerate(pages, 1):
        keys.update(nav(f"{P}{i}", i == len(pages), home))
        out.append((name, keys, None))
    return out


# Device models measured 17.11. in Michael's ProfilesV3 (Gnotchi): Stream Deck + = 20GBD9901, Stream Deck Neo = 20GBJ9901,
# Stream Deck MK.2 = 20GBL9901 (03.12., Knippi's MK.2 profile: Keypad controller only).
PROFILES = [
    {"file": "tippi-mk2", "model": "20GBL9901", "second": None, "pages": mk2_pages()},
    {"file": "tippi-plus", "model": "20GBD9901", "second": "Encoder",
     "pages": [("Schreiben", writing_keys("pw"), dials("pw")), ("Werkzeuge", tool_keys("pt"), dials("pt"))]},
    {"file": "tippi-neo", "model": "20GBJ9901", "second": "Neo",
     "pages": [("Schreiben", writing_keys("nw"), None), ("Werkzeuge", tool_keys("nt"), None)]},
]


def build(p, target: Path):
    prof = fixed(p["file"] + "-profile").upper()
    pages = [fixed(f"{p['file']}-page-{i}") for i in range(len(p["pages"]))]
    default = fixed(p["file"] + "-default")
    manifest = {"Device": {"Model": p["model"], "UUID": fixed(p["file"] + "-device")}, "Name": "Tippi",
                "Pages": {"Current": "00000000-0000-0000-0000-000000000000", "Default": default, "Pages": pages},
                "Version": "3.0"}
    def controllers(keys, second):
        out = [{"Actions": keys, "Type": "Keypad"}]
        return out + [{"Actions": second, "Type": p["second"]}] if p["second"] else out

    default_manifest = {"Controllers": controllers(None, None),
                        "Icon": "", "Name": ""}
    package = {"AppVersion": "7.6.1.23033", "DeviceModel": p["model"], "DeviceSettings": None, "FormatVersion": 1,
               "OSType": "macOS", "OSVersion": "27.2", "RequiredPlugins": [PLUGIN["UUID"]]}
    root = f"Profiles/{prof}.sdProfile"
    path = target / f"{p['file']}.streamDeckProfile"
    with zipfile.ZipFile(path, "w", zipfile.ZIP_STORED) as z:
        def add(name, obj):
            z.writestr(zipfile.ZipInfo(name, date_time=STAMP), json.dumps(obj, ensure_ascii=False, indent=2))

        def folder(name):
            z.writestr(zipfile.ZipInfo(name + "/", date_time=STAMP), "")

        add("package.json", package)
        folder("Profiles")
        folder(root)
        add(f"{root}/manifest.json", manifest)
        folder(f"{root}/Profiles")
        for page, (name, keys, second) in zip(pages, p["pages"]):
            folder(f"{root}/Profiles/{page.upper()}")
            keys = json.loads(json.dumps(keys)) if keys else keys
            images = {}
            for a in (keys or {}).values():
                for st in a.get("States", []):
                    img = st.get("Image")
                    if img and not img.startswith("Images/"):   # Stream Deck's own naming: 26 x [A-Z0-9] + "Z"
                        ref = base64.b32encode(hashlib.sha1(img.encode()).digest()).decode()[:26] + "Z"
                        images[ref] = img
                        st["Image"] = f"Images/{ref}.png"
            if images:
                folder(f"{root}/Profiles/{page.upper()}/Images")
                for ref, img in sorted(images.items()):
                    z.writestr(zipfile.ZipInfo(f"{root}/Profiles/{page.upper()}/Images/{ref}.png", date_time=STAMP),
                               (IMGS / img).read_bytes())
            add(f"{root}/Profiles/{page.upper()}/manifest.json",
                {"Controllers": controllers(keys, second),
                 "Icon": "", "Name": name})
        folder(f"{root}/Profiles/{default.upper()}")
        add(f"{root}/Profiles/{default.upper()}/manifest.json", default_manifest)
    return path


if __name__ == "__main__":
    args = sys.argv[1:]
    if "--home" in args:   # local install only: Start key goes back to this profile UUID (repo file keeps it empty)
        i = args.index("--home")
        PROFILES[0]["pages"] = mk2_pages(args[i + 1].lower())
        del args[i:i + 2]
    target = Path(args[0] if args else ".")
    target.mkdir(parents=True, exist_ok=True)
    for p in PROFILES:
        print("written:", build(p, target))
