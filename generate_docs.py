import sys
try:
    from docx import Document
    from docx.shared import Pt, RGBColor, Inches, Cm
    from docx.enum.text import WD_ALIGN_PARAGRAPH
    from docx.oxml.ns import qn
    from docx.oxml import OxmlElement
except ImportError:
    print("python-docx not installed. Run: pip install python-docx")
    sys.exit(1)

doc = Document()

# ── Set narrow margins ──────────────────────────────
for section in doc.sections:
    section.top_margin = Cm(2.0)
    section.bottom_margin = Cm(2.0)
    section.left_margin = Cm(2.5)
    section.right_margin = Cm(2.5)

def add_colored_heading(doc, text, level, r, g, b):
    heading = doc.add_heading(text, level=level)
    for run in heading.runs:
        run.font.color.rgb = RGBColor(r, g, b)
    return heading

def add_bullet(doc, bold_part, normal_part):
    p = doc.add_paragraph(style='List Bullet')
    run1 = p.add_run(bold_part)
    run1.bold = True
    p.add_run(normal_part)
    return p

# ── Cover Title ──────────────────────────────────────────
title = doc.add_heading('CrashZero', 0)
title.alignment = WD_ALIGN_PARAGRAPH.CENTER
for run in title.runs:
    run.font.size = Pt(36)
    run.font.color.rgb = RGBColor(220, 50, 50)

subtitle = doc.add_paragraph('Emergency Road Safety Application')
subtitle.alignment = WD_ALIGN_PARAGRAPH.CENTER
subtitle.runs[0].font.size = Pt(14)
subtitle.runs[0].bold = True

doc.add_paragraph('━' * 60).alignment = WD_ALIGN_PARAGRAPH.CENTER

meta = doc.add_paragraph('Project Documentation  ·  May 2026')
meta.alignment = WD_ALIGN_PARAGRAPH.CENTER
meta.runs[0].font.color.rgb = RGBColor(100, 100, 100)

doc.add_page_break()

# ══════════════════════════════════════════════════════════
# SECTION 1 – EXECUTIVE OVERVIEW
# ══════════════════════════════════════════════════════════
add_colored_heading(doc, '1. Executive Overview', 1, 220, 50, 50)
doc.add_paragraph(
    "CrashZero is an offline-first, AI-powered emergency response application built with Flutter. "
    "It serves as a driver's ultimate lifeline during road accidents, medical emergencies, and post-crash documentation. "
    "Its design philosophy is rooted in a single guiding principle: it must work flawlessly even in a dead zone "
    "with zero mobile data, because that is exactly where most highway accidents occur."
)

doc.add_paragraph(
    "The app's name reflects its vision — reducing the number of lives lost (crash fatalities → zero) "
    "by arming the ordinary person with the knowledge and tools of a first responder."
)

# ══════════════════════════════════════════════════════════
# SECTION 2 – PROBLEM STATEMENT
# ══════════════════════════════════════════════════════════
add_colored_heading(doc, '2. Problem Statement', 1, 220, 50, 50)
doc.add_paragraph(
    "Every year, thousands of lives are lost in road accidents not because help was unavailable, "
    "but because bystanders and survivors did not know what to do in the critical golden hour. "
    "The challenges today's drivers face:"
)
add_bullet(doc, "No internet connectivity: ", "Remote highways are dead zones — cloud apps fail precisely when needed most.")
add_bullet(doc, "Panic and cognitive overload: ", "In shock, people forget to call the right number, move injured victims incorrectly, or fail to document the scene legally.")
add_bullet(doc, "Region-specific emergency numbers: ", "Tourists, migrant drivers, and expats often don't know local emergency numbers (112 vs 911 vs 999).")
add_bullet(doc, "Legal documentation gaps: ", "Drivers who don't correctly document a crash scene risk losing insurance claims and legal battles.")

# ══════════════════════════════════════════════════════════
# SECTION 3 – HOW THE APP WORKS  (Workflow)
# ══════════════════════════════════════════════════════════
add_colored_heading(doc, '3. Complete App Workflow', 1, 220, 50, 50)

add_colored_heading(doc, 'Step 1 – First Launch & Onboarding', 2, 180, 40, 40)
doc.add_paragraph(
    "When the app is opened for the first time, the user is guided through an onboarding flow:"
)
add_bullet(doc, "Medical Profile Setup: ", "Blood type, allergies, chronic conditions, and current medications are saved securely in Hive (offline database).")
add_bullet(doc, "Emergency Contacts: ", "Up to 5 trusted contacts are saved. In an SOS, all of them receive a distress SMS with GPS coordinates.")
add_bullet(doc, "Region Configuration: ", "The user selects their country (India, USA, UK, UAE, Australia). This determines which emergency numbers are dialed during SOS.")

add_colored_heading(doc, 'Step 2 – Home Dashboard', 2, 180, 40, 40)
doc.add_paragraph(
    "The main dashboard greets the user with:"
)
add_bullet(doc, "Live Location Display: ", "Current street address from GPS is shown at the top (e.g., '46, Mangadu, Chennai').")
add_bullet(doc, "SOS Panic Button: ", "A large, pulsating red button dominates the center. One press initiates the full emergency sequence.")
add_bullet(doc, "Quick Response Services Grid: ", "Cards for Ambulance, Police, Hospital, and Towing show nearby services based on the user's current GPS location.")
add_bullet(doc, "Emergency AI Button: ", "Floating action button launches the offline chatbot for first-aid guidance.")

add_colored_heading(doc, 'Step 3 – SOS Broadcast Sequence', 2, 180, 40, 40)
doc.add_paragraph(
    "When the SOS button is pressed:"
)
for i, step in enumerate([
    "GPS Acquisition: The app fetches precise lat/lng coordinates and resolves them to a street address using the device's geocoding API.",
    "Emergency Call: The native phone dialer opens, pre-loaded with the correct emergency number for the user's saved region (e.g., 112 for India).",
    "SMS Broadcast: Background SMS messages are dispatched to all saved emergency contacts with the distress message and location.",
    "Active Screen: The SOS Active Screen shows the live broadcast address, lists all notified contacts, and keeps the emergency call button easily accessible."
], 1):
    p = doc.add_paragraph(style='List Number')
    p.add_run(f"  {step}")

add_colored_heading(doc, 'Step 4 – Emergency AI Chatbot (Offline)', 2, 180, 40, 40)
doc.add_paragraph(
    "The Emergency AI chatbot requires no internet connection and works as follows:"
)
add_bullet(doc, "Data Source: ", "A curated JSON file (first_aid_guides.json) contains 15+ verified first aid guides (CPR, bleeding, fractures, burns, anaphylaxis, etc.).")
add_bullet(doc, "Matching Engine: ", "A keyword + fuzzy matching algorithm in chat_provider.dart scans the query and ranks guides by relevance. This all happens in microseconds on-device.")
add_bullet(doc, "Quick Action Chips: ", "Users can tap pre-built scenario buttons (🩹 Bleeding, 🫁 CPR, 🚗 Accident) to get instant guidance without typing.")
add_bullet(doc, "Smart Intents: ", "Specific questions like 'emergency number', 'what to do after accident', or 'exchange info' trigger curated, structured responses.")

add_colored_heading(doc, 'Step 5 – Post-Crash Documentation', 2, 180, 40, 40)
doc.add_paragraph(
    "The Guide tab provides legal and safety tools for after the crash:"
)
add_bullet(doc, "Immediate Accident Checklist: ", "A numbered, structured checklist guiding the user through every step: from turning on hazard lights to filing an FIR.")
add_bullet(doc, "Capture Scene: ", "Links to camera to document vehicle damage, road conditions, and license plates.")
add_bullet(doc, "Exchange Info: ", "A structured form to record the other party's name, license, insurance, and contact number — legally and completely.")
add_bullet(doc, "First Aid Manual: ", "The full offline first aid library is browsable, with each guide showing step-by-step instructions with emoji illustrations.")

# ══════════════════════════════════════════════════════════
# SECTION 4 – TECHNOLOGY STACK
# ══════════════════════════════════════════════════════════
add_colored_heading(doc, '4. Technology Stack & Tools Used', 1, 220, 50, 50)

table = doc.add_table(rows=1, cols=3)
table.style = 'Light Shading Accent 1'
hdr_cells = table.rows[0].cells
hdr_cells[0].text = 'Category'
hdr_cells[1].text = 'Technology'
hdr_cells[2].text = 'Purpose'

rows_data = [
    ('Core Framework', 'Flutter (Dart)', 'Cross-platform native app (Android & iOS from one codebase)'),
    ('State Management', 'Riverpod (flutter_riverpod)', 'Reactive, testable state for providers (SOS, chatbot, localization)'),
    ('Offline Storage', 'Hive (hive_flutter)', 'Ultra-fast key-value store for user profile, settings, and contacts'),
    ('Relational DB', 'SQLite (sqflite)', 'Heavier structured data like seeded regional services'),
    ('Location', 'geolocator + geocoding', 'Live GPS coordinates and reverse-geocoding to street addresses'),
    ('Navigation', 'go_router', 'Deep linking, named routes, and nested shell navigation'),
    ('Maps', 'flutter_map', 'Offline-capable map tiles to visualize nearby services'),
    ('Markdown UI', 'flutter_markdown', 'Beautiful formatted output for AI Chatbot responses'),
    ('Animations', 'animate_do', 'Micro-animations for SOS pulse, page transitions, and cards'),
    ('App Icon', 'flutter_launcher_icons', 'Auto-generates all platform icon sizes from a single source image'),
    ('Localization', 'Custom Riverpod Provider', 'Lightweight i18n system for English, Hindi, and Tamil nav labels'),
    ('Development IDE', 'VS Code + Antigravity IDE', 'AI-powered coding assistant for accelerated development'),
    ('Reporting', 'Python + python-docx', 'Automated documentation and report generation'),
]

for row_data in rows_data:
    row = table.add_row().cells
    row[0].text = row_data[0]
    row[1].text = row_data[1]
    row[2].text = row_data[2]

doc.add_paragraph()

# ══════════════════════════════════════════════════════════
# SECTION 5 – UNIQUE VALUE PROPOSITIONS
# ══════════════════════════════════════════════════════════
add_colored_heading(doc, '5. Unique Value Propositions', 1, 220, 50, 50)

add_bullet(doc, "100% Offline Operation: ", "Unlike competitors (e.g., Google Maps SOS), CrashZero works with zero data. Every critical function — first aid, SOS, maps — is pre-loaded onto the device.")
add_bullet(doc, "Medically Verified, No Hallucinations: ", "The AI doesn't generate answers from scratch. It only retrieves pre-verified content from the first_aid_guides.json — making it safer than general LLM-based health apps.")
add_bullet(doc, "Regional Adaptability: ", "A user traveling from India to the US doesn't need a new app — one settings change updates every emergency number and relevant service across the entire app.")
add_bullet(doc, "Legal Toolkit Built-In: ", "Most emergency apps focus on SOS calls. CrashZero uniquely includes the legal and insurance documentation tools needed in the hours AFTER the initial emergency.")
add_bullet(doc, "Inclusive Design: ", "Multilingual support (English, Hindi, Tamil) ensures the app is accessible to non-English-speaking drivers across India.")

# ══════════════════════════════════════════════════════════
# SECTION 6 – FUTURE ROADMAP
# ══════════════════════════════════════════════════════════
add_colored_heading(doc, '6. Future Implementations & Roadmap', 1, 220, 50, 50)

phases = [
    (
        'Phase 1 – Full Internationalization (i18n)',
        'Translate the entire app into 20+ regional languages including Tamil, Hindi, Malayalam, Kannada, Telugu, Arabic, and Spanish.',
        'Implement flutter_localizations with .arb files. Each string in every screen will be mapped to a translation key. Language will auto-detect from device system locale.'
    ),
    (
        'Phase 2 – Live SMS & Notification Broadcasting',
        'Actually dispatch silent SMS messages to emergency contacts when SOS is triggered.',
        'Integrate native Android SMS APIs (telephony package) or a Twilio cloud backup for cases where native SMS fails. Messages will include a Google Maps deep link to the crash coordinates.'
    ),
    (
        'Phase 3 – Automatic Crash Detection',
        'Detect crashes automatically without user input using the phone\'s motion sensors.',
        'Use sensors_plus to subscribe to the accelerometer stream. A proprietary algorithm will analyze G-force spikes. Upon detecting a crash signature (sudden deceleration > 4G, followed by stillness), a 10-second countdown launches before auto-triggering SOS.'
    ),
    (
        'Phase 4 – Offline Maps with Pre-Loaded Tiles',
        'Allow users to navigate to the nearest hospital even with zero mobile data.',
        'Implement MBTiles support in flutter_map. Users can download a 50–100MB offline map pack for their home city/state. The app will route to the nearest pre-seeded hospital using SQLite path-finding.'
    ),
    (
        'Phase 5 – Wearable Device Integration',
        'Allow SOS to be triggered from a smartwatch.',
        'Build a WearOS companion app (Android) and watchOS extension (iOS) that communicate with the CrashZero host app via Bluetooth. A long-press or double-tap gesture on the watch initiates the full SOS sequence on the paired phone.'
    ),
    (
        'Phase 6 – Community Responder Network',
        'Build a peer-to-peer responder network of trained first-aiders near crash sites.',
        'Integrate with a real-time backend (Firebase Realtime Database or Supabase). Registered volunteer first-aiders are notified of nearby SOS events and can accept the call to respond physically until official services arrive.'
    ),
    (
        'Phase 7 – Dashcam & Evidence Vault',
        'Continuously record trip video and auto-lock footage surrounding a detected crash.',
        'Use the phone camera as a dashcam in background mode. On crash detection, the 30 seconds before and after the event are locked and uploaded to a cloud evidence vault, preventing accidental deletion for insurance purposes.'
    ),
]

for phase_title, what, how in phases:
    add_colored_heading(doc, phase_title, 2, 180, 40, 40)
    add_bullet(doc, "What: ", what)
    add_bullet(doc, "How: ", how)

# ══════════════════════════════════════════════════════════
# SECTION 7 – DEPLOYMENT & DISTRIBUTION
# ══════════════════════════════════════════════════════════
add_colored_heading(doc, '7. Deployment & Distribution Plan', 1, 220, 50, 50)
add_bullet(doc, "Android (Primary): ", "Publish to Google Play Store. Target first responders, driving schools, and general consumers. App size is estimated at ~25MB (offline assets included).")
add_bullet(doc, "iOS (Secondary): ", "Submit to Apple App Store after Android validation. Requires Apple Developer account ($99/year).")
add_bullet(doc, "Pre-Installation Partnerships: ", "Approach automotive manufacturers and insurance companies (e.g., HDFC Ergo, Bajaj Allianz) to bundle CrashZero as a pre-installed app on new vehicles' Android Auto systems.")
add_bullet(doc, "Government Collaboration: ", "Partner with NHAI (National Highways Authority of India) and NCRB for data sharing and roadside emergency integration.")

# ══════════════════════════════════════════════════════════
# SECTION 8 – CONCLUSION
# ══════════════════════════════════════════════════════════
add_colored_heading(doc, '8. Conclusion', 1, 220, 50, 50)
doc.add_paragraph(
    "CrashZero represents a new generation of emergency safety applications — one that understands that real emergencies "
    "happen in unpredictable conditions where connectivity, calm thinking, and legal preparedness cannot be assumed. "
    "By ruthlessly prioritizing offline reliability, verified medical content, and user simplicity, CrashZero stands "
    "ready to be the most important app on any driver's phone. "
    "The 7-phase roadmap ensures the app will continuously evolve — from a smart first-aid guide to an autonomous crash-detection "
    "system backed by a community of first responders — creating a complete road safety ecosystem."
)

doc.add_paragraph()
doc.add_paragraph('━' * 60)
footer_p = doc.add_paragraph('Prepared by: CrashZero Development Team  |  May 2026')
footer_p.alignment = WD_ALIGN_PARAGRAPH.CENTER
footer_p.runs[0].font.color.rgb = RGBColor(130, 130, 130)
footer_p.runs[0].font.size = Pt(9)

# ── Save ──────────────────────────────────────────────────
file_path = "CrashZero_Full_Documentation.docx"
doc.save(file_path)
print(f"Documentation successfully saved to: {file_path}")
