from docx import Document
from docx.shared import Pt, RGBColor, Inches, Cm
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_ALIGN_VERTICAL
from docx.oxml.ns import qn
from docx.oxml import OxmlElement
import datetime

doc = Document()

# ── Page margins ──────────────────────────────────────────────────────────────
for section in doc.sections:
    section.top_margin    = Cm(2)
    section.bottom_margin = Cm(2)
    section.left_margin   = Cm(2.5)
    section.right_margin  = Cm(2.5)

# ── Helper utilities ──────────────────────────────────────────────────────────
RED   = RGBColor(0xCC, 0x00, 0x00)
DRED  = RGBColor(0x8B, 0x00, 0x00)
BLK   = RGBColor(0x1A, 0x1A, 0x1A)
GRY   = RGBColor(0x55, 0x55, 0x55)
GRN   = RGBColor(0x1B, 0x87, 0x3C)
ORG   = RGBColor(0xE6, 0x7E, 0x00)
BLU   = RGBColor(0x15, 0x56, 0xB4)
BGRED = RGBColor(0xFF, 0xEB, 0xEB)
BGGRY = RGBColor(0xF5, 0xF5, 0xF5)
BGGN  = RGBColor(0xE8, 0xF5, 0xE9)
BGOG  = RGBColor(0xFF, 0xF3, 0xE0)
BGLB  = RGBColor(0xE3, 0xF2, 0xFD)

def set_cell_bg(cell, rgb: RGBColor):
    tc   = cell._tc
    tcPr = tc.get_or_add_tcPr()
    shd  = OxmlElement('w:shd')
    shd.set(qn('w:val'),   'clear')
    shd.set(qn('w:color'), 'auto')
    shd.set(qn('w:fill'),  f'{rgb[0]:02X}{rgb[1]:02X}{rgb[2]:02X}')
    tcPr.append(shd)

def set_cell_border(cell, top=None, bottom=None, left=None, right=None):
    tc   = cell._tc
    tcPr = tc.get_or_add_tcPr()
    tcBorders = OxmlElement('w:tcBorders')
    for side, val in [('top', top), ('bottom', bottom), ('left', left), ('right', right)]:
        if val:
            el = OxmlElement(f'w:{side}')
            el.set(qn('w:val'),   val.get('val',   'single'))
            el.set(qn('w:sz'),    val.get('sz',    '6'))
            el.set(qn('w:space'), val.get('space', '0'))
            el.set(qn('w:color'), val.get('color', 'auto'))
            tcBorders.append(el)
    tcPr.append(tcBorders)

def h1(text, color=RED):
    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(18)
    p.paragraph_format.space_after  = Pt(6)
    r = p.add_run(text)
    r.font.size  = Pt(22)
    r.font.bold  = True
    r.font.color.rgb = color
    return p

def h2(text, color=DRED):
    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(14)
    p.paragraph_format.space_after  = Pt(4)
    r = p.add_run(text)
    r.font.size  = Pt(15)
    r.font.bold  = True
    r.font.color.rgb = color
    return p

def h3(text, color=BLK):
    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(10)
    p.paragraph_format.space_after  = Pt(2)
    r = p.add_run(text)
    r.font.size  = Pt(12)
    r.font.bold  = True
    r.font.color.rgb = color
    return p

def body(text, color=BLK, italic=False, size=10.5):
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(4)
    r = p.add_run(text)
    r.font.size   = Pt(size)
    r.font.color.rgb = color
    r.font.italic = italic
    return p

def bullet(text, color=BLK, marker="•"):
    p = doc.add_paragraph(style='List Bullet')
    p.paragraph_format.space_after  = Pt(2)
    p.paragraph_format.left_indent  = Inches(0.3)
    r = p.add_run(f"{marker}  {text}")
    r.font.size      = Pt(10.5)
    r.font.color.rgb = color
    return p

def divider():
    p   = doc.add_paragraph()
    pPr = p._p.get_or_add_pPr()
    pb  = OxmlElement('w:pBdr')
    bot = OxmlElement('w:bottom')
    bot.set(qn('w:val'),   'single')
    bot.set(qn('w:sz'),    '6')
    bot.set(qn('w:space'), '1')
    bot.set(qn('w:color'), 'CC0000')
    pb.append(bot)
    pPr.append(pb)
    p.paragraph_format.space_after = Pt(8)

def status_table(rows, headers=("Component", "Technology (Declared)", "Actual Implementation", "Status", "Verdict")):
    """Generic table with colored status cells."""
    col_widths = [Cm(3.5), Cm(4.0), Cm(5.5), Cm(2.0), Cm(3.5)]
    t = doc.add_table(rows=1 + len(rows), cols=len(headers))
    t.style = 'Table Grid'
    # header row
    hdr = t.rows[0]
    for i, h in enumerate(headers):
        cell = hdr.cells[i]
        cell.width = col_widths[i]
        set_cell_bg(cell, RGBColor(0x20, 0x20, 0x20))
        p = cell.paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        run = p.add_run(h)
        run.font.bold      = True
        run.font.size      = Pt(9)
        run.font.color.rgb = RGBColor(0xFF, 0xFF, 0xFF)
    # data rows
    color_map = {
        "✅ Correct":    (BGGN,  GRN),
        "⚠️ Warning":    (BGOG,  ORG),
        "🔴 Critical":   (BGRED, RED),
        "🔵 Note":       (BGLB,  BLU),
    }
    for ri, row_data in enumerate(rows):
        row = t.rows[ri + 1]
        bg = BGGRY if ri % 2 == 0 else RGBColor(0xFF, 0xFF, 0xFF)
        for ci, cell_text in enumerate(row_data):
            cell = row.cells[ci]
            cell.width = col_widths[ci]
            p = cell.paragraphs[0]
            p.alignment = WD_ALIGN_PARAGRAPH.LEFT
            if ci == len(headers) - 1:          # last col = status
                matched = None
                for k, v in color_map.items():
                    if k in cell_text:
                        matched = v
                        break
                if matched:
                    set_cell_bg(cell, matched[0])
                    run = p.add_run(cell_text)
                    run.font.size      = Pt(9)
                    run.font.bold      = True
                    run.font.color.rgb = matched[1]
                else:
                    set_cell_bg(cell, bg)
                    run = p.add_run(cell_text)
                    run.font.size = Pt(9)
            else:
                set_cell_bg(cell, bg)
                run = p.add_run(cell_text)
                run.font.size = Pt(9)
    doc.add_paragraph()
    return t

def simple_table(headers, rows, col_widths=None):
    n = len(headers)
    if col_widths is None:
        col_widths = [Cm(19 / n)] * n
    t = doc.add_table(rows=1 + len(rows), cols=n)
    t.style = 'Table Grid'
    hdr = t.rows[0]
    for i, h in enumerate(headers):
        cell = hdr.cells[i]
        set_cell_bg(cell, RGBColor(0xCC, 0x00, 0x00))
        p = cell.paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        r = p.add_run(h)
        r.font.bold = True; r.font.size = Pt(9); r.font.color.rgb = RGBColor(0xFF,0xFF,0xFF)
    for ri, row_data in enumerate(rows):
        row = t.rows[ri + 1]
        bg = BGGRY if ri % 2 == 0 else RGBColor(0xFF,0xFF,0xFF)
        for ci, txt in enumerate(row_data):
            cell = row.cells[ci]
            set_cell_bg(cell, bg)
            p = cell.paragraphs[0]
            r = p.add_run(txt)
            r.font.size = Pt(9)
    doc.add_paragraph()
    return t

# ══════════════════════════════════════════════════════════════════════════════
#  COVER PAGE
# ══════════════════════════════════════════════════════════════════════════════
cover = doc.add_paragraph()
cover.alignment = WD_ALIGN_PARAGRAPH.CENTER
cover.paragraph_format.space_before = Pt(60)
r = cover.add_run("CRASHZERO")
r.font.size = Pt(42); r.font.bold = True; r.font.color.rgb = RED

sub = doc.add_paragraph()
sub.alignment = WD_ALIGN_PARAGRAPH.CENTER
r2 = sub.add_run("Bystander SOS — Emergency Response App")
r2.font.size = Pt(16); r2.font.color.rgb = GRY; r2.font.italic = True

doc.add_paragraph()
date_p = doc.add_paragraph()
date_p.alignment = WD_ALIGN_PARAGRAPH.CENTER
r3 = date_p.add_run(f"Full Technical Review  |  {datetime.date.today().strftime('%d %B %Y')}")
r3.font.size = Pt(11); r3.font.color.rgb = BLK; r3.font.bold = True

doc.add_paragraph()
rating_p = doc.add_paragraph()
rating_p.alignment = WD_ALIGN_PARAGRAPH.CENTER
r4 = rating_p.add_run("Overall Rating:  7.4 / 10")
r4.font.size = Pt(18); r4.font.bold = True; r4.font.color.rgb = ORG

doc.add_page_break()

# ══════════════════════════════════════════════════════════════════════════════
#  SECTION 1 — EXECUTIVE SUMMARY
# ══════════════════════════════════════════════════════════════════════════════
h1("1.  EXECUTIVE SUMMARY")
divider()
body(
    "CrashZero (package name: road_sos) is a Flutter-based emergency response application "
    "designed to assist road accident victims. It targets Android and iOS platforms and "
    "focuses on offline-first functionality — a critical requirement for emergency scenarios "
    "where network connectivity may be unavailable.",
    size=10.5
)
body(
    "The application demonstrates a solid architectural foundation using feature-driven "
    "folder structure, Riverpod state management, and a dual-layer database strategy (Hive + "
    "SQLite). However, several technical mismatches exist between the declared tech stack "
    "(from the project presentation) and the actual implementation found in the codebase.",
    size=10.5
)

doc.add_paragraph()
h3("At-a-Glance Summary", BLU)
simple_table(
    ["Category", "Score", "Comment"],
    [
        ["Architecture",       "9 / 10", "Clean feature-driven structure, well separated concerns"],
        ["State Management",   "7 / 10", "Riverpod used, but declared flutter_bloc — mismatch"],
        ["AI Integration",     "8 / 10", "Gemini (not Claude) — functional, offline fallback works"],
        ["Database Design",    "8 / 10", "Dual-layer Hive + SQLite — good, but Drift not used"],
        ["SMS System",         "6 / 10", "Native channel — no Twilio/Fast2SMS actually integrated"],
        ["Maps & Offline",     "8 / 10", "flutter_map + FMTC — correct and well implemented"],
        ["Location Services",  "9 / 10", "Accurate, handles edge cases well"],
        ["Voice / TTS",        "9 / 10", "flutter_tts properly configured"],
        ["Security",           "5 / 10", "API key via env var — good, but no flutter_secure_storage"],
        ["Routing",            "8 / 10", "go_router well structured, all routes registered"],
        ["Code Quality",       "8 / 10", "Readable, documented, consistent style"],
        ["Test Coverage",      "2 / 10", "Test folder exists but no tests written"],
    ],
    [Cm(5), Cm(2.5), Cm(11)]
)

doc.add_page_break()

# ══════════════════════════════════════════════════════════════════════════════
#  SECTION 2 — PRESENTATION vs ACTUAL TECH STACK
# ══════════════════════════════════════════════════════════════════════════════
h1("2.  PRESENTATION vs ACTUAL TECH STACK")
divider()
body(
    "The PowerPoint slide deck (Bystander SOS) declares a specific tech stack. This section "
    "cross-references every declared technology against what is actually found in pubspec.yaml "
    "and the source code.",
    size=10.5
)

status_table(
    rows=[
        ("App Framework",     "Flutter & Dart",                    "Flutter & Dart",                    "pubspec.yaml L1",         "✅ Correct"),
        ("AI Chatbot",        "Anthropic Claude API (claude-3.5-haiku)", "google_generative_ai (Gemini 1.5 Flash)", "ai_service.dart L36",  "🔴 Critical"),
        ("State Management",  "flutter_bloc",                      "flutter_riverpod ^2.6.1",           "pubspec.yaml L14",        "🔴 Critical"),
        ("Local Database",    "Drift with SQLite",                  "sqflite + hive_flutter (no Drift)", "pubspec.yaml L23–24",     "⚠️ Warning"),
        ("Offline Maps",      "flutter_map + OpenStreetMap",        "flutter_map ^7.0.2 + FMTC ^10",    "pubspec.yaml L17,55",     "✅ Correct"),
        ("SMS Alerts",        "Twilio & Fast2SMS",                  "Native MethodChannel (no SDK)",     "sms_service.dart L9",     "🔴 Critical"),
        ("Location",          "geolocator & geocoding",             "geolocator ^13 + geocoding ^3",     "pubspec.yaml L19–20",     "✅ Correct"),
        ("Voice I/O",         "speech_to_text & flutter_tts",       "flutter_tts ^4.2.5 only",           "pubspec.yaml L57",        "⚠️ Warning"),
        ("Background Tasks",  "workmanager",                        "Not found in pubspec.yaml",         "pubspec.yaml (missing)",  "🔴 Critical"),
        ("Security",          "flutter_secure_storage",             "Not found in pubspec.yaml",         "pubspec.yaml (missing)",  "🔴 Critical"),
        ("Navigation",        "Not declared",                       "go_router ^14.8.1",                 "pubspec.yaml L50",        "🔵 Note"),
        ("Animations",        "Not declared",                       "animate_do ^3.3.4",                 "pubspec.yaml L35",        "🔵 Note"),
    ],
    headers=("Component", "Declared in Slides", "Actual in Code", "File / Line", "Verdict")
)

doc.add_page_break()

# ══════════════════════════════════════════════════════════════════════════════
#  SECTION 3 — CRITICAL ISSUES (MUST FIX)
# ══════════════════════════════════════════════════════════════════════════════
h1("3.  CRITICAL ISSUES  —  MUST FIX")
divider()

# 3.1
h2("3.1  Wrong AI Provider  (Gemini ≠ Claude)")
body("FILE:  lib/core/services/ai_service.dart  |  Lines 4, 35–38")
body(
    "The presentation declares 'Anthropic Claude API (claude-3.5-haiku)' but the actual "
    "implementation imports google_generative_ai and calls model 'gemini-1.5-flash'. "
    "Claude and Gemini are entirely different providers with different SDKs, pricing, "
    "safety policies, and model capabilities.",
    italic=True, color=GRY
)
h3("Evidence from code:", RED)
body("  import 'package:google_generative_ai/google_generative_ai.dart';   // Line 4")
body("  model: GenerativeModel(model: 'gemini-1.5-flash', ...);           // Line 35–38")
h3("Required Action:", DRED)
bullet("Update ALL presentation slides: change 'Claude API' → 'Gemini 1.5 Flash API'")
bullet("OR replace google_generative_ai with anthropic package and update ai_service.dart")
bullet("The model name 'claude-3.5-haiku' is also deprecated — use 'claude-3-haiku-20240307'")

divider()

# 3.2
h2("3.2  Wrong State Management  (flutter_bloc ≠ Riverpod)")
body("FILE:  pubspec.yaml Line 14  |  All provider files")
body(
    "The slide declares 'flutter_bloc' but pubspec.yaml uses 'flutter_riverpod ^2.6.1'. "
    "Riverpod and BLoC are completely different state management solutions. Every provider "
    "file uses StateNotifierProvider (Riverpod), not BLoC/Cubit patterns.",
    italic=True, color=GRY
)
h3("Required Action:", DRED)
bullet("Update the Tech Stack slide: 'flutter_bloc' → 'flutter_riverpod'")
bullet("This is the MOST VISIBLE mismatch — evaluators will immediately notice it")

divider()

# 3.3
h2("3.3  SMS — No Twilio or Fast2SMS SDK Integrated")
body("FILE:  lib/core/services/sms_service.dart  |  Lines 9, 49")
body(
    "The SMS service uses a raw Flutter MethodChannel 'com.roadsos.road_sos/sms' to call "
    "native Android/iOS platform code for sending SMS. There is no Twilio SDK, no Fast2SMS "
    "HTTP integration, and no http/dio call to any SMS API anywhere in the codebase.",
    italic=True, color=GRY
)
h3("Evidence from code:", RED)
body("  static const platform = MethodChannel('com.roadsos.road_sos/sms');")
body("  await platform.invokeMethod('sendBackgroundSms', {...});")
h3("Required Action:", DRED)
bullet("Option A: Update slides to say 'Native Android SMS (SmsManager API)'")
bullet("Option B: Actually integrate Twilio REST API using the existing dio package")
bullet("Fast2SMS requires a backend proxy — cannot be called directly from Flutter (API key exposure)")

divider()

# 3.4
h2("3.4  workmanager — Not Installed")
body("FILE:  pubspec.yaml  |  Entire file")
body(
    "The Tech Stack slide lists 'workmanager' for Background Tasks, but the package is "
    "completely absent from pubspec.yaml and from any import in the codebase. "
    "The SyncManager class uses a simple Stream/Timer approach instead.",
    italic=True, color=GRY
)
h3("Required Action:", DRED)
bullet("Option A: Add workmanager to pubspec.yaml and integrate it in SyncManager")
bullet("Option B: Update the slide to say 'StreamSubscription + connectivity_plus'")

divider()

# 3.5
h2("3.5  flutter_secure_storage — Not Installed")
body("FILE:  pubspec.yaml  |  Entire file")
body(
    "The Tech Stack slide declares 'flutter_secure_storage' for Security, but this package "
    "is not in pubspec.yaml. The API key is currently loaded via String.fromEnvironment(), "
    "which is compile-time injection — acceptable for demos but not production-grade.",
    italic=True, color=GRY
)
h3("Required Action:", DRED)
bullet("Add flutter_secure_storage to pubspec.yaml")
bullet("Store emergency contacts and user medical data using secure storage")
bullet("Update slide — or at minimum add the package so the claim is accurate")

doc.add_page_break()

# ══════════════════════════════════════════════════════════════════════════════
#  SECTION 4 — WARNINGS (SHOULD FIX)
# ══════════════════════════════════════════════════════════════════════════════
h1("4.  WARNINGS  —  SHOULD FIX")
divider()

h2("4.1  Drift Not Used — sqflite Used Instead")
body("FILE:  pubspec.yaml L23  |  lib/core/database/local_database.dart")
body(
    "The slide declares 'Drift with SQLite'. Drift is a type-safe ORM wrapper over SQLite. "
    "The actual code uses raw sqflite with hand-written SQL strings. Both are valid but "
    "the claim is inaccurate. The schema has 3 tables: emergency_services, sos_queue, bookmarks.",
    italic=True, color=GRY
)
bullet("Update slide: 'Drift with SQLite' → 'sqflite (raw SQLite)'")
bullet("OR migrate local_database.dart to use Drift — it would improve type safety")

divider()

h2("4.2  speech_to_text Package Missing")
body("FILE:  pubspec.yaml  |  Entire file")
body(
    "The slide lists 'Voice I/O: speech_to_text & flutter_tts'. flutter_tts is installed "
    "and working. However speech_to_text is NOT in pubspec.yaml — voice input is not "
    "implemented. Only TTS (output) exists.",
    italic=True, color=GRY
)
bullet("Add speech_to_text: ^6.6.2 to pubspec.yaml")
bullet("OR remove 'speech_to_text' from the slide and just say 'flutter_tts'")

divider()

h2("4.3  AI init() Called on Every SOS — Performance Issue")
body("FILE:  lib/features/sos/providers/sos_provider.dart  |  Lines 100–101")
body(
    "In _triggerSosAlert(), AiService.instance.init() is called every time SOS is triggered. "
    "This re-reads the decision_tree.json from assets on every SOS activation. "
    "In an emergency, adding unnecessary I/O latency is dangerous.",
    italic=True, color=GRY
)
bullet("Move AiService.instance.init() to main.dart during app startup")
bullet("Add a _isInitialized guard (similar to VoiceService._isInitialized) in AiService")

divider()

h2("4.4  Hardcoded Generic SOS Query")
body("FILE:  lib/features/sos/providers/sos_provider.dart  |  Line 101")
body(
    "The AI guidance is always fetched with the fixed query: 'car crash severe injury bleeding'. "
    "This ignores the actual type of emergency the user is experiencing. An SOS could be for "
    "a heart attack, fire, or drowning — the guidance would be irrelevant.",
    italic=True, color=GRY
)
bullet("Add an emergency_type field to SosState")
bullet("Let the user or the app context determine the emergency type before querying AI")
bullet("Use the query: 'emergency: [type]' or default to 'road accident emergency first aid'")

divider()

h2("4.5  SOS Countdown — Navigation Race Condition")
body("FILE:  lib/features/home/home_screen.dart  |  Lines 30–38")
body(
    "The SOS navigation uses addPostFrameCallback inside build() to navigate. "
    "This can trigger multiple navigation calls if the widget rebuilds rapidly (e.g. during "
    "countdown state changes), potentially pushing duplicate routes onto the stack.",
    italic=True, color=GRY
)
bullet("Use ref.listen() instead of build-time navigation")
bullet("Add a _hasNavigated flag to prevent duplicate navigation")

divider()

h2("4.6  Empty Messages Show CircularProgressIndicator Indefinitely")
body("FILE:  lib/features/chatbot/chat_screen.dart  |  Lines 107–110")
body(
    "When chatState.messages is empty, a CircularProgressIndicator spins forever. "
    "If the welcome message fails to load (provider error), the user sees an infinite "
    "loading spinner with no explanation.",
    italic=True, color=GRY
)
bullet("Add an error state to chatProvider")
bullet("Show a friendly 'Start a conversation' empty-state widget instead of a spinner")

divider()

h2("4.7  Sync Manager Uses Simulated Delay — Not Real Upload")
body("FILE:  lib/core/database/sync_manager.dart  |  Lines 40–43")
body(
    "The syncPendingData() method simulates a network upload with Future.delayed(500ms). "
    "No actual Firebase, REST API, or backend call is made. The comment says "
    "'In a full implementation, upload to Firebase Firestore here' — this is placeholder code.",
    italic=True, color=GRY
)
bullet("Implement real Firebase Firestore upload or REST API sync")
bullet("OR clearly document this as a demo/stub in the presentation")

doc.add_page_break()

# ══════════════════════════════════════════════════════════════════════════════
#  SECTION 5 — NOTES & OBSERVATIONS
# ══════════════════════════════════════════════════════════════════════════════
h1("5.  NOTES & POSITIVE OBSERVATIONS")
divider()

h2("5.1  What's Working Well ✅", GRN)
simple_table(
    ["Feature", "Detail", "Files"],
    [
        ["Feature Architecture",   "Clean feature-driven folders: sos/, chatbot/, guide/, home/, etc.",          "lib/features/"],
        ["Riverpod State",         "Proper StateNotifierProvider + copyWith pattern throughout",                   "All providers/"],
        ["Offline Tile Cache",     "FMTCObjectBoxBackend initialized + store created at startup",                  "main.dart L26–27"],
        ["Location Service",       "Handles permission, stream, reverse geocoding, distance calc",                 "location_service.dart"],
        ["Voice TTS",              "Proper iOS audio category config with Bluetooth support",                      "voice_service.dart L20–27"],
        ["Connectivity Check",     "Stream-based real-time monitoring with connectivity_plus",                     "connectivity_service.dart"],
        ["Offline Banner",         "OfflineBanner widget shown on home screen dynamically",                        "home_screen.dart L46"],
        ["Emergency Contacts",     "SMS sent per-contact with number sanitization",                                "sms_service.dart L39–43"],
        ["AI Fallback Chain",      "Gemini → Decision Tree (JSON) → hardcoded fallback",                          "ai_service.dart L33–79"],
        ["Quick Chat Chips",       "10 emergency scenario chips for instant AI queries",                           "chat_screen.dart L20–31"],
        ["Country-aware Dialing",  "Emergency number resolves by country code from Hive settings",                "sos_active_screen.dart L178"],
        ["Route Guards",           "Splash → Onboarding → Profile Setup → Home flow via go_router",               "app_router.dart"],
        ["Database Seeding",       "SQLite seeded from assets JSON on first launch",                               "main.dart L20–23"],
        ["Bookmark System",        "Add/remove/list bookmarks with SQLite + profile provider",                     "local_database.dart L137–174"],
    ],
    [Cm(4), Cm(9), Cm(5.5)]
)

divider()

h2("5.2  Slide-Specific Review Findings", BLU)
simple_table(
    ["Slide", "Content", "Status", "Fix Required"],
    [
        ["Slide 5 — Tech Stack",    "State: flutter_bloc",             "🔴 Wrong",   "Change to flutter_riverpod"],
        ["Slide 5 — Tech Stack",    "AI: Claude API haiku",             "🔴 Wrong",   "Change to Gemini 1.5 Flash"],
        ["Slide 5 — Tech Stack",    "SMS: Twilio & Fast2SMS",          "🔴 Wrong",   "Change to Native SmsManager"],
        ["Slide 5 — Tech Stack",    "Background: workmanager",         "🔴 Wrong",   "Remove or add the package"],
        ["Slide 5 — Tech Stack",    "Security: flutter_secure_storage","🔴 Wrong",   "Add the package or remove claim"],
        ["Slide 5 — Tech Stack",    "DB: Drift with SQLite",           "⚠️ Partial", "Change to sqflite"],
        ["Slide 5 — Tech Stack",    "Voice: speech_to_text & TTS",     "⚠️ Partial", "Remove speech_to_text claim"],
        ["Slide 5 — Tech Stack",    "geocnding (typo)",                 "⚠️ Typo",    "Fix to 'geocoding'"],
        ["Slide 4 — Key Features",  "AI Route Assistant uses Claude",   "🔴 Wrong",   "Claude cannot do routing"],
        ["Slide 4 — Key Features",  "Google Maps link in SMS",         "⚠️ Offline", "Use coordinates or OSM link"],
        ["Slide 3 — Dual AI",       "Claude API online",                "🔴 Wrong",   "Change to Gemini API"],
        ["Slide 3 — Dual AI",       "Pre-cached AI responses offline", "✅ Correct", "—"],
        ["Slide 3 — Dual AI",       "Decision tree fallback",          "✅ Correct", "—"],
        ["Slide 3 — Dual AI",       "Voice reads every instruction",   "✅ Correct", "—"],
    ],
    [Cm(3.5), Cm(5), Cm(2.5), Cm(7.5)]
)

doc.add_page_break()

# ══════════════════════════════════════════════════════════════════════════════
#  SECTION 6 — ARCHITECTURE DEEP DIVE
# ══════════════════════════════════════════════════════════════════════════════
h1("6.  ARCHITECTURE DEEP DIVE")
divider()

h2("6.1  Folder Structure")
body("The project follows a clean feature-driven architecture pattern:", size=10.5)
simple_table(
    ["Path", "Purpose", "Quality"],
    [
        ["lib/main.dart",               "App entry, initializes Hive + SQLite + FMTC + SyncManager",  "✅ Good"],
        ["lib/app.dart",                "Root widget, ProviderScope wrapper",                           "✅ Good"],
        ["lib/app_shell.dart",          "Bottom nav shell (Home/Search/Guide/Profile tabs)",            "✅ Good"],
        ["lib/core/router/",            "go_router config with all 15+ named routes",                  "✅ Good"],
        ["lib/core/services/",          "7 singleton services: AI, SMS, Location, Voice, Call, etc",   "✅ Good"],
        ["lib/core/database/",          "Hive boxes + SQLite + SyncManager",                           "✅ Good"],
        ["lib/core/theme/",             "App colors, text styles, dimensions — design tokens",         "✅ Good"],
        ["lib/core/widgets/",           "Reusable: PulseButton, EmergencyCard, OfflineBanner",         "✅ Good"],
        ["lib/features/sos/",           "SOS countdown + active screens + provider + model",            "✅ Good"],
        ["lib/features/chatbot/",       "AI chat screen + provider + message model",                   "✅ Good"],
        ["lib/features/guide/",         "5 guide screens: checklist, first aid, exchange info, etc",   "✅ Good"],
        ["lib/features/home/",          "Home screen with SOS button, quick actions, bookmarks",       "✅ Good"],
        ["lib/data/repositories/",      "4 repos: SosRepository, ServiceRepository, Guide, User",      "✅ Good"],
        ["lib/data/datasources/",       "Local datasource — seeds SQLite from JSON assets",            "✅ Good"],
        ["assets/data/",                "decision_tree.json + seeded emergency services JSON",         "✅ Good"],
    ],
    [Cm(4.5), Cm(9.5), Cm(2.5)]
)

divider()

h2("6.2  Database Architecture")
body(
    "The app uses a dual-database approach. Hive handles fast key-value storage for user "
    "preferences, while SQLite manages relational emergency service data.",
    size=10.5
)
simple_table(
    ["Database", "Package", "Purpose", "Tables / Boxes"],
    [
        ["Hive",   "hive_flutter",  "User settings, contacts, medical info, onboarding flags", "userBox, medicalBox, contactsBox, settingsBox, onboardingBox, syncBox"],
        ["SQLite", "sqflite",       "Emergency services, bookmarks, SOS alert queue",           "emergency_services, sos_queue, bookmarks"],
    ],
    [Cm(2), Cm(3), Cm(6), Cm(7.5)]
)

divider()

h2("6.3  State Management Pattern")
body(
    "All state is managed using Riverpod StateNotifierProvider. Each feature has its own "
    "StateNotifier subclass with a matching State data class using copyWith.",
    size=10.5
)
simple_table(
    ["Provider",          "Notifier",       "State",         "Key State Fields"],
    [
        ["sosProvider",     "SosNotifier",    "SosState",      "status, countdown, currentAlert, aiGuidance"],
        ["homeProvider",    "HomeNotifier",   "HomeState",     "position, address, isOnline, nearbyServices"],
        ["chatProvider",    "ChatNotifier",   "ChatState",     "messages, isLoading"],
        ["profileProvider", "ProfileNotifier","ProfileState",  "user, contacts, bookmarkedServices"],
    ],
    [Cm(3.5), Cm(3.5), Cm(3.5), Cm(8)]
)

doc.add_page_break()

# ══════════════════════════════════════════════════════════════════════════════
#  SECTION 7 — SECURITY REVIEW
# ══════════════════════════════════════════════════════════════════════════════
h1("7.  SECURITY REVIEW")
divider()

simple_table(
    ["Item", "Finding", "Risk", "Recommendation"],
    [
        ["Gemini API Key",       "Loaded via String.fromEnvironment — compile-time dart-define",          "Medium",    "Use --dart-define-from-file for CI/CD, add obfuscation"],
        ["SMS MethodChannel",    "No authentication on native channel calls",                              "Low",       "Add caller verification in native Android/iOS code"],
        ["Hive Storage",         "Standard Hive box — NOT encrypted",                                     "High",      "Use hive_flutter with HiveAesCipher for medical data"],
        ["SQLite Database",      "Plain sqflite — no encryption",                                         "Medium",    "Use sqlcipher_flutter_libs for encrypted SQLite"],
        ["Emergency Contacts",   "Stored in plain Hive box",                                              "High",      "Migrate to flutter_secure_storage or encrypted Hive"],
        ["Medical Info",         "Stored in plain Hive box (hiveMedicalBox)",                             "High",      "Use encrypted storage — this is sensitive health data"],
        ["Location Data",        "Only kept in memory / sos_queue SQLite table",                          "Low",       "Clear sos_queue after sync — implement data retention policy"],
        ["Network Calls",        "dio used with no SSL pinning",                                           "Medium",    "Add certificate pinning for production builds"],
    ],
    [Cm(3.5), Cm(5.5), Cm(2), Cm(7.5)]
)

doc.add_page_break()

# ══════════════════════════════════════════════════════════════════════════════
#  SECTION 8 — DEPENDENCY AUDIT
# ══════════════════════════════════════════════════════════════════════════════
h1("8.  DEPENDENCY AUDIT  (pubspec.yaml)")
divider()

simple_table(
    ["Package", "Version", "Purpose", "Status"],
    [
        ["flutter_riverpod",          "^2.6.1",  "State management",              "✅ Used correctly"],
        ["flutter_map",               "^7.0.2",  "Map rendering",                 "✅ Used correctly"],
        ["flutter_map_tile_caching",  "^10.0.0", "Offline tile download",         "✅ Used in main.dart"],
        ["latlong2",                  "^0.9.1",  "Coordinate handling for maps",  "✅ Used with flutter_map"],
        ["geolocator",                "^13.0.2", "GPS location",                  "✅ Used correctly"],
        ["geocoding",                 "^3.0.0",  "Reverse geocoding",             "✅ Used correctly"],
        ["sqflite",                   "^2.4.2",  "Local SQLite DB",               "✅ Used correctly"],
        ["hive_flutter",              "^1.1.0",  "Key-value store",               "✅ Used correctly"],
        ["path_provider",             "^2.1.5",  "File paths",                    "✅ Required by sqflite/hive"],
        ["dio",                       "^5.7.0",  "HTTP networking",               "⚠️ Imported but limited use"],
        ["connectivity_plus",         "^6.1.4",  "Network status",                "✅ Used correctly"],
        ["google_generative_ai",      "^0.4.7",  "Gemini AI",                     "✅ Used — but declared as Claude"],
        ["flutter_tts",               "^4.2.5",  "Text-to-speech",                "✅ Used correctly"],
        ["go_router",                 "^14.8.1", "Navigation",                    "✅ Used correctly"],
        ["permission_handler",        "^12.0.2", "Runtime permissions",           "✅ Used in SMS/location"],
        ["flutter_markdown",          "^0.7.3",  "Render AI markdown responses",  "✅ Used in chat_screen"],
        ["google_fonts",              "^6.2.1",  "Typography",                    "✅ Used in theme"],
        ["animate_do",                "^3.3.4",  "Animations",                    "✅ Used in SOS screen"],
        ["shimmer",                   "^3.0.0",  "Loading skeletons",             "⚠️ Imported, not visible in reviewed screens"],
        ["cached_network_image",      "^3.4.1",  "Image caching",                 "⚠️ May not be needed for offline-first app"],
        ["image_picker",              "^1.1.2",  "Photo capture",                 "✅ Used in document_scene_screen"],
        ["share_plus",                "^10.1.4", "Share content",                 "⚠️ Usage not verified"],
        ["uuid",                      "^4.5.1",  "ID generation",                 "✅ Used for alert IDs"],
        ["intl",                      "^0.20.2", "Date/time formatting",          "✅ Standard utility"],
        ["flutter_phosphor_icons",    "^0.0.1+6","Phosphor icon set",             "⚠️ Very old version — check compatibility"],
        ["flutter_staggered_animations","^1.1.1","Staggered list animations",     "⚠️ Usage not verified in core screens"],
    ],
    [Cm(5), Cm(2), Cm(5), Cm(6.5)]
)

doc.add_page_break()

# ══════════════════════════════════════════════════════════════════════════════
#  SECTION 9 — FEATURE-BY-FEATURE CODE REVIEW
# ══════════════════════════════════════════════════════════════════════════════
h1("9.  FEATURE-BY-FEATURE CODE REVIEW")
divider()

h2("9.1  SOS Trigger System")
body("Files: sos_provider.dart, sos_countdown_screen.dart, sos_active_screen.dart")
simple_table(
    ["Aspect", "Finding", "Status"],
    [
        ["Countdown Timer",    "10-second countdown with Timer.periodic — correct",                       "✅ Good"],
        ["Cancel SOS",         "cancelSosCountdown() stops timer and resets state",                       "✅ Good"],
        ["Location Fetch",     "getCurrentLocation() with 10s timeout — handles null",                   "✅ Good"],
        ["AI Guidance",        "Called after SOS triggers — but with hardcoded query",                    "⚠️ Improve"],
        ["AI init on SOS",     "init() called every SOS — should be once at app start",                  "⚠️ Fix"],
        ["Emergency Call",     "Country-aware emergency number from Hive settings",                       "✅ Good"],
        ["End SOS Dialog",     "Confirmation dialog before ending — prevents accidental cancel",          "✅ Good"],
        ["Status Navigation",  "Build-time addPostFrameCallback navigation — race condition risk",        "⚠️ Fix"],
        ["Contact Notification","Shows contacted list with check icons — good UX",                        "✅ Good"],
        ["Pulse Animation",    "Pulsating SOS ACTIVE banner using animate_do.Pulse",                     "✅ Good"],
    ],
    [Cm(4), Cm(10), Cm(3.5)]
)

divider()

h2("9.2  AI Chatbot System")
body("Files: chat_screen.dart, ai_service.dart, chatbot/providers/")
simple_table(
    ["Aspect", "Finding", "Status"],
    [
        ["AI Provider",          "Uses Gemini 1.5 Flash — NOT Claude as declared",                       "🔴 Fix slide"],
        ["Offline Fallback",     "JSON decision tree loaded from assets — correct architecture",          "✅ Good"],
        ["TTS Integration",      "Every AI response is spoken aloud via VoiceService",                   "✅ Good"],
        ["Quick Chips",          "10 emergency scenario chips shown after welcome message",               "✅ Good"],
        ["Markdown Rendering",   "AI responses rendered as Markdown with custom styles",                  "✅ Good"],
        ["Auto Scroll",          "ref.listen() used to scroll on new messages — correct",                "✅ Good"],
        ["Loading Indicator",    "Typing indicator shown while AI processes",                            "✅ Good"],
        ["Empty State",          "Shows spinner when messages is empty — no error handling",             "⚠️ Fix"],
        ["API Key Safety",       "Key via String.fromEnvironment — acceptable for demo",                  "⚠️ Note"],
        ["Pre-cache Fallback",   "Decision tree covers: bleeding, CPR, fracture, shock, burns, etc",    "✅ Good"],
    ],
    [Cm(4), Cm(10), Cm(3.5)]
)

divider()

h2("9.3  Offline Maps System")
body("Files: main.dart, search/map_view_screen.dart")
simple_table(
    ["Aspect", "Finding", "Status"],
    [
        ["Map Package",       "flutter_map ^7.0.2 — latest major version",                              "✅ Good"],
        ["Tile Caching",      "FMTCObjectBoxBackend + FMTCStore('offlineMapStore') initialized",        "✅ Good"],
        ["OpenStreetMap",     "OSM tile server used — license compliant for open-source",               "✅ Good"],
        ["Offline Store",     "Store created at startup — tiles cached as user browses",                "✅ Good"],
        ["Pre-download",      "No evidence of region pre-download (20km) as claimed in slides",         "⚠️ Note"],
        ["Service Markers",   "Emergency services plotted from local SQLite — works offline",           "✅ Good"],
        ["Distance Rings",    "Needs verification in map_view_screen.dart",                             "🔵 N/A"],
    ],
    [Cm(4), Cm(10), Cm(3.5)]
)

divider()

h2("9.4  Location & Navigation System")
body("Files: location_service.dart, app_router.dart")
simple_table(
    ["Aspect", "Finding", "Status"],
    [
        ["Permission Flow",   "Checks enabled → denied → deniedForever — complete",                     "✅ Good"],
        ["High Accuracy",     "LocationAccuracy.high with 10s timeout for SOS",                         "✅ Good"],
        ["Live Tracking",     "getPositionStream with bestForNavigation + 5m filter",                   "✅ Good"],
        ["Reverse Geocoding", "placemarkFromCoordinates with graceful fallback",                        "✅ Good"],
        ["Distance Calc",     "Geolocator.distanceBetween — correct Haversine-based method",            "✅ Good"],
        ["Default Coords",    "Falls back to IIT Madras (12.9915, 80.2336) if no GPS",                 "⚠️ Note — India-specific"],
        ["Stream Disposal",   "_positionSubscription?.cancel() — no memory leak",                       "✅ Good"],
    ],
    [Cm(4), Cm(10), Cm(3.5)]
)

doc.add_page_break()

# ══════════════════════════════════════════════════════════════════════════════
#  SECTION 10 — PRIORITISED FIX PLAN
# ══════════════════════════════════════════════════════════════════════════════
h1("10.  PRIORITISED FIX PLAN")
divider()
body("Below is a prioritized list of all required changes, sorted by impact and effort.", size=10.5)

simple_table(
    ["Priority", "Fix", "Effort", "Impact"],
    [
        ["P1 — CRITICAL", "Update slides: flutter_bloc → flutter_riverpod",                   "5 min",   "Prevents evaluator confusion"],
        ["P1 — CRITICAL", "Update slides: Claude API → Gemini 1.5 Flash API",                 "5 min",   "Aligns with actual code"],
        ["P1 — CRITICAL", "Update slides: Twilio/Fast2SMS → Native SMS (Android SmsManager)","5 min",   "Prevents false claims"],
        ["P1 — CRITICAL", "Update slides: workmanager → connectivity_plus + StreamSub",       "5 min",   "Removes absent package claim"],
        ["P1 — CRITICAL", "Update slides: Drift → sqflite",                                   "5 min",   "Accurate DB description"],
        ["P1 — CRITICAL", "Fix typo: 'geocnding' → 'geocoding'",                              "1 min",   "Basic professionalism"],
        ["P2 — HIGH",     "Move AiService.init() to main.dart",                               "10 min",  "Removes per-SOS I/O overhead"],
        ["P2 — HIGH",     "Replace hardcoded SOS query with dynamic emergency type",           "30 min",  "Relevant AI guidance"],
        ["P2 — HIGH",     "Add flutter_secure_storage for contacts + medical data",           "1 hour",  "Security compliance"],
        ["P2 — HIGH",     "Fix home_screen navigation race condition (use ref.listen)",        "20 min",  "Stability fix"],
        ["P3 — MEDIUM",   "Fix chat empty state (replace spinner with empty-state widget)",   "15 min",  "UX improvement"],
        ["P3 — MEDIUM",   "Add speech_to_text or remove from slide",                          "30 min",  "Accuracy"],
        ["P3 — MEDIUM",   "Implement real Firebase sync in SyncManager",                      "2 hours", "Production readiness"],
        ["P4 — LOW",      "Encrypt Hive boxes with HiveAesCipher",                            "2 hours", "Security hardening"],
        ["P4 — LOW",      "Add unit tests for SosProvider, AiService, LocationService",       "4 hours", "Test coverage"],
        ["P4 — LOW",      "Update flutter_phosphor_icons to latest version",                  "15 min",  "Compatibility"],
    ],
    [Cm(3), Cm(8.5), Cm(2), Cm(5)]
)

doc.add_page_break()

# ══════════════════════════════════════════════════════════════════════════════
#  SECTION 11 — FINAL VERDICT
# ══════════════════════════════════════════════════════════════════════════════
h1("11.  FINAL VERDICT")
divider()

h2("Overall Score:  7.4 / 10", ORG)
body(
    "CrashZero demonstrates a solid, well-structured Flutter application with good offline-first "
    "thinking, clean architecture, and real emergency use-case features. The core SOS flow, "
    "AI chatbot, offline maps, and location system all work correctly.",
    size=10.5
)
body(
    "The PRIMARY concern is the disconnect between the presentation slides and the actual code. "
    "Five major tech stack claims are factually wrong. An evaluator who opens pubspec.yaml "
    "or reads the AI service will immediately spot these mismatches.",
    size=10.5, color=RED
)

doc.add_paragraph()
h3("Summary of Critical Changes Required:", DRED)
bullet("1.  Slide 5: flutter_bloc → flutter_riverpod")
bullet("2.  Slide 5: Claude API → Gemini 1.5 Flash API")
bullet("3.  Slide 5: Twilio & Fast2SMS → Native Android SMS")
bullet("4.  Slide 5: workmanager → not used (remove or implement)")
bullet("5.  Slide 5: flutter_secure_storage → not used (add or remove)")
bullet("6.  Slide 5: Drift with SQLite → sqflite (raw)")
bullet("7.  Slide 5: geocnding → geocoding (typo fix)")
bullet("8.  Slide 4: AI Route Assistant uses Claude → routing engine needed")
bullet("9.  Code: Move AiService.init() to app startup")
bullet("10. Code: Replace hardcoded SOS query with dynamic emergency type")

doc.add_paragraph()
h3("Strengths:", GRN)
bullet("Well-structured, scalable feature-driven architecture")
bullet("Proper offline-first database strategy")
bullet("Excellent location service with full edge case handling")
bullet("Working AI fallback chain: Gemini → Decision Tree → Default")
bullet("Good TTS integration with iOS Bluetooth audio routing")
bullet("Clean Riverpod state management with immutable state pattern")
bullet("Comprehensive routing with go_router for 15+ screens")
bullet("Country-aware emergency calling")
bullet("Graceful offline/online sync detection")

divider()
body(
    f"Review completed on {datetime.date.today().strftime('%d %B %Y')}  |  "
    "CrashZero v1.0.0+1  |  Flutter SDK ^3.7.0",
    color=GRY, italic=True
)

# ── Save ──────────────────────────────────────────────────────────────────────
out = r"d:\Project - CrashZero\CrashZero_Full_Technical_Review.docx"
doc.save(out)
print(f"Saved: {out}")
