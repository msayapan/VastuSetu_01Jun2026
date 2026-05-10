#!/usr/bin/env python3
"""
Build the VastuSetu Setup & Operations Runbook (.docx).

Produces a comprehensive Word document covering:
  * Code & repository
  * CI/CD pipeline + GitHub Actions OIDC
  * AWS infrastructure (VPC, Aurora, Redis, Kafka, OpenSearch, S3, ECR, ECS)
  * Per-gateway ECS deployment + ALB + Target Groups
  * Domain & TLS (Route 53 + ACM) for vastusetu.in
  * Android build & Google Play Console
  * iOS build & App Store Connect
  * Razorpay payment integration (web + Android + iOS)
  * Operations runbook + cost estimate

Run:
    python3 _build_runbook.py
Output:
    VastuSetu_Setup_Operations_Runbook.docx
"""

from docx import Document
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_BREAK
from docx.enum.style import WD_STYLE_TYPE
from docx.shared import Pt, Inches, RGBColor, Cm
from docx.oxml.ns import qn
from docx.oxml import OxmlElement
import os

OUTPUT = os.path.join(os.path.dirname(__file__), "VastuSetu_Setup_Operations_Runbook.docx")

# ────────── Brand colors ──────────
BRAND = RGBColor(0xD2, 0x69, 0x1E)     # warm orange-brown
ACCENT = RGBColor(0xC0, 0x8B, 0x10)    # gold-ish (accessible on white)
INK = RGBColor(0x36, 0x36, 0x36)        # charcoal "Setu"
MUTED = RGBColor(0x6B, 0x6B, 0x6B)
CODE_BG = "F2EDE5"                       # warm off-white for code
NOTE_BG = "FBF1E8"                       # subtle brand tint
WARN_BG = "FFF4E5"                       # amber tint

# ────────── Document setup ──────────
doc = Document()

# Default font + spacing
style = doc.styles["Normal"]
style.font.name = "Calibri"
style.font.size = Pt(11)
style.font.color.rgb = INK

# Heading styles
for level, size, color in [
    ("Heading 1", 22, BRAND),
    ("Heading 2", 16, BRAND),
    ("Heading 3", 13, INK),
    ("Heading 4", 11, ACCENT),
]:
    h = doc.styles[level]
    h.font.name = "Calibri"
    h.font.size = Pt(size)
    h.font.bold = True
    h.font.color.rgb = color

# Page margins (US Letter, 1" margins)
for section in doc.sections:
    section.top_margin = Inches(1)
    section.bottom_margin = Inches(1)
    section.left_margin = Inches(1)
    section.right_margin = Inches(1)

# ────────── Footer with page numbers ──────────
def add_footer():
    footer = doc.sections[0].footer
    p = footer.paragraphs[0]
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = p.add_run()
    run.font.size = Pt(9)
    run.font.color.rgb = MUTED
    fldChar1 = OxmlElement("w:fldChar")
    fldChar1.set(qn("w:fldCharType"), "begin")
    instrText = OxmlElement("w:instrText")
    instrText.text = "PAGE"
    fldChar2 = OxmlElement("w:fldChar")
    fldChar2.set(qn("w:fldCharType"), "end")
    run._r.append(fldChar1)
    run._r.append(instrText)
    run._r.append(fldChar2)
    run2 = p.add_run("  •  VastuSetu Setup & Operations Runbook  •  Confidential")
    run2.font.size = Pt(9)
    run2.font.color.rgb = MUTED

# ────────── Helpers ──────────
def H1(text):
    p = doc.add_paragraph(text, style="Heading 1")
    return p

def H2(text):
    return doc.add_paragraph(text, style="Heading 2")

def H3(text):
    return doc.add_paragraph(text, style="Heading 3")

def H4(text):
    return doc.add_paragraph(text, style="Heading 4")

def P(text="", bold=False, italic=False, color=None):
    p = doc.add_paragraph()
    r = p.add_run(text)
    r.bold = bold
    r.italic = italic
    if color:
        r.font.color.rgb = color
    return p

def page_break():
    doc.add_page_break()

def bullet(text):
    p = doc.add_paragraph(text, style="List Bullet")
    return p

def numbered(text):
    p = doc.add_paragraph(text, style="List Number")
    return p

def code_block(text, lang=""):
    """Render a code block with monospace font and shaded background."""
    p = doc.add_paragraph()
    p.paragraph_format.left_indent = Inches(0.2)
    p.paragraph_format.right_indent = Inches(0.2)
    p.paragraph_format.space_before = Pt(6)
    p.paragraph_format.space_after = Pt(6)
    if lang:
        lang_run = p.add_run(f"[{lang}]\n")
        lang_run.font.name = "Consolas"
        lang_run.font.size = Pt(8)
        lang_run.font.color.rgb = MUTED
    run = p.add_run(text)
    run.font.name = "Consolas"
    run.font.size = Pt(9)
    run.font.color.rgb = INK
    # Apply shading to paragraph
    pPr = p._p.get_or_add_pPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"), "clear")
    shd.set(qn("w:color"), "auto")
    shd.set(qn("w:fill"), CODE_BG)
    pPr.append(shd)
    return p

def callout(label, text, fill=NOTE_BG, label_color=BRAND):
    """Render a labeled note box (NOTE / WARNING / TIP)."""
    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(8)
    p.paragraph_format.space_after = Pt(8)
    p.paragraph_format.left_indent = Inches(0.1)
    label_run = p.add_run(f"{label.upper()}  ")
    label_run.bold = True
    label_run.font.color.rgb = label_color
    label_run.font.size = Pt(10)
    text_run = p.add_run(text)
    text_run.font.size = Pt(10)
    pPr = p._p.get_or_add_pPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"), "clear")
    shd.set(qn("w:color"), "auto")
    shd.set(qn("w:fill"), fill)
    pPr.append(shd)
    # Add a left border bar for visual emphasis
    pBdr = OxmlElement("w:pBdr")
    left = OxmlElement("w:left")
    left.set(qn("w:val"), "single")
    left.set(qn("w:sz"), "24")
    left.set(qn("w:space"), "8")
    color_hex = f"{label_color}".replace("#", "")
    left.set(qn("w:color"), "D2691E" if label_color == BRAND else "B45309")
    pBdr.append(left)
    pPr.append(pBdr)
    return p

def NOTE(text):
    callout("note", text, NOTE_BG, BRAND)

def WARN(text):
    callout("warning", text, WARN_BG, RGBColor(0xB4, 0x53, 0x09))

def TIP(text):
    callout("tip", text, "F0F4E8", RGBColor(0x4D, 0x7C, 0x0F))

def two_col_table(rows, header=None):
    """Quick 2-col table — column1, column2."""
    table = doc.add_table(rows=len(rows) + (1 if header else 0), cols=2)
    table.style = "Light Grid Accent 1"
    if header:
        for i, txt in enumerate(header):
            cell = table.rows[0].cells[i]
            cell.text = txt
            for r in cell.paragraphs[0].runs:
                r.bold = True
    start = 1 if header else 0
    for i, (a, b) in enumerate(rows):
        table.rows[start + i].cells[0].text = a
        table.rows[start + i].cells[1].text = b
    p = doc.add_paragraph()  # spacing after table
    return table

def three_col_table(rows, header=None):
    table = doc.add_table(rows=len(rows) + (1 if header else 0), cols=3)
    table.style = "Light Grid Accent 1"
    if header:
        for i, txt in enumerate(header):
            cell = table.rows[0].cells[i]
            cell.text = txt
            for r in cell.paragraphs[0].runs:
                r.bold = True
    start = 1 if header else 0
    for i, row in enumerate(rows):
        for j, v in enumerate(row):
            table.rows[start + i].cells[j].text = v
    doc.add_paragraph()
    return table

def four_col_table(rows, header=None):
    table = doc.add_table(rows=len(rows) + (1 if header else 0), cols=4)
    table.style = "Light Grid Accent 1"
    if header:
        for i, txt in enumerate(header):
            cell = table.rows[0].cells[i]
            cell.text = txt
            for r in cell.paragraphs[0].runs:
                r.bold = True
    start = 1 if header else 0
    for i, row in enumerate(rows):
        for j, v in enumerate(row):
            table.rows[start + i].cells[j].text = v
    doc.add_paragraph()
    return table

def step(num, title, body=None):
    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(8)
    n = p.add_run(f"Step {num}.  ")
    n.bold = True
    n.font.color.rgb = BRAND
    t = p.add_run(title)
    t.bold = True
    if body:
        b = doc.add_paragraph(body)
        b.paragraph_format.left_indent = Inches(0.3)

def hr():
    p = doc.add_paragraph()
    pPr = p._p.get_or_add_pPr()
    pBdr = OxmlElement("w:pBdr")
    bottom = OxmlElement("w:bottom")
    bottom.set(qn("w:val"), "single")
    bottom.set(qn("w:sz"), "6")
    bottom.set(qn("w:space"), "1")
    bottom.set(qn("w:color"), "D2691E")
    pBdr.append(bottom)
    pPr.append(pBdr)


# ═══════════════════════════════════════════════════════════════════════
# COVER PAGE
# ═══════════════════════════════════════════════════════════════════════

def build_cover():
    add_footer()

    # Logo-ish title (text-only since we don't have actual logo PNG bundled)
    title_p = doc.add_paragraph()
    title_p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    title_p.paragraph_format.space_before = Pt(120)
    r1 = title_p.add_run("Vastu")
    r1.font.size = Pt(48)
    r1.font.color.rgb = BRAND
    r1.bold = True
    r2 = title_p.add_run("Setu")
    r2.font.size = Pt(48)
    r2.font.color.rgb = INK
    r2.bold = True

    sub_p = doc.add_paragraph()
    sub_p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    sub_run = sub_p.add_run("Setup & Operations Runbook")
    sub_run.font.size = Pt(22)
    sub_run.font.color.rgb = MUTED
    sub_p.paragraph_format.space_after = Pt(36)

    desc_p = doc.add_paragraph()
    desc_p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    desc_run = desc_p.add_run(
        "Step-by-step deployment guide covering source code, CI/CD pipeline, "
        "AWS infrastructure, ECR + ECS Fargate, Route 53 + ACM TLS for "
        "vastusetu.in, Google Play & App Store submissions, and Razorpay "
        "payment integration."
    )
    desc_run.font.size = Pt(12)
    desc_run.font.color.rgb = MUTED
    desc_run.italic = True

    # Spacer
    for _ in range(8):
        doc.add_paragraph()

    # Metadata box
    meta = doc.add_table(rows=5, cols=2)
    meta.alignment = WD_ALIGN_PARAGRAPH.CENTER
    meta.style = "Light Shading Accent 1"
    metadata = [
        ("Document version", "1.0"),
        ("Issue date", "May 2026"),
        ("Audience", "VastuSetu DevOps, Mobile, and Backend teams"),
        ("Repository", "github.com/maheshakale-rgb/VastuSetu_01Jun2026"),
        ("Classification", "PROPRIETARY AND CONFIDENTIAL"),
    ]
    for i, (k, v) in enumerate(metadata):
        meta.rows[i].cells[0].text = k
        meta.rows[i].cells[1].text = v
        meta.rows[i].cells[0].paragraphs[0].runs[0].bold = True

    page_break()


# ═══════════════════════════════════════════════════════════════════════
# TABLE OF CONTENTS (manual — Word will not auto-generate without reopen)
# ═══════════════════════════════════════════════════════════════════════

def build_toc():
    H1("Table of Contents")
    P("This runbook is organized in eleven parts plus appendices. Each part is "
      "self-contained — you can complete Part III (AWS Infrastructure) months "
      "before Part X (App Store submission) without re-reading earlier parts.",
      italic=True, color=MUTED)
    doc.add_paragraph()

    toc_entries = [
        ("Part I",   "Code & Repository",                                "5"),
        ("Part II",  "GitHub & CI/CD Pipeline Setup",                    "9"),
        ("Part III", "AWS Account & IAM Foundation",                     "16"),
        ("Part IV",  "AWS Networking — VPC, Subnets, ALB",               "22"),
        ("Part V",   "AWS Data Stores — Aurora, Redis, Kafka, OpenSearch, S3", "28"),
        ("Part VI",  "ECR — Container Registry Setup",                   "38"),
        ("Part VII", "ECS Fargate Cluster + Task Definitions",           "42"),
        ("Part VIII","ECS Services — Per-Gateway Deployment (×12)",      "48"),
        ("Part IX",  "Domain & TLS — Route 53 + ACM (vastusetu.in)",     "62"),
        ("Part X",   "Android Build & Google Play Console",              "68"),
        ("Part XI",  "iOS Build & App Store Connect",                    "78"),
        ("Part XII", "Razorpay Payment Integration",                     "88"),
        ("Part XIII","Operations, Monitoring & Disaster Recovery",       "96"),
        ("Part XIV", "Postman API Testing & Collection Management",      "102"),
        ("Appendix A", "Required GitHub Secrets",                        "112"),
        ("Appendix B", "Cost Estimate (per environment)",                "114"),
        ("Appendix C", "Quick-Reference Cheatsheet",                     "116"),
        ("Appendix D", "Required External Accounts Checklist",           "118"),
    ]
    table = doc.add_table(rows=len(toc_entries), cols=3)
    table.style = "Light Grid Accent 1"
    for i, (part, title, page) in enumerate(toc_entries):
        c1, c2, c3 = table.rows[i].cells
        c1.text = part
        c2.text = title
        c3.text = page
        c1.paragraphs[0].runs[0].bold = True

    page_break()


# ═══════════════════════════════════════════════════════════════════════
# PART I — CODE & REPOSITORY
# ═══════════════════════════════════════════════════════════════════════

def part1_repository():
    H1("Part I — Code & Repository")
    P("VastuSetu lives in a single Git repository at "
      "github.com/maheshakale-rgb/VastuSetu_01Jun2026 (private), structured as "
      "a pseudo-monorepo. This part documents the layout, branch model, and "
      "developer workflow.")

    H2("1.1  Repository Layout")
    P("The top-level structure groups every component of the platform:")
    code_block(
        "VastuSetu_01Jun2026/\n"
        "├── README.md                       # Overview + quick start\n"
        "├── IMPLEMENTATION_PLAN.md          # Phased delivery plan (8 phases)\n"
        "├── DESIGN_DOC_SUMMARY.md           # Spec consolidated from 20 design docs\n"
        "├── CHANGELOG.md\n"
        "├── .github/\n"
        "│   └── workflows/                  # CI + release pipelines\n"
        "├── infrastructure/\n"
        "│   ├── docker-compose.dev.yml      # Local dev stack\n"
        "│   ├── docker/                     # Shared base images\n"
        "│   └── terraform/                  # IaC for AWS (envs/dev|staging|prod)\n"
        "├── database/\n"
        "│   ├── ddl/                        # 11 schemas, 50 tables\n"
        "│   ├── seed/                       # RERA states, FAQs, star categories\n"
        "│   └── apply-migrations.sh\n"
        "├── backend/\n"
        "│   ├── pom.xml                     # Maven multi-module reactor\n"
        "│   ├── shared-libs/                # vs-common, vs-security, vs-events\n"
        "│   ├── vs-user-gateway/            # Reference implementation\n"
        "│   ├── vs-authentication-gateway/  # 10 more gateways…\n"
        "│   └── vs-property-fetcher-job/\n"
        "├── website/                        # Next.js 14 + TypeScript\n"
        "├── mobile/                         # Flutter — single codebase iOS+Android\n"
        "├── postman/                        # Auto-generated from OpenAPI specs\n"
        "└── docs/                           # Architecture, runbooks, this file"
    )

    H2("1.2  Branch & Tag Strategy")
    P("VastuSetu follows trunk-based development. The main branch is always "
      "deployable. Long-lived develop or release branches are not used.")

    three_col_table(
        rows=[
            ("main", "Always deployable. Protected. Squash-merge only.", "Required reviews: 1"),
            ("feat/*", "Feature branch — short-lived (≤ 1 week). Branch from main.", "Auto-deleted after merge"),
            ("fix/*", "Bug-fix branch — usually < 2 days.", "Same"),
            ("chore/*", "Refactor / docs / tooling. No CHANGELOG entry needed.", "Same"),
            ("release tag v*.*.*", "Backend release. Triggers ECR push + ECS deploy.", "e.g. v1.2.0"),
            ("release tag vweb-*.*.*", "Website release. Pushes Next.js image to ECR.", "e.g. vweb-1.2.0"),
            ("release tag vmobile-*.*.*", "Mobile release. Builds APK + IPA → GitHub Releases.", "e.g. vmobile-1.2.0"),
        ],
        header=["Branch / Tag", "Purpose", "Notes"],
    )

    H2("1.3  Commit Convention — Conventional Commits")
    P("Every commit subject follows the Conventional Commits specification "
      "(conventionalcommits.org). This makes the changelog auto-generatable "
      "and clarifies intent in CI.")
    code_block(
        "<type>(<scope>): <subject>\n\n"
        "<body — optional, why not what>\n\n"
        "<footer — issue references, breaking-change markers>"
    )
    P("Allowed types:")
    for t, desc in [
        ("feat",     "New feature for the user. Triggers minor version bump."),
        ("fix",      "Bug fix. Triggers patch version bump."),
        ("docs",     "Documentation only."),
        ("style",    "Formatting; no code-meaning change."),
        ("refactor", "Code change that neither fixes a bug nor adds a feature."),
        ("test",     "Adding or fixing tests."),
        ("chore",    "Build, tooling, dependencies."),
        ("perf",     "Performance improvement."),
        ("ci",       "CI configuration."),
    ]:
        bullet(f"{t} — {desc}")

    P("Example:", italic=True)
    code_block(
        "feat(vs-user-gateway): add Aadhaar verification via APISetu\n\n"
        "Implements POST /users/{id}/kyc which calls APISetu's Aadhaar API,\n"
        "stores only the verification result (not the Aadhaar number), and\n"
        "publishes a UserEvent.KYC_SUBMITTED to Kafka.\n\n"
        "Refs: VSUserGatewayDesignV1 §4.2"
    )

    H2("1.4  Pull Request Workflow")
    step(1, "Create a feature branch", "git checkout -b feat/aadhaar-kyc main")
    step(2, "Code in small commits", "Each commit should be reviewable on its own.")
    step(3, "Push & open PR",
         "Push the branch and open a PR via GitHub. Use the PR template — Summary, "
         "Test plan, Linked issues.")
    step(4, "CI runs automatically",
         "ci-backend.yml (or website/mobile) runs build + test + lint. CodeQL "
         "runs for security scanning.")
    step(5, "Reviewer approves",
         "At least one CODEOWNER must approve. Reviewer focuses on correctness, "
         "security, and maintainability — not style (Spotless handles style).")
    step(6, "Squash-merge to main",
         "Use 'Squash and merge' so main has a clean linear history. Edit the "
         "squashed commit message to follow Conventional Commits.")
    step(7, "Branch auto-deletes",
         "GitHub deletes the branch after merge. Pull main locally for next task.")

    H2("1.5  Code Conventions Summary")
    P("Detailed conventions live in docs/coding-standards.md. Highlights:")
    bullet("Java: Google Java Format (AOSP variant). Constructor injection only "
           "(@RequiredArgsConstructor). DTOs as records, entities as classes. "
           "Throw BusinessException with stable error codes.")
    bullet("TypeScript: strict mode. No `any` without comment. Server "
           "Components by default in Next.js; `'use client'` only when interactive.")
    bullet("Dart: standard `dart format`. Riverpod 2.x for state, go_router for "
           "navigation, dio for HTTP, flutter_secure_storage for tokens.")
    bullet("SQL: lowercase keywords are fine, but prefer UPPERCASE for clarity. "
           "Audit columns (created_at, updated_at, created_by, updated_by, "
           "version) on every table.")
    bullet("Never log PII. Use placeholder pattern, not string concatenation.")
    bullet("No `// TODO` without an issue link. No commented-out code.")

    H2("1.6  Local Development Quick Start")
    P("To run the full stack locally:")
    code_block(
        "# 1. Clone\n"
        "git clone https://github.com/maheshakale-rgb/VastuSetu_01Jun2026.git\n"
        "cd VastuSetu_01Jun2026\n\n"
        "# 2. Bring up local infrastructure (MySQL, Redis, Kafka, OpenSearch, MinIO)\n"
        "docker compose -f infrastructure/docker-compose.dev.yml up -d\n\n"
        "# 3. Apply database migrations\n"
        "./database/apply-migrations.sh local\n\n"
        "# 4. Build backend\n"
        "cd backend\n"
        "mvn clean install -DskipTests\n\n"
        "# 5. Run a gateway (vs-user-gateway is the reference impl)\n"
        "mvn -pl vs-user-gateway spring-boot:run\n"
        "# Now visit http://localhost:8101/swagger-ui.html\n\n"
        "# 6. In another terminal: run the website\n"
        "cd website && npm install && npm run dev\n"
        "# http://localhost:3000\n\n"
        "# 7. In another terminal: run the mobile app\n"
        "cd mobile && flutter pub get && flutter run"
    )

    NOTE("If `docker compose up` fails with a port conflict, check whether "
         "you have a local MySQL/Redis/Kafka already running. The compose "
         "file pins MySQL to 3306, Redis to 6379, Kafka to 9092, OpenSearch "
         "to 9200, MinIO to 9000/9001.")

    page_break()


# ═══════════════════════════════════════════════════════════════════════
# PART II — GITHUB & CI/CD PIPELINE SETUP
# ═══════════════════════════════════════════════════════════════════════

def part2_pipeline():
    H1("Part II — GitHub & CI/CD Pipeline Setup")
    P("This part walks through making the GitHub repository production-ready "
      "and wiring CI/CD pipelines. Complete this part before any AWS work — "
      "the OIDC role you create in §2.5 is the credential CI uses to deploy.")

    H2("2.1  Repository Hygiene Checklist")
    P("Open https://github.com/maheshakale-rgb/VastuSetu_01Jun2026/settings "
      "and configure the following before inviting collaborators:")
    step(1, "Make repository private",
         "Settings → General → Danger Zone → Change visibility → Private. "
         "Required because design docs reference patent-pending IP.")
    step(2, "Disable 'Allow forking'",
         "Settings → General → Features → uncheck 'Allow forking'.")
    step(3, "Branch protection on main",
         "Settings → Branches → Add rule:\n"
         "  Branch name pattern: main\n"
         "  ☑ Require a pull request before merging\n"
         "  ☑ Require approvals (1)\n"
         "  ☑ Dismiss stale approvals when new commits are pushed\n"
         "  ☑ Require review from Code Owners\n"
         "  ☑ Require status checks to pass:\n"
         "      - ci-backend / build-and-test\n"
         "      - ci-website / lint-build-test\n"
         "      - ci-mobile / analyze-test\n"
         "      - codeql / analyze\n"
         "  ☑ Require conversation resolution before merging\n"
         "  ☑ Require linear history\n"
         "  ☑ Do not allow bypassing the above settings")
    step(4, "Tag protection",
         "Settings → Tags → New rule → match `v*.*.*`, `vweb-*.*.*`, `vmobile-*.*.*`. "
         "Restricts who can create/delete release tags.")
    step(5, "Configure default branch as 'main'",
         "Already set when we ran `git init -b main`. Verify in Settings → General.")
    step(6, "Enable Dependabot",
         "Settings → Code security and analysis → enable:\n"
         "  ☑ Dependabot alerts\n"
         "  ☑ Dependabot security updates\n"
         "  ☑ Dependabot version updates (creates dependabot.yml — schedule weekly)\n"
         "  ☑ Code scanning (CodeQL is wired via .github/workflows/codeql.yml)\n"
         "  ☑ Secret scanning + push protection")

    H2("2.2  CODEOWNERS")
    P("The repository ships .github/CODEOWNERS. Update it with the GitHub "
      "handles of your team leads. Example:")
    code_block(
        "# .github/CODEOWNERS\n"
        "*                                @vastusetu/leads\n"
        "/backend/                        @vastusetu/backend\n"
        "/backend/vs-payment-gateway/     @vastusetu/payments\n"
        "/website/                        @vastusetu/web\n"
        "/mobile/                         @vastusetu/mobile\n"
        "/database/                       @vastusetu/data\n"
        "/.github/workflows/              @vastusetu/devops\n"
        "/infrastructure/                 @vastusetu/devops"
    )
    P("Create the GitHub teams (vastusetu/leads, vastusetu/backend, etc.) "
      "under the maheshakale-rgb organization or replace with individual "
      "handles like @maheshakale-rgb.")

    H2("2.3  CI Workflows — What They Do")
    P("Four CI workflows live in .github/workflows/ — they run on every PR "
      "and every push to main. They never deploy anything (release workflows "
      "do that, gated on tags).")

    four_col_table(
        rows=[
            ("ci-backend.yml",  "Java", "Maven matrix build of all 14 modules + Spotless lint + Docker smoke build", "~6 min"),
            ("ci-website.yml",  "TypeScript", "npm ci + typecheck + ESLint + Jest + next build", "~4 min"),
            ("ci-mobile.yml",   "Dart", "flutter analyze + flutter test + parallel Android (debug APK) + iOS (debug)", "~10 min"),
            ("codeql.yml",      "Java + TS", "GitHub CodeQL static analysis. Also runs weekly via cron.", "~8 min"),
        ],
        header=["Workflow", "Language", "What it does", "Avg duration"],
    )

    H2("2.4  Release Workflows — How Releases Ship")
    P("Three release workflows fire on tag push:")
    three_col_table(
        rows=[
            ("release-backend.yml",  "Tag pattern: v*.*.*\nBuilds 11 gateway JARs, builds Docker images, pushes to AWS ECR, optionally deploys to ECS.", "~25 min for full matrix"),
            ("release-website.yml",  "Tag pattern: vweb-*.*.*\nBuilds Next.js app, builds Docker image, pushes to AWS ECR.", "~6 min"),
            ("release-mobile.yml",   "Tag pattern: vmobile-*.*.*\nBuilds + signs Android APK & AAB and iOS IPA. Uploads as artifacts to GitHub Releases.", "~25 min"),
        ],
        header=["Workflow", "Trigger & action", "Avg duration"],
    )

    H2("2.5  GitHub Actions OIDC for AWS — The Big One")
    P("This step replaces long-lived AWS access keys with short-lived OIDC "
      "tokens. Critical for security — you should NEVER paste an AWS access "
      "key into GitHub secrets.")
    P("Once configured, GitHub Actions assumes an IAM role for ~1 hour, then "
      "the credentials expire automatically. No rotation, no leaks.")

    H3("2.5.1  Register GitHub as an OIDC provider in AWS")
    code_block(
        "# One-time per AWS account. Run from a workstation with admin AWS creds.\n"
        "aws iam create-open-id-connect-provider \\\n"
        "    --url https://token.actions.githubusercontent.com \\\n"
        "    --client-id-list sts.amazonaws.com \\\n"
        "    --thumbprint-list 6938fd4d98bab03faadb97b34396831e3780aea1"
    )
    P("The thumbprint is the GitHub root certificate's SHA-1. AWS verifies it "
      "on every assume-role call.")

    H3("2.5.2  Create the GitHub Actions IAM role")
    P("Save this trust policy as gha-trust-policy.json:")
    code_block(
        "{\n"
        '  "Version": "2012-10-17",\n'
        '  "Statement": [{\n'
        '    "Effect": "Allow",\n'
        '    "Principal": {\n'
        '      "Federated": "arn:aws:iam::<ACCOUNT_ID>:oidc-provider/token.actions.githubusercontent.com"\n'
        "    },\n"
        '    "Action": "sts:AssumeRoleWithWebIdentity",\n'
        '    "Condition": {\n'
        '      "StringEquals": {\n'
        '        "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"\n'
        "      },\n"
        '      "StringLike": {\n'
        '        "token.actions.githubusercontent.com:sub": [\n'
        '          "repo:maheshakale-rgb/VastuSetu_01Jun2026:ref:refs/tags/v*",\n'
        '          "repo:maheshakale-rgb/VastuSetu_01Jun2026:ref:refs/tags/vweb-*"\n'
        "        ]\n"
        "      }\n"
        "    }\n"
        "  }]\n"
        "}",
        lang="json"
    )
    WARN("The 'sub' condition is what restricts WHO can assume the role. The "
         "StringLike pattern above only allows tagged release builds (v* or "
         "vweb-*) — a push to main, a fork, or a PR cannot assume this role. "
         "If you broaden this to `repo:OWNER/REPO:*`, ANY workflow run on the "
         "repo can deploy. Don't.")

    code_block(
        "# Replace <ACCOUNT_ID> with your 12-digit AWS account number\n"
        "export AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)\n"
        "sed \"s/<ACCOUNT_ID>/$AWS_ACCOUNT_ID/g\" gha-trust-policy.json > /tmp/trust.json\n\n"
        "aws iam create-role \\\n"
        "    --role-name vastusetu-gha-release \\\n"
        "    --assume-role-policy-document file:///tmp/trust.json \\\n"
        "    --description \"Assumed by GitHub Actions tag-driven releases\"\n\n"
        "# Attach managed policies (ECR push)\n"
        "aws iam attach-role-policy \\\n"
        "    --role-name vastusetu-gha-release \\\n"
        "    --policy-arn arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPowerUser\n\n"
        "# Inline policy for ECS service updates\n"
        "cat > /tmp/ecs-policy.json <<EOF\n"
        "{\n"
        '  \"Version\": \"2012-10-17\",\n'
        '  \"Statement\": [{\n'
        '    \"Effect\": \"Allow\",\n'
        '    \"Action\": [\"ecs:UpdateService\", \"ecs:DescribeServices\",\n'
        '                \"ecs:DescribeTaskDefinition\", \"ecs:RegisterTaskDefinition\"],\n'
        '    \"Resource\": \"*\"\n'
        "  }, {\n"
        '    \"Effect\": \"Allow\",\n'
        '    \"Action\": \"iam:PassRole\",\n'
        '    \"Resource\": \"arn:aws:iam::${AWS_ACCOUNT_ID}:role/vastusetu-ecs-task-*\"\n'
        "  }]\n"
        "}\n"
        "EOF\n"
        "aws iam put-role-policy \\\n"
        "    --role-name vastusetu-gha-release \\\n"
        "    --policy-name gha-ecs-deploy \\\n"
        "    --policy-document file:///tmp/ecs-policy.json\n\n"
        "# Get the role ARN — needed for GitHub secret\n"
        "aws iam get-role --role-name vastusetu-gha-release --query 'Role.Arn'"
    )

    H3("2.5.3  Add GitHub repository secrets")
    P("Open https://github.com/maheshakale-rgb/VastuSetu_01Jun2026/settings/secrets/actions "
      "and add the secrets in Appendix A. The minimum to get the backend "
      "release pipeline working:")
    two_col_table(
        rows=[
            ("AWS_ACCOUNT_ID",     "Your 12-digit AWS account number"),
            ("AWS_GHA_ROLE_ARN",   "arn:aws:iam::<ACCOUNT_ID>:role/vastusetu-gha-release"),
        ],
        header=["Secret name", "Value"],
    )
    P("See Appendix A for the full list (Razorpay keys, Android keystore, "
      "Apple certs, etc.).")

    H2("2.6  Tagging a Release")
    P("Once secrets are configured, releases ship by pushing a tag.")
    H3("2.6.1  Backend release")
    code_block(
        "# Bump version, edit CHANGELOG.md\n"
        "git commit -am \"chore: bump to 1.0.0\"\n"
        "git tag v1.0.0\n"
        "git push origin main v1.0.0\n\n"
        "# Watch the release workflow\n"
        "gh run watch    # if gh CLI is installed\n"
        "# OR open: https://github.com/.../actions"
    )
    H3("2.6.2  Website release")
    code_block(
        "git tag vweb-1.0.0\n"
        "git push origin vweb-1.0.0"
    )
    H3("2.6.3  Mobile release")
    code_block(
        "git tag vmobile-1.0.0\n"
        "git push origin vmobile-1.0.0\n"
        "# After ~25 min, APK + AAB + IPA appear at\n"
        "# https://github.com/.../releases/tag/vmobile-1.0.0"
    )

    NOTE("All three release workflows can also be triggered manually from the "
         "Actions tab via 'Run workflow' — useful for re-running a failed "
         "release without retagging.")

    page_break()


# ═══════════════════════════════════════════════════════════════════════
# PART III — AWS ACCOUNT & IAM
# ═══════════════════════════════════════════════════════════════════════

def part3_aws_iam():
    H1("Part III — AWS Account & IAM Foundation")
    P("This part sets up the AWS account, the IAM users you'll use as a "
      "human, and account-level guardrails. Skip nothing — production "
      "incidents trace back to weak IAM more often than to weak code.")

    H2("3.1  AWS Account Creation")
    step(1, "Sign up at https://aws.amazon.com",
         "Use a corporate email (e.g. devops@vastusetu.com), NOT a personal "
         "Gmail. Create a strong password (16+ chars).")
    step(2, "Choose region: Asia Pacific (Mumbai) ap-south-1",
         "Closest to Indian users → lowest latency. ap-south-1 has full "
         "feature parity with US regions.")
    step(3, "Set the support plan to Developer ($29/mo)",
         "You'll want the ability to open tickets when things go wrong. "
         "Upgrade to Business ($100/mo) before going live.")
    step(4, "Enable MFA on the root account immediately",
         "AWS console → top-right account name → Security credentials → "
         "Multi-factor authentication → Activate MFA. Use Authy or 1Password "
         "TOTP — NOT SMS.")
    step(5, "Lock the root account away",
         "After step 4, never use the root account for daily work. Generate "
         "an IAM admin user (next step) and use that.")

    WARN("If the root account is compromised, you lose the entire AWS account. "
         "There is no 'forgot password' that you control — only an account "
         "recovery process via Amazon support that takes days. Never share "
         "root credentials, never store them in a password manager outside "
         "your most-protected vault, and rotate the password yearly.")

    H2("3.2  Cost Guardrails Day One")
    H3("3.2.1  Enable AWS Cost Explorer")
    P("Billing → Cost Explorer → Enable. Free; lets you see daily spend.")
    H3("3.2.2  Set a billing alarm")
    code_block(
        "# Open CloudWatch (us-east-1 — billing metrics live there)\n"
        "aws --region us-east-1 cloudwatch put-metric-alarm \\\n"
        "    --alarm-name vastusetu-monthly-spend-warning \\\n"
        "    --alarm-description \"Alert when monthly spend exceeds $500\" \\\n"
        "    --namespace AWS/Billing \\\n"
        "    --metric-name EstimatedCharges \\\n"
        "    --dimensions Name=Currency,Value=USD \\\n"
        "    --statistic Maximum --period 21600 --evaluation-periods 1 \\\n"
        "    --threshold 500 --comparison-operator GreaterThanThreshold \\\n"
        "    --alarm-actions arn:aws:sns:us-east-1:<ACCOUNT>:vastusetu-billing-alerts"
    )
    P("Set thresholds at $500, $1,000, and $2,000. Production VastuSetu "
      "(non-traffic) costs ~$520/mo per environment — see Appendix B.")

    H2("3.3  IAM User for Daily Admin Work")
    P("Never use root for day-to-day work. Create a personal IAM user that "
      "you'll log in as.")
    code_block(
        "# Create user (replace 'mahesh' with your handle)\n"
        "aws iam create-user --user-name mahesh\n\n"
        "# Add to admin group (which we'll create)\n"
        "aws iam create-group --group-name vastusetu-admins\n"
        "aws iam attach-group-policy \\\n"
        "    --group-name vastusetu-admins \\\n"
        "    --policy-arn arn:aws:iam::aws:policy/AdministratorAccess\n"
        "aws iam add-user-to-group \\\n"
        "    --user-name mahesh --group-name vastusetu-admins\n\n"
        "# Give the user a console password (you'll change it on first login)\n"
        "aws iam create-login-profile \\\n"
        "    --user-name mahesh \\\n"
        "    --password 'TempStr0ng!Pass' \\\n"
        "    --password-reset-required\n\n"
        "# Generate access key for AWS CLI use\n"
        "aws iam create-access-key --user-name mahesh"
    )
    P("Save the AccessKeyId and SecretAccessKey from the last command — they "
      "appear ONCE. Add them to ~/.aws/credentials:")
    code_block(
        "# ~/.aws/credentials\n"
        "[default]\n"
        "aws_access_key_id = AKIA...\n"
        "aws_secret_access_key = ...\n\n"
        "# ~/.aws/config\n"
        "[default]\n"
        "region = ap-south-1\n"
        "output = json"
    )

    H3("3.3.1  Enable MFA on your IAM user too")
    P("AWS Console → IAM → Users → mahesh → Security credentials → Assigned "
      "MFA device → Activate.")

    H2("3.4  IAM Roles Used by VastuSetu")
    P("Six service roles are created throughout this runbook. Summary table:")
    three_col_table(
        rows=[
            ("vastusetu-gha-release",     "Assumed by GitHub Actions on tagged release. Pushes to ECR + updates ECS services.", "Created in §2.5"),
            ("vastusetu-ecs-task-execution", "Used by ECS to pull images from ECR and write logs to CloudWatch.", "Created in §7.2"),
            ("vastusetu-ecs-task-vs-user-gateway", "Per-gateway task role. Only allowed to read its own secrets.", "Created in §8.x for each gateway"),
            ("vastusetu-rds-monitoring",  "Aurora enhanced monitoring publishes metrics to CloudWatch.", "Created in §5.2"),
            ("vastusetu-cloudfront-s3",   "CloudFront origin access identity for the website static assets bucket.", "Created in §9.5"),
            ("vastusetu-property-fetcher-job", "EventBridge Scheduler invokes this role to start the fetcher task on cron.", "Created in §8.12"),
        ],
        header=["Role name", "Purpose", "Where created in this doc"],
    )

    H2("3.5  Region Plan")
    P("Pick one region and stick with it for as long as possible. "
      "VastuSetu uses ap-south-1 (Mumbai) as primary. ap-south-2 (Hyderabad) "
      "is the disaster-recovery region.")
    P("Set as your default in every shell:")
    code_block(
        "# Add to ~/.zshrc\n"
        "export AWS_REGION=ap-south-1\n"
        "export AWS_DEFAULT_REGION=ap-south-1"
    )

    page_break()


# ═══════════════════════════════════════════════════════════════════════
# PART IV — VPC, NETWORKING
# ═══════════════════════════════════════════════════════════════════════

def part4_vpc():
    H1("Part IV — AWS Networking — VPC, Subnets, ALB")
    P("Before you can run anything, you need a VPC. This is the most error-"
      "prone phase. Use the recommended Terraform module below — hand-"
      "writing a VPC from scratch is a half-day mistake.")

    H2("4.1  Network Diagram")
    P("VastuSetu uses a 3-tier network across 3 Availability Zones in "
      "ap-south-1 (a, b, c):")
    code_block(
        "                                Internet\n"
        "                                    |\n"
        "                              +-----+-----+\n"
        "                              |  Internet |\n"
        "                              |  Gateway  |\n"
        "                              +-----+-----+\n"
        "                                    |\n"
        "  +---------------------------------+---------------------------------+\n"
        "  |  PUBLIC subnets   (10.0.0.0/24, 10.0.1.0/24, 10.0.2.0/24)         |\n"
        "  |    - Application Load Balancer (ALB)                              |\n"
        "  |    - NAT Gateway per AZ (for egress from private subnets)         |\n"
        "  +-------------------------------------------------------------------+\n"
        "                                    |\n"
        "  +---------------------------------+---------------------------------+\n"
        "  |  PRIVATE/APP subnets   (10.0.10.0/24, 10.0.11.0/24, 10.0.12.0/24) |\n"
        "  |    - ECS Fargate tasks (gateways, website)                        |\n"
        "  |    - Service-to-service traffic over PrivateLink / VPC peering    |\n"
        "  +-------------------------------------------------------------------+\n"
        "                                    |\n"
        "  +---------------------------------+---------------------------------+\n"
        "  |  PRIVATE/DATA subnets  (10.0.20.0/24, 10.0.21.0/24, 10.0.22.0/24) |\n"
        "  |    - Aurora MySQL (writer + 2 readers, multi-AZ)                  |\n"
        "  |    - ElastiCache Redis                                            |\n"
        "  |    - MSK Kafka brokers                                            |\n"
        "  |    - OpenSearch domain                                            |\n"
        "  +-------------------------------------------------------------------+"
    )

    H2("4.2  Recommended: Use the aws-ia ECS Fargate Module")
    P("Hashicorp's aws-ia organization publishes a maintained Terraform "
      "module that creates VPC + ALB + ECS in one shot. Use it.")
    code_block(
        "# infrastructure/terraform/envs/prod/main.tf\n"
        "terraform {\n"
        "  required_version = \">= 1.7.0\"\n"
        "  required_providers {\n"
        "    aws = { source = \"hashicorp/aws\", version = \"~> 5.40\" }\n"
        "  }\n"
        "  backend \"s3\" {\n"
        "    bucket  = \"vastusetu-tfstate-prod\"\n"
        "    key     = \"infra/prod/terraform.tfstate\"\n"
        "    region  = \"ap-south-1\"\n"
        "    encrypt = true\n"
        "    dynamodb_table = \"vastusetu-tflock\"\n"
        "  }\n"
        "}\n\n"
        "provider \"aws\" {\n"
        "  region = \"ap-south-1\"\n"
        "  default_tags {\n"
        "    tags = {\n"
        "      Project     = \"VastuSetu\"\n"
        "      Environment = \"prod\"\n"
        "      ManagedBy   = \"terraform\"\n"
        "    }\n"
        "  }\n"
        "}\n\n"
        "module \"vpc\" {\n"
        "  source  = \"terraform-aws-modules/vpc/aws\"\n"
        "  version = \"~> 5.5\"\n\n"
        "  name = \"vastusetu-prod\"\n"
        "  cidr = \"10.0.0.0/16\"\n\n"
        "  azs              = [\"ap-south-1a\", \"ap-south-1b\", \"ap-south-1c\"]\n"
        "  public_subnets   = [\"10.0.0.0/24\",  \"10.0.1.0/24\",  \"10.0.2.0/24\"]\n"
        "  private_subnets  = [\"10.0.10.0/24\", \"10.0.11.0/24\", \"10.0.12.0/24\"]\n"
        "  database_subnets = [\"10.0.20.0/24\", \"10.0.21.0/24\", \"10.0.22.0/24\"]\n\n"
        "  enable_nat_gateway     = true\n"
        "  single_nat_gateway     = false   # true = cheaper but single AZ failure = full outage\n"
        "  one_nat_gateway_per_az = true\n\n"
        "  enable_dns_support   = true\n"
        "  enable_dns_hostnames = true\n\n"
        "  enable_flow_log                      = true\n"
        "  create_flow_log_cloudwatch_log_group = true\n"
        "  create_flow_log_cloudwatch_iam_role  = true\n"
        "  flow_log_max_aggregation_interval    = 60\n"
        "}",
        lang="terraform"
    )

    H2("4.3  Apply the VPC")
    code_block(
        "cd infrastructure/terraform/envs/prod\n\n"
        "# Create the S3 bucket + DynamoDB lock table for tfstate FIRST\n"
        "aws s3api create-bucket \\\n"
        "    --bucket vastusetu-tfstate-prod \\\n"
        "    --region ap-south-1 \\\n"
        "    --create-bucket-configuration LocationConstraint=ap-south-1\n"
        "aws s3api put-bucket-versioning \\\n"
        "    --bucket vastusetu-tfstate-prod --versioning-configuration Status=Enabled\n"
        "aws s3api put-bucket-encryption \\\n"
        "    --bucket vastusetu-tfstate-prod \\\n"
        "    --server-side-encryption-configuration '{\"Rules\":[{\"ApplyServerSideEncryptionByDefault\":{\"SSEAlgorithm\":\"AES256\"}}]}'\n"
        "aws s3api put-public-access-block \\\n"
        "    --bucket vastusetu-tfstate-prod \\\n"
        "    --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true\n\n"
        "aws dynamodb create-table \\\n"
        "    --table-name vastusetu-tflock \\\n"
        "    --attribute-definitions AttributeName=LockID,AttributeType=S \\\n"
        "    --key-schema AttributeName=LockID,KeyType=HASH \\\n"
        "    --billing-mode PAY_PER_REQUEST\n\n"
        "# Now apply\n"
        "terraform init\n"
        "terraform plan -out tfplan\n"
        "terraform apply tfplan"
    )
    NOTE("First plan creates ~50 resources (VPC, 9 subnets, 3 NAT gateways, "
         "3 EIPs, route tables, IGW, flow log). Takes 5–8 minutes.")

    H2("4.4  Application Load Balancer (ALB)")
    P("One ALB serves both the API gateways and the website. Path-based "
      "routing in the ALB sends traffic to the right ECS service.")
    code_block(
        "# Add to main.tf\n"
        "resource \"aws_lb\" \"main\" {\n"
        "  name               = \"vastusetu-prod-alb\"\n"
        "  internal           = false\n"
        "  load_balancer_type = \"application\"\n"
        "  subnets            = module.vpc.public_subnets\n"
        "  security_groups    = [aws_security_group.alb.id]\n\n"
        "  enable_deletion_protection = true\n"
        "  enable_http2               = true\n"
        "  drop_invalid_header_fields = true\n\n"
        "  access_logs {\n"
        "    bucket  = aws_s3_bucket.alb_logs.id\n"
        "    enabled = true\n"
        "  }\n"
        "}\n\n"
        "resource \"aws_security_group\" \"alb\" {\n"
        "  name        = \"vastusetu-prod-alb-sg\"\n"
        "  vpc_id      = module.vpc.vpc_id\n"
        "  description = \"ALB ingress from internet on 80/443\"\n"
        "  ingress {\n"
        "    from_port = 80\n"
        "    to_port   = 80\n"
        "    protocol  = \"tcp\"\n"
        "    cidr_blocks = [\"0.0.0.0/0\"]\n"
        "  }\n"
        "  ingress {\n"
        "    from_port = 443\n"
        "    to_port   = 443\n"
        "    protocol  = \"tcp\"\n"
        "    cidr_blocks = [\"0.0.0.0/0\"]\n"
        "  }\n"
        "  egress {\n"
        "    from_port = 0\n"
        "    to_port   = 0\n"
        "    protocol  = \"-1\"\n"
        "    cidr_blocks = [\"0.0.0.0/0\"]\n"
        "  }\n"
        "}",
        lang="terraform"
    )

    H2("4.5  Path-based Routing Strategy")
    P("All traffic enters the ALB via api.vastusetu.in (and www.vastusetu.in "
      "for the website). The ALB forwards based on path prefix:")
    three_col_table(
        rows=[
            ("api.vastusetu.in/users/*",       "vs-user-gateway TG",            "Port 8101"),
            ("api.vastusetu.in/auth/*",        "vs-authentication-gateway TG",  "Port 8102"),
            ("api.vastusetu.in/properties/*",  "vs-property-gateway TG",        "Port 8103"),
            ("api.vastusetu.in/navigation/*",  "vs-navigation-gateway TG",      "Port 8104"),
            ("api.vastusetu.in/payments/*",    "vs-payment-gateway TG",         "Port 8105"),
            ("api.vastusetu.in/support/*",     "vs-customer-service-gateway TG","Port 8106"),
            ("api.vastusetu.in/rewards/*",     "vs-reward-gateway TG",          "Port 8107"),
            ("api.vastusetu.in/admin/*",       "vs-admin-gateway TG",           "Port 8108"),
            ("api.vastusetu.in/reporting/*",   "vs-admin-reporting-gateway TG", "Port 8109"),
            ("api.vastusetu.in/ads/*",         "vs-advertising-gateway TG",     "Port 8110"),
            ("www.vastusetu.in/* (default)",   "website TG",                    "Port 3000"),
        ],
        header=["Listener rule", "Target group", "Backend port"],
    )

    page_break()


# ═══════════════════════════════════════════════════════════════════════
# PART V — DATA STORES
# ═══════════════════════════════════════════════════════════════════════

def part5_data():
    H1("Part V — AWS Data Stores")
    P("VastuSetu uses five managed data services. This part walks through "
      "each: Aurora MySQL, ElastiCache Redis, MSK Kafka, OpenSearch, and S3.")

    H2("5.1  Aurora MySQL — Primary Database")
    P("Aurora MySQL 8.0 hosts all 11 schemas (vs_user, vs_auth, vs_property, "
      "etc.). One cluster per environment. Multi-AZ in production.")

    H3("5.1.1  Provision the cluster")
    code_block(
        "module \"aurora\" {\n"
        "  source  = \"terraform-aws-modules/rds-aurora/aws\"\n"
        "  version = \"~> 9.0\"\n\n"
        "  name           = \"vastusetu-prod\"\n"
        "  engine         = \"aurora-mysql\"\n"
        "  engine_version = \"8.0.mysql_aurora.3.05.2\"\n"
        "  instance_class = \"db.r6g.large\"  # 2 vCPU, 16 GB. Upsize when needed.\n\n"
        "  instances = {\n"
        "    writer  = {}\n"
        "    reader1 = {}   # Read replica in another AZ for HA\n"
        "  }\n\n"
        "  vpc_id               = module.vpc.vpc_id\n"
        "  db_subnet_group_name = aws_db_subnet_group.aurora.name\n"
        "  security_group_rules = {\n"
        "    ecs_ingress = {\n"
        "      source_security_group_id = aws_security_group.ecs_tasks.id\n"
        "    }\n"
        "  }\n\n"
        "  master_username = \"vastusetu_admin\"\n"
        "  manage_master_user_password = true       # Aurora puts password in Secrets Manager\n\n"
        "  storage_encrypted = true\n"
        "  kms_key_id        = aws_kms_key.rds.arn\n\n"
        "  backup_retention_period = 7              # 7 days PITR\n"
        "  preferred_backup_window = \"19:00-20:00\" # IST 12:30am — low traffic\n\n"
        "  enabled_cloudwatch_logs_exports = [\"audit\", \"error\", \"general\", \"slowquery\"]\n\n"
        "  performance_insights_enabled    = true\n"
        "  monitoring_interval             = 60\n"
        "  monitoring_role_arn             = aws_iam_role.rds_monitoring.arn\n"
        "}",
        lang="terraform"
    )

    H3("5.1.2  Apply schema migrations")
    P("After Aurora is up, apply the DDL. Two options:")
    P("Option A — let Flyway run on first gateway startup. Each gateway "
      "applies its own schema. Simplest.", italic=True)
    P("Option B — run database/apply-migrations.sh against Aurora once.", italic=True)
    code_block(
        "# Option B — manual\n"
        "AURORA_HOST=$(aws rds describe-db-cluster-endpoints \\\n"
        "    --db-cluster-identifier vastusetu-prod \\\n"
        "    --query 'DBClusterEndpoints[?EndpointType==`WRITER`].Endpoint' --output text)\n\n"
        "# The master password is in Secrets Manager — pull it\n"
        "PASSWORD=$(aws secretsmanager get-secret-value \\\n"
        "    --secret-id rds!cluster-... \\\n"
        "    --query SecretString --output text | jq -r .password)\n\n"
        "DB_HOST=$AURORA_HOST DB_USER=vastusetu_admin DB_PASSWORD=$PASSWORD \\\n"
        "    ./database/apply-migrations.sh"
    )
    WARN("Aurora is in private subnets. Run apply-migrations.sh from a Bastion "
         "host or use AWS Systems Manager Session Manager + port forward to "
         "tunnel from your laptop.")

    H2("5.2  ElastiCache Redis — Sessions & Token Blacklist")
    P("Redis stores: JWT blacklist (revoked tokens), session cache, rate-"
      "limit counters, and risk-score cache.")
    code_block(
        "module \"redis\" {\n"
        "  source  = \"terraform-aws-modules/elasticache/aws\"\n"
        "  version = \"~> 1.2\"\n\n"
        "  cluster_id        = \"vastusetu-prod-redis\"\n"
        "  engine            = \"redis\"\n"
        "  engine_version    = \"7.1\"\n"
        "  node_type         = \"cache.t4g.small\"  # 2 vCPU, 1.4 GB. Cheap; upsize if hot.\n"
        "  num_cache_nodes   = 1\n"
        "  parameter_group_name = \"default.redis7\"\n\n"
        "  subnet_group_name = aws_elasticache_subnet_group.redis.name\n"
        "  security_group_ids = [aws_security_group.redis.id]\n\n"
        "  at_rest_encryption_enabled = true\n"
        "  transit_encryption_enabled = true\n"
        "  auth_token = aws_secretsmanager_secret_version.redis_password.secret_string\n"
        "}",
        lang="terraform"
    )
    P("For high-traffic prod, switch to a Replication Group with Redis "
      "Cluster Mode + Multi-AZ failover (cache.r7g.large × 3).")

    H2("5.3  MSK Kafka — Cross-Gateway Events")
    P("MSK (managed Kafka) is the event bus. Gateways publish domain events "
      "(UserRegistered, PropertyVerified, PaymentSucceeded, etc.) to topics; "
      "other gateways subscribe.")
    code_block(
        "resource \"aws_msk_cluster\" \"main\" {\n"
        "  cluster_name           = \"vastusetu-prod-kafka\"\n"
        "  kafka_version          = \"3.6.0\"\n"
        "  number_of_broker_nodes = 3\n\n"
        "  broker_node_group_info {\n"
        "    instance_type   = \"kafka.t3.small\"   # 2 vCPU, 2 GB. Upgrade to m7g.large for prod.\n"
        "    client_subnets  = module.vpc.private_subnets\n"
        "    security_groups = [aws_security_group.kafka.id]\n"
        "    storage_info {\n"
        "      ebs_storage_info { volume_size = 100 }\n"
        "    }\n"
        "  }\n\n"
        "  encryption_info {\n"
        "    encryption_at_rest_kms_key_arn = aws_kms_key.kafka.arn\n"
        "    encryption_in_transit {\n"
        "      client_broker = \"TLS\"\n"
        "      in_cluster    = true\n"
        "    }\n"
        "  }\n\n"
        "  client_authentication {\n"
        "    sasl { iam = true }   # IAM-based auth — no usernames/passwords\n"
        "  }\n\n"
        "  enhanced_monitoring = \"PER_TOPIC_PER_BROKER\"\n"
        "}",
        lang="terraform"
    )

    H2("5.4  OpenSearch — Property Search Index")
    P("Property search uses OpenSearch (forked Elasticsearch 7.10). The index "
      "is rebuilt by vs-property-fetcher-job from the Aurora source of truth.")
    code_block(
        "resource \"aws_opensearch_domain\" \"properties\" {\n"
        "  domain_name    = \"vastusetu-prod-properties\"\n"
        "  engine_version = \"OpenSearch_2.11\"\n\n"
        "  cluster_config {\n"
        "    instance_type            = \"t3.small.search\"  # Dev. Use m6g.large for prod.\n"
        "    instance_count           = 1                  # Use 3 with zone awareness in prod.\n"
        "    zone_awareness_enabled   = false              # Set true and use 2 AZs in prod\n"
        "    dedicated_master_enabled = false              # Set true for prod (cluster stability)\n"
        "  }\n\n"
        "  ebs_options { ebs_enabled = true; volume_size = 50; volume_type = \"gp3\" }\n\n"
        "  vpc_options {\n"
        "    subnet_ids         = [module.vpc.private_subnets[0]]\n"
        "    security_group_ids = [aws_security_group.opensearch.id]\n"
        "  }\n\n"
        "  encrypt_at_rest { enabled = true; kms_key_id = aws_kms_key.os.arn }\n"
        "  node_to_node_encryption { enabled = true }\n"
        "  domain_endpoint_options { enforce_https = true; tls_security_policy = \"Policy-Min-TLS-1-2-2019-07\" }\n\n"
        "  log_publishing_options {\n"
        "    log_type = \"INDEX_SLOW_LOGS\"\n"
        "    cloudwatch_log_group_arn = aws_cloudwatch_log_group.opensearch_index_slow.arn\n"
        "  }\n"
        "}",
        lang="terraform"
    )

    H2("5.5  S3 Buckets")
    P("Five S3 buckets, scoped by purpose. All encrypted (SSE-S3 minimum), "
      "versioned, and public-access-blocked. Lifecycle policies move old "
      "objects to Glacier or expire them.")
    four_col_table(
        rows=[
            ("vastusetu-kyc-prod",       "KYC documents (PAN, ID proof)", "AES-256 + DPDP audit", "Glacier after 90d, expire 7y"),
            ("vastusetu-property-photos-prod", "Property photos, 3D tours", "AES-256, public-read via CloudFront", "Glacier after 365d"),
            ("vastusetu-website-static-prod",  "Next.js static assets",        "AES-256, public-read via CloudFront", "Expire after 30d"),
            ("vastusetu-exports-prod",   "Admin data exports (PII-redacted)", "AES-256, never-public", "Expire after 30d"),
            ("vastusetu-tfstate-prod",   "Terraform state",              "AES-256 + versioning", "Versions expire after 90d"),
            ("vastusetu-alb-logs-prod",  "ALB access logs",              "AES-256",              "Expire after 30d"),
            ("vastusetu-cloudtrail-prod","CloudTrail audit logs",        "AES-256 + lock",       "Glacier after 30d, retain 7y"),
        ],
        header=["Bucket name", "Contents", "Encryption + access", "Lifecycle"],
    )

    H2("5.6  Secrets Manager")
    P("Every secret VastuSetu needs is stored here. Task definitions reference "
      "secrets by ARN — values never appear in env vars or CI logs.")
    three_col_table(
        rows=[
            ("vastusetu/prod/db-password",          "Aurora master password (auto-rotated by Aurora-managed password)", "JSON: { username, password }"),
            ("vastusetu/prod/redis-password",       "ElastiCache AUTH token", "Plain string"),
            ("vastusetu/prod/encryption-key",       "32-byte AES key for AesGcmEncryptor (PII at rest)", "Base64 plain string"),
            ("vastusetu/prod/jwt-private-key",      "RSA-4096 PEM. ONLY on auth gateway.", "PEM plain string"),
            ("vastusetu/prod/jwt-public-key",       "RSA-4096 public key. On every gateway.", "PEM plain string"),
            ("vastusetu/prod/razorpay-key-id",      "Razorpay live key ID (rzp_live_*)", "Plain string"),
            ("vastusetu/prod/razorpay-key-secret",  "Razorpay live key secret", "Plain string"),
            ("vastusetu/prod/razorpay-webhook-secret","Webhook HMAC secret",   "Plain string"),
            ("vastusetu/prod/apisetu-key",          "APISetu API key (KYC)",  "Plain string"),
            ("vastusetu/prod/google-maps-key",      "Google Maps API key",    "Plain string"),
            ("vastusetu/prod/openai-key",           "OpenAI API key (chatbot)", "Plain string"),
            ("vastusetu/prod/fcm-server-key",       "Firebase Cloud Messaging server key (Android push)", "Plain string"),
            ("vastusetu/prod/apns-key-p8",          "Apple Push .p8 key file (iOS push)", "Base64-encoded .p8"),
        ],
        header=["Secret name", "Purpose", "Format"],
    )
    P("Create each:", italic=True)
    code_block(
        "aws secretsmanager create-secret \\\n"
        "    --name vastusetu/prod/encryption-key \\\n"
        "    --description \"AES-256 PII encryption key for AesGcmEncryptor\" \\\n"
        "    --secret-string \"$(openssl rand -base64 32)\""
    )

    page_break()


# ═══════════════════════════════════════════════════════════════════════
# PART VI — ECR
# ═══════════════════════════════════════════════════════════════════════

def part6_ecr():
    H1("Part VI — ECR — Container Registry Setup")
    P("ECR (Elastic Container Registry) holds your Docker images. Each image "
      "has its own repository.")

    H2("6.1  Create One Repository per Service")
    P("Twelve repos: 11 gateways + the website. Names follow the pattern "
      "vastusetu/<component>.")
    code_block(
        "for repo in \\\n"
        "    vastusetu/vs-user-gateway \\\n"
        "    vastusetu/vs-authentication-gateway \\\n"
        "    vastusetu/vs-property-gateway \\\n"
        "    vastusetu/vs-navigation-gateway \\\n"
        "    vastusetu/vs-payment-gateway \\\n"
        "    vastusetu/vs-customer-service-gateway \\\n"
        "    vastusetu/vs-reward-gateway \\\n"
        "    vastusetu/vs-admin-gateway \\\n"
        "    vastusetu/vs-admin-reporting-gateway \\\n"
        "    vastusetu/vs-advertising-gateway \\\n"
        "    vastusetu/vs-property-fetcher-job \\\n"
        "    vastusetu/website; do\n"
        "  aws ecr create-repository \\\n"
        "      --repository-name \"$repo\" \\\n"
        "      --region ap-south-1 \\\n"
        "      --image-scanning-configuration scanOnPush=true \\\n"
        "      --encryption-configuration encryptionType=AES256 \\\n"
        "      --tags Key=Project,Value=VastuSetu Key=ManagedBy,Value=manual\n"
        "done"
    )

    H2("6.2  Lifecycle Policies — Keep Costs Down")
    P("ECR charges $0.10 per GB-month. Without a lifecycle policy, every "
      "release lingers forever. Apply this policy to every repo:")
    code_block(
        "cat > /tmp/ecr-lifecycle.json <<'EOF'\n"
        "{\n"
        "  \"rules\": [{\n"
        "    \"rulePriority\": 1,\n"
        "    \"description\": \"Keep last 30 tagged images\",\n"
        "    \"selection\": {\n"
        "      \"tagStatus\": \"tagged\",\n"
        "      \"tagPrefixList\": [\"v\"],\n"
        "      \"countType\": \"imageCountMoreThan\",\n"
        "      \"countNumber\": 30\n"
        "    },\n"
        "    \"action\": { \"type\": \"expire\" }\n"
        "  }, {\n"
        "    \"rulePriority\": 2,\n"
        "    \"description\": \"Delete untagged images after 7 days\",\n"
        "    \"selection\": {\n"
        "      \"tagStatus\": \"untagged\",\n"
        "      \"countType\": \"sinceImagePushed\",\n"
        "      \"countUnit\": \"days\",\n"
        "      \"countNumber\": 7\n"
        "    },\n"
        "    \"action\": { \"type\": \"expire\" }\n"
        "  }]\n"
        "}\n"
        "EOF\n\n"
        "for repo in $(aws ecr describe-repositories \\\n"
        "    --query 'repositories[?starts_with(repositoryName, `vastusetu/`)].repositoryName' \\\n"
        "    --output text); do\n"
        "  aws ecr put-lifecycle-policy \\\n"
        "      --repository-name \"$repo\" \\\n"
        "      --lifecycle-policy-text file:///tmp/ecr-lifecycle.json\n"
        "done"
    )

    H2("6.3  First Manual Push — Verify the Path")
    P("Before automating via CI, prove the local build → ECR push path works "
      "with one gateway.")
    code_block(
        "# Set env\n"
        "export AWS_REGION=ap-south-1\n"
        "export AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)\n"
        "export ECR=${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com\n\n"
        "# 1. Build the JAR\n"
        "cd backend\n"
        "mvn -pl vs-user-gateway -am package -DskipTests\n\n"
        "# 2. Build the Docker image\n"
        "cd vs-user-gateway\n"
        "docker build -t vastusetu/vs-user-gateway:v0.1.0 .\n\n"
        "# 3. Tag with the ECR URL\n"
        "docker tag vastusetu/vs-user-gateway:v0.1.0 \\\n"
        "    ${ECR}/vastusetu/vs-user-gateway:v0.1.0\n"
        "docker tag vastusetu/vs-user-gateway:v0.1.0 \\\n"
        "    ${ECR}/vastusetu/vs-user-gateway:latest\n\n"
        "# 4. Authenticate Docker to ECR (12-hour token)\n"
        "aws ecr get-login-password --region ${AWS_REGION} | \\\n"
        "    docker login --username AWS --password-stdin ${ECR}\n\n"
        "# 5. Push\n"
        "docker push ${ECR}/vastusetu/vs-user-gateway:v0.1.0\n"
        "docker push ${ECR}/vastusetu/vs-user-gateway:latest\n\n"
        "# 6. Verify\n"
        "aws ecr list-images --repository-name vastusetu/vs-user-gateway"
    )

    NOTE("On Apple Silicon (M1/M2/M3 Mac) the local docker build defaults to "
         "linux/arm64. Fargate runs linux/amd64. Build with "
         "`docker buildx build --platform=linux/amd64 -t ... .` so the image "
         "actually runs on Fargate. The CI workflow does this automatically.")

    H2("6.4  Per-Service Image Tagging Convention")
    P("Each release tag `vMAJOR.MINOR.PATCH` produces:")
    bullet("ECR tag MAJOR.MINOR.PATCH — immutable")
    bullet("ECR tag latest — moves to the newest release")
    P("ECS task definitions reference the immutable tag (never `latest`) so "
      "rollbacks are deterministic.")

    page_break()


# ═══════════════════════════════════════════════════════════════════════
# PART VII — ECS CLUSTER + TASK DEFINITIONS
# ═══════════════════════════════════════════════════════════════════════

def part7_ecs_cluster():
    H1("Part VII — ECS Fargate Cluster + Task Definitions")
    P("ECS = Elastic Container Service. Fargate = the serverless launch type "
      "(no EC2 to manage). One cluster per environment.")

    H2("7.1  Create the Cluster")
    code_block(
        "aws ecs create-cluster \\\n"
        "    --cluster-name vastusetu-prod \\\n"
        "    --capacity-providers FARGATE FARGATE_SPOT \\\n"
        "    --default-capacity-provider-strategy capacityProvider=FARGATE,weight=1,base=1 \\\n"
        "    --tags key=Project,value=VastuSetu key=Environment,value=prod\n\n"
        "# For dev/staging, use FARGATE_SPOT for ~70% cost savings\n"
        "aws ecs create-cluster \\\n"
        "    --cluster-name vastusetu-dev \\\n"
        "    --capacity-providers FARGATE_SPOT \\\n"
        "    --default-capacity-provider-strategy capacityProvider=FARGATE_SPOT,weight=1"
    )

    H2("7.2  ECS Task Execution Role")
    P("This role lets ECS pull images from ECR, fetch secrets from Secrets "
      "Manager, and write logs to CloudWatch. ONE role shared across all "
      "tasks.")
    code_block(
        "cat > /tmp/ecs-trust.json <<'EOF'\n"
        "{\n"
        "  \"Version\": \"2012-10-17\",\n"
        "  \"Statement\": [{\n"
        "    \"Effect\": \"Allow\",\n"
        "    \"Principal\": { \"Service\": \"ecs-tasks.amazonaws.com\" },\n"
        "    \"Action\": \"sts:AssumeRole\"\n"
        "  }]\n"
        "}\n"
        "EOF\n\n"
        "aws iam create-role \\\n"
        "    --role-name vastusetu-ecs-task-execution \\\n"
        "    --assume-role-policy-document file:///tmp/ecs-trust.json\n\n"
        "aws iam attach-role-policy \\\n"
        "    --role-name vastusetu-ecs-task-execution \\\n"
        "    --policy-arn arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy\n\n"
        "# Add Secrets Manager permissions for vastusetu/* secrets\n"
        "cat > /tmp/secrets-read.json <<EOF\n"
        "{\n"
        "  \"Version\": \"2012-10-17\",\n"
        "  \"Statement\": [{\n"
        "    \"Effect\": \"Allow\",\n"
        "    \"Action\": [\"secretsmanager:GetSecretValue\"],\n"
        "    \"Resource\": \"arn:aws:secretsmanager:ap-south-1:${AWS_ACCOUNT_ID}:secret:vastusetu/*\"\n"
        "  }]\n"
        "}\n"
        "EOF\n"
        "aws iam put-role-policy \\\n"
        "    --role-name vastusetu-ecs-task-execution \\\n"
        "    --policy-name read-vastusetu-secrets \\\n"
        "    --policy-document file:///tmp/secrets-read.json"
    )

    H2("7.3  Per-Gateway Task Role")
    P("Each gateway gets its own task role — used for fine-grained AWS API "
      "access (e.g., vs-payment-gateway can read razorpay-* secrets but "
      "vs-user-gateway cannot). Less critical for now since tasks mostly "
      "talk to managed databases by password.")

    H2("7.4  CloudWatch Log Groups")
    P("Each service gets its own log group with 30-day retention.")
    code_block(
        "for gw in vs-user-gateway vs-authentication-gateway vs-property-gateway \\\n"
        "          vs-navigation-gateway vs-payment-gateway vs-customer-service-gateway \\\n"
        "          vs-reward-gateway vs-admin-gateway vs-admin-reporting-gateway \\\n"
        "          vs-advertising-gateway vs-property-fetcher-job website; do\n"
        "  aws logs create-log-group \\\n"
        "      --log-group-name \"/ecs/vastusetu/$gw\" \\\n"
        "      --tags Project=VastuSetu,Environment=prod\n"
        "  aws logs put-retention-policy \\\n"
        "      --log-group-name \"/ecs/vastusetu/$gw\" \\\n"
        "      --retention-in-days 30\n"
        "done"
    )

    H2("7.5  Task Definition Template")
    P("Save this as infrastructure/ecs/_template.json. Each gateway "
      "specializes from it.")
    code_block(
        "{\n"
        "  \"family\": \"vastusetu-<GATEWAY>\",\n"
        "  \"executionRoleArn\": \"arn:aws:iam::<ACCOUNT>:role/vastusetu-ecs-task-execution\",\n"
        "  \"taskRoleArn\":     \"arn:aws:iam::<ACCOUNT>:role/vastusetu-ecs-task-<GATEWAY>\",\n"
        "  \"networkMode\": \"awsvpc\",\n"
        "  \"requiresCompatibilities\": [\"FARGATE\"],\n"
        "  \"cpu\":    \"1024\",\n"
        "  \"memory\": \"2048\",\n"
        "  \"runtimePlatform\": {\n"
        "    \"cpuArchitecture\": \"X86_64\",\n"
        "    \"operatingSystemFamily\": \"LINUX\"\n"
        "  },\n"
        "  \"containerDefinitions\": [{\n"
        "    \"name\":  \"<GATEWAY>\",\n"
        "    \"image\": \"<ACCOUNT>.dkr.ecr.ap-south-1.amazonaws.com/vastusetu/<GATEWAY>:<VERSION>\",\n"
        "    \"essential\": true,\n"
        "    \"portMappings\": [\n"
        "      { \"containerPort\": <SERVICE_PORT>, \"protocol\": \"tcp\" },\n"
        "      { \"containerPort\": <MGMT_PORT>,    \"protocol\": \"tcp\" }\n"
        "    ],\n"
        "    \"environment\": [\n"
        "      { \"name\": \"SPRING_PROFILES_ACTIVE\", \"value\": \"prod\" },\n"
        "      { \"name\": \"JAVA_OPTS\", \"value\": \"-XX:MaxRAMPercentage=75 -XX:+UseG1GC\" },\n"
        "      { \"name\": \"DB_URL\",        \"value\": \"jdbc:mysql://<aurora-writer>:3306/<schema>?useSSL=true\" },\n"
        "      { \"name\": \"DB_USER\",       \"value\": \"vastusetu_admin\" },\n"
        "      { \"name\": \"REDIS_HOST\",    \"value\": \"<elasticache-endpoint>\" },\n"
        "      { \"name\": \"KAFKA_BOOTSTRAP_SERVERS\", \"value\": \"<msk-endpoint>:9098\" }\n"
        "    ],\n"
        "    \"secrets\": [\n"
        "      { \"name\": \"DB_PASSWORD\",                \"valueFrom\": \"arn:aws:secretsmanager:ap-south-1:<ACCOUNT>:secret:vastusetu/prod/db-password:password::\" },\n"
        "      { \"name\": \"REDIS_PASSWORD\",             \"valueFrom\": \"arn:aws:secretsmanager:ap-south-1:<ACCOUNT>:secret:vastusetu/prod/redis-password\" },\n"
        "      { \"name\": \"VASTUSETU_DATA_ENCRYPTION_KEY\", \"valueFrom\": \"arn:aws:secretsmanager:ap-south-1:<ACCOUNT>:secret:vastusetu/prod/encryption-key\" }\n"
        "    ],\n"
        "    \"logConfiguration\": {\n"
        "      \"logDriver\": \"awslogs\",\n"
        "      \"options\": {\n"
        "        \"awslogs-group\":         \"/ecs/vastusetu/<GATEWAY>\",\n"
        "        \"awslogs-region\":        \"ap-south-1\",\n"
        "        \"awslogs-stream-prefix\": \"ecs\"\n"
        "      }\n"
        "    },\n"
        "    \"healthCheck\": {\n"
        "      \"command\": [\"CMD-SHELL\", \"curl -f http://localhost:<MGMT_PORT>/actuator/health || exit 1\"],\n"
        "      \"interval\": 30, \"timeout\": 5, \"retries\": 3, \"startPeriod\": 60\n"
        "    }\n"
        "  }]\n"
        "}",
        lang="json"
    )

    page_break()


# ═══════════════════════════════════════════════════════════════════════
# PART VIII — PER-GATEWAY ECS DEPLOYMENT
# ═══════════════════════════════════════════════════════════════════════

def part8_per_gateway():
    H1("Part VIII — ECS Services — Per-Gateway Deployment")
    P("This part walks through deploying each of the 11 backend services "
      "plus the website. The procedure is the same for every gateway — only "
      "the ports, schema name, and resource sizing change.")

    H2("8.1  Generic Procedure (run for each gateway)")
    step(1, "Substitute placeholders in the task definition template",
         "Use the table in §8.13 to fill in <GATEWAY>, <SERVICE_PORT>, "
         "<MGMT_PORT>, <SCHEMA>, <CPU>, <MEM>.")
    step(2, "Register the task definition",
         "aws ecs register-task-definition --cli-input-json file://taskdef.json")
    step(3, "Create the target group (one per service)",
         "aws elbv2 create-target-group --name <gateway>-tg --vpc-id <VPC> ...")
    step(4, "Create the ALB listener rule",
         "Path-based routing — see §4.5 for the path → target group map.")
    step(5, "Create the ECS service",
         "aws ecs create-service --cluster vastusetu-prod --service-name <gateway> ...")
    step(6, "Wait for service stability",
         "aws ecs wait services-stable --cluster vastusetu-prod --services <gateway>")
    step(7, "Verify health endpoint",
         "curl https://api.vastusetu.in/<path>/actuator/health")

    H2("8.2  Per-Gateway Reference Table")
    P("Resource sizing by gateway (initial; tune based on CloudWatch metrics):")
    four_col_table(
        rows=[
            ("vs-user-gateway",                "8101 / 9101", "1 vCPU / 2 GB", "2 (HA)"),
            ("vs-authentication-gateway",      "8102 / 9102", "1 vCPU / 2 GB", "3 (high traffic)"),
            ("vs-property-gateway",            "8103 / 9103", "2 vCPU / 4 GB", "3 (high traffic)"),
            ("vs-navigation-gateway",          "8104 / 9104", "0.5 vCPU / 1 GB", "2"),
            ("vs-payment-gateway",             "8105 / 9105", "1 vCPU / 2 GB", "2 (HA + idempotency)"),
            ("vs-customer-service-gateway",    "8106 / 9106", "1 vCPU / 2 GB", "2"),
            ("vs-reward-gateway",              "8107 / 9107", "0.5 vCPU / 1 GB", "1 (low traffic)"),
            ("vs-admin-gateway",               "8108 / 9108", "0.5 vCPU / 1 GB", "1 (internal use)"),
            ("vs-admin-reporting-gateway",     "8109 / 9109", "1 vCPU / 4 GB", "1 (memory-heavy reports)"),
            ("vs-advertising-gateway",         "8110 / 9110", "0.5 vCPU / 1 GB", "1"),
            ("vs-property-fetcher-job",        "8111 / 9111", "1 vCPU / 2 GB", "scheduled task — desired=0"),
            ("website",                        "3000 / —",    "0.5 vCPU / 1 GB", "2 (HA)"),
        ],
        header=["Service",  "App / Mgmt port", "CPU / Memory", "Desired count"],
    )

    H2("8.3  Walked-through Example: vs-user-gateway")
    P("All other gateways follow the same pattern with values from §8.2.")

    H3("8.3.1  Create target group")
    code_block(
        "aws elbv2 create-target-group \\\n"
        "    --name vs-user-gateway-tg \\\n"
        "    --protocol HTTP --port 8101 \\\n"
        "    --vpc-id <VPC_ID> \\\n"
        "    --target-type ip \\\n"
        "    --health-check-protocol HTTP \\\n"
        "    --health-check-port 9101 \\\n"
        "    --health-check-path /actuator/health \\\n"
        "    --health-check-interval-seconds 30 \\\n"
        "    --healthy-threshold-count 2 \\\n"
        "    --unhealthy-threshold-count 3 \\\n"
        "    --matcher HttpCode=200 \\\n"
        "    --tags Key=Project,Value=VastuSetu Key=Service,Value=vs-user-gateway"
    )

    H3("8.3.2  Add ALB listener rule")
    code_block(
        "TG_ARN=$(aws elbv2 describe-target-groups --names vs-user-gateway-tg \\\n"
        "    --query 'TargetGroups[0].TargetGroupArn' --output text)\n"
        "LISTENER_ARN=$(aws elbv2 describe-listeners --load-balancer-arn <ALB_ARN> \\\n"
        "    --query 'Listeners[?Port==`443`].ListenerArn' --output text)\n\n"
        "aws elbv2 create-rule \\\n"
        "    --listener-arn $LISTENER_ARN \\\n"
        "    --priority 100 \\\n"
        "    --conditions '[{\"Field\":\"path-pattern\",\"Values\":[\"/users/*\"]}]' \\\n"
        "    --actions \"Type=forward,TargetGroupArn=$TG_ARN\""
    )

    H3("8.3.3  Register task definition")
    code_block(
        "# Use the template in §7.5 with these substitutions:\n"
        "#   <GATEWAY>     = vs-user-gateway\n"
        "#   <SERVICE_PORT>= 8101\n"
        "#   <MGMT_PORT>   = 9101\n"
        "#   <schema>      = vs_user\n"
        "#   <VERSION>     = 1.0.0\n\n"
        "aws ecs register-task-definition \\\n"
        "    --cli-input-json file://infrastructure/ecs/vs-user-gateway-taskdef.json"
    )

    H3("8.3.4  Create ECS service")
    code_block(
        "aws ecs create-service \\\n"
        "    --cluster vastusetu-prod \\\n"
        "    --service-name vs-user-gateway \\\n"
        "    --task-definition vastusetu-vs-user-gateway:1 \\\n"
        "    --desired-count 2 \\\n"
        "    --launch-type FARGATE \\\n"
        "    --network-configuration \"awsvpcConfiguration={\n"
        "        subnets=[<private_subnet_a>,<private_subnet_b>],\n"
        "        securityGroups=[<ecs_tasks_sg>],\n"
        "        assignPublicIp=DISABLED\n"
        "      }\" \\\n"
        "    --load-balancers \"targetGroupArn=$TG_ARN,containerName=vs-user-gateway,containerPort=8101\" \\\n"
        "    --health-check-grace-period-seconds 90 \\\n"
        "    --deployment-configuration \"deploymentCircuitBreaker={enable=true,rollback=true},maximumPercent=200,minimumHealthyPercent=100\" \\\n"
        "    --enable-execute-command"
    )

    H3("8.3.5  Verify")
    code_block(
        "# Wait for stable\n"
        "aws ecs wait services-stable --cluster vastusetu-prod --services vs-user-gateway\n\n"
        "# Check\n"
        "aws ecs describe-services --cluster vastusetu-prod --services vs-user-gateway \\\n"
        "    --query 'services[0].{Running:runningCount,Desired:desiredCount,TaskDef:taskDefinition}'\n\n"
        "# Hit health\n"
        "curl https://api.vastusetu.in/users/actuator/health\n"
        "# Expected: {\"status\":\"UP\",...}"
    )

    H2("8.4–8.13  Repeat for Each Service")
    P("For brevity, only vs-user-gateway is fully expanded above. For each "
      "additional gateway, repeat §8.3.1 through §8.3.5 with values from "
      "§8.2. The key differences:")
    bullet("Increment listener rule priority (100, 110, 120, ...)")
    bullet("Update path-pattern (/users/*, /auth/*, /properties/*, etc.)")
    bullet("Update CPU/memory and desired count per §8.2")
    bullet("vs-property-fetcher-job is a SCHEDULED task — see §8.12")
    bullet("Website does not need /actuator/health — health-check path is /")

    H2("8.12  vs-property-fetcher-job — Scheduled Task")
    P("This is a background batch job, not a long-running service. Use ECS "
      "scheduled tasks via EventBridge:")
    code_block(
        "# Create scheduled rule (every 6 hours)\n"
        "aws events put-rule \\\n"
        "    --name vastusetu-property-fetcher-schedule \\\n"
        "    --schedule-expression \"rate(6 hours)\" \\\n"
        "    --state ENABLED\n\n"
        "# Wire it to the ECS task\n"
        "aws events put-targets --rule vastusetu-property-fetcher-schedule \\\n"
        "    --targets '[{\n"
        "      \"Id\": \"1\",\n"
        "      \"Arn\": \"arn:aws:ecs:ap-south-1:<ACCOUNT>:cluster/vastusetu-prod\",\n"
        "      \"RoleArn\": \"arn:aws:iam::<ACCOUNT>:role/vastusetu-property-fetcher-job\",\n"
        "      \"EcsParameters\": {\n"
        "        \"TaskDefinitionArn\": \"arn:aws:ecs:...:task-definition/vastusetu-vs-property-fetcher-job\",\n"
        "        \"LaunchType\": \"FARGATE\",\n"
        "        \"NetworkConfiguration\": {\n"
        "          \"awsvpcConfiguration\": {\n"
        "            \"Subnets\": [\"<private_a>\",\"<private_b>\"],\n"
        "            \"SecurityGroups\": [\"<ecs_tasks_sg>\"],\n"
        "            \"AssignPublicIp\": \"DISABLED\"\n"
        "          }\n"
        "        }\n"
        "      }\n"
        "    }]'"
    )

    H2("8.14  Website Deployment")
    P("The Next.js website is just another ECS service, but its ALB rule is "
      "the default rule (no path prefix) and it uses port 3000.")

    H2("8.15  Wire CI to Auto-Deploy")
    P("Add this job to the bottom of release-backend.yml so a git tag "
      "triggers ECR push → ECS deploy:")
    code_block(
        "  deploy-to-ecs:\n"
        "    name: Deploy ${{ matrix.gateway }} to ECS\n"
        "    runs-on: ubuntu-latest\n"
        "    needs: build-and-push\n"
        "    strategy:\n"
        "      matrix:\n"
        "        gateway:\n"
        "          - vs-user-gateway\n"
        "          - vs-authentication-gateway\n"
        "          # ... add the rest as their task defs are created\n"
        "    steps:\n"
        "      - uses: actions/checkout@v4\n"
        "      - name: Configure AWS credentials (OIDC)\n"
        "        uses: aws-actions/configure-aws-credentials@v4\n"
        "        with:\n"
        "          role-to-assume: ${{ secrets.AWS_GHA_ROLE_ARN }}\n"
        "          aws-region: ap-south-1\n"
        "      - name: Render task definition with new image tag\n"
        "        id: taskdef\n"
        "        uses: aws-actions/amazon-ecs-render-task-definition@v1\n"
        "        with:\n"
        "          task-definition: infrastructure/ecs/${{ matrix.gateway }}-taskdef.json\n"
        "          container-name: ${{ matrix.gateway }}\n"
        "          image: ${{ secrets.AWS_ACCOUNT_ID }}.dkr.ecr.ap-south-1.amazonaws.com/vastusetu/${{ matrix.gateway }}:${{ needs.resolve-version.outputs.version }}\n"
        "      - name: Deploy to ECS service\n"
        "        uses: aws-actions/amazon-ecs-deploy-task-definition@v1\n"
        "        with:\n"
        "          task-definition: ${{ steps.taskdef.outputs.task-definition }}\n"
        "          service: ${{ matrix.gateway }}\n"
        "          cluster: vastusetu-prod\n"
        "          wait-for-service-stability: true",
        lang="yaml"
    )

    page_break()


# ═══════════════════════════════════════════════════════════════════════
# PART IX — DOMAIN & TLS
# ═══════════════════════════════════════════════════════════════════════

def part9_domain():
    H1("Part IX — Domain & TLS — Route 53 + ACM (vastusetu.in)")
    P("Final step before launch: pointing www.vastusetu.in at the ALB and "
      "issuing TLS certificates. Domains are registered through GoDaddy or "
      "AWS Route 53 — pick one, transfer DNS to Route 53 either way.")

    H2("9.1  Domain Registration")
    P("If you haven't yet:")
    step(1, "Buy vastusetu.in",
         "Through https://registry.amazon.in/ (Route 53 supports .in directly), "
         "GoDaddy, or any registrar. ~₹699/year for .in.")
    step(2, "Buy companion domains",
         "vastusetu.com (.com), vastusetu.app (Google's secure-by-default TLD; "
         "perfect for the mobile API). Register all three; redirect "
         ".com → .in if .in is canonical.")

    H2("9.2  Create the Route 53 Hosted Zone")
    code_block(
        "aws route53 create-hosted-zone \\\n"
        "    --name vastusetu.in \\\n"
        "    --caller-reference \"vastusetu-prod-$(date +%s)\" \\\n"
        "    --hosted-zone-config \"Comment=VastuSetu prod,PrivateZone=false\""
    )
    P("Note the four NS (name-server) records returned. If your registrar "
      "isn't Route 53, point the registrar's nameservers at these.")

    H2("9.3  Update Registrar Nameservers")
    P("If you registered through GoDaddy or another registrar:")
    step(1, "Log in to your registrar's control panel", "")
    step(2, "Find DNS / Nameservers settings for vastusetu.in", "")
    step(3, "Replace the default nameservers with the four returned by Route 53",
         "Example: ns-123.awsdns-44.com, ns-456.awsdns-77.net, etc.")
    step(4, "Save and wait for propagation",
         "Up to 48 hours, usually < 1 hour. Verify with: dig NS vastusetu.in")

    H2("9.4  Request ACM TLS Certificate")
    P("You need an ACM certificate for vastusetu.in + *.vastusetu.in. ACM "
      "issues these for free, and they auto-renew.")
    code_block(
        "# Request the certificate (ap-south-1 — the ALB's region)\n"
        "aws acm request-certificate \\\n"
        "    --domain-name vastusetu.in \\\n"
        "    --subject-alternative-names \"*.vastusetu.in\" \\\n"
        "    --validation-method DNS \\\n"
        "    --region ap-south-1 \\\n"
        "    --tags Key=Project,Value=VastuSetu Key=Environment,Value=prod"
    )
    P("ACM returns a certificate ARN and DNS validation records. Grab them:")
    code_block(
        "CERT_ARN=arn:aws:acm:ap-south-1:<ACCOUNT>:certificate/...\n\n"
        "aws acm describe-certificate --certificate-arn $CERT_ARN \\\n"
        "    --query 'Certificate.DomainValidationOptions[].ResourceRecord'\n\n"
        "# Returns CNAME records like:\n"
        "# Name:  _abc123.vastusetu.in\n"
        "# Value: _xyz456.acm-validations.aws"
    )
    P("Add the CNAMEs to Route 53 hosted zone:")
    code_block(
        "cat > /tmp/dns-validation.json <<EOF\n"
        "{\n"
        "  \"Comment\": \"ACM DNS validation for vastusetu.in\",\n"
        "  \"Changes\": [{\n"
        "    \"Action\": \"UPSERT\",\n"
        "    \"ResourceRecordSet\": {\n"
        "      \"Name\": \"_abc123.vastusetu.in.\",\n"
        "      \"Type\": \"CNAME\",\n"
        "      \"TTL\": 300,\n"
        "      \"ResourceRecords\": [{\"Value\": \"_xyz456.acm-validations.aws.\"}]\n"
        "    }\n"
        "  }]\n"
        "}\n"
        "EOF\n\n"
        "aws route53 change-resource-record-sets \\\n"
        "    --hosted-zone-id <ZONE_ID> \\\n"
        "    --change-batch file:///tmp/dns-validation.json"
    )
    P("ACM auto-validates within ~5 minutes. Verify:")
    code_block(
        "aws acm describe-certificate --certificate-arn $CERT_ARN \\\n"
        "    --query 'Certificate.Status'\n"
        "# Should be: \"ISSUED\""
    )

    H2("9.5  Attach Certificate to ALB Listener")
    code_block(
        "# Add HTTPS:443 listener (only HTTP:80 currently exists)\n"
        "aws elbv2 create-listener \\\n"
        "    --load-balancer-arn <ALB_ARN> \\\n"
        "    --protocol HTTPS --port 443 \\\n"
        "    --ssl-policy ELBSecurityPolicy-TLS13-1-2-2021-06 \\\n"
        "    --certificates CertificateArn=$CERT_ARN \\\n"
        "    --default-actions \"Type=fixed-response,FixedResponseConfig={ContentType=text/plain,MessageBody='OK',StatusCode=200}\"\n\n"
        "# Update HTTP:80 listener to redirect to HTTPS\n"
        "aws elbv2 modify-listener \\\n"
        "    --listener-arn <HTTP_LISTENER_ARN> \\\n"
        "    --default-actions \"Type=redirect,RedirectConfig={Protocol=HTTPS,Port=443,StatusCode=HTTP_301}\""
    )

    H2("9.6  Point DNS at the ALB")
    P("Two A-records (Aliases) — one for www.vastusetu.in (website) and one "
      "for api.vastusetu.in (gateways). Both point to the same ALB; the ALB "
      "sends traffic to the right service via path rules and Host header.")
    code_block(
        "ALB_DNS=$(aws elbv2 describe-load-balancers --names vastusetu-prod-alb \\\n"
        "    --query 'LoadBalancers[0].DNSName' --output text)\n"
        "ALB_ZONE=$(aws elbv2 describe-load-balancers --names vastusetu-prod-alb \\\n"
        "    --query 'LoadBalancers[0].CanonicalHostedZoneId' --output text)\n\n"
        "cat > /tmp/dns-records.json <<EOF\n"
        "{\n"
        "  \"Comment\": \"Point apex + www + api at ALB\",\n"
        "  \"Changes\": [\n"
        "    {\n"
        "      \"Action\": \"UPSERT\",\n"
        "      \"ResourceRecordSet\": {\n"
        "        \"Name\": \"vastusetu.in.\",\n"
        "        \"Type\": \"A\",\n"
        "        \"AliasTarget\": {\n"
        "          \"HostedZoneId\":         \"$ALB_ZONE\",\n"
        "          \"DNSName\":              \"$ALB_DNS\",\n"
        "          \"EvaluateTargetHealth\": true\n"
        "        }\n"
        "      }\n"
        "    },\n"
        "    {\n"
        "      \"Action\": \"UPSERT\",\n"
        "      \"ResourceRecordSet\": {\n"
        "        \"Name\": \"www.vastusetu.in.\",\n"
        "        \"Type\": \"A\",\n"
        "        \"AliasTarget\": {\n"
        "          \"HostedZoneId\":         \"$ALB_ZONE\",\n"
        "          \"DNSName\":              \"$ALB_DNS\",\n"
        "          \"EvaluateTargetHealth\": true\n"
        "        }\n"
        "      }\n"
        "    },\n"
        "    {\n"
        "      \"Action\": \"UPSERT\",\n"
        "      \"ResourceRecordSet\": {\n"
        "        \"Name\": \"api.vastusetu.in.\",\n"
        "        \"Type\": \"A\",\n"
        "        \"AliasTarget\": {\n"
        "          \"HostedZoneId\":         \"$ALB_ZONE\",\n"
        "          \"DNSName\":              \"$ALB_DNS\",\n"
        "          \"EvaluateTargetHealth\": true\n"
        "        }\n"
        "      }\n"
        "    }\n"
        "  ]\n"
        "}\n"
        "EOF\n\n"
        "aws route53 change-resource-record-sets \\\n"
        "    --hosted-zone-id <ZONE_ID> \\\n"
        "    --change-batch file:///tmp/dns-records.json"
    )

    H2("9.7  Verify End-to-End")
    code_block(
        "# DNS resolution\n"
        "dig www.vastusetu.in +short\n"
        "dig api.vastusetu.in +short\n\n"
        "# TLS\n"
        "openssl s_client -connect www.vastusetu.in:443 -servername www.vastusetu.in </dev/null 2>/dev/null | \\\n"
        "    openssl x509 -noout -subject -dates\n\n"
        "# Hit the website\n"
        "curl -I https://www.vastusetu.in\n"
        "# HTTP/2 200\n\n"
        "# Hit a gateway\n"
        "curl https://api.vastusetu.in/users/actuator/health"
    )

    H2("9.8  Email Setup (Optional but Recommended)")
    P("Register MX records so emails to @vastusetu.in work. Use Google "
      "Workspace ($6/user/month) or Microsoft 365 Business Basic.")
    code_block(
        "# Google Workspace MX records — example\n"
        "aws route53 change-resource-record-sets --hosted-zone-id <ZONE_ID> \\\n"
        "    --change-batch '{\n"
        "      \"Changes\": [{\n"
        "        \"Action\": \"UPSERT\",\n"
        "        \"ResourceRecordSet\": {\n"
        "          \"Name\": \"vastusetu.in.\",\n"
        "          \"Type\": \"MX\",\n"
        "          \"TTL\": 3600,\n"
        "          \"ResourceRecords\": [\n"
        "            {\"Value\": \"1 ASPMX.L.GOOGLE.COM.\"},\n"
        "            {\"Value\": \"5 ALT1.ASPMX.L.GOOGLE.COM.\"},\n"
        "            {\"Value\": \"5 ALT2.ASPMX.L.GOOGLE.COM.\"},\n"
        "            {\"Value\": \"10 ALT3.ASPMX.L.GOOGLE.COM.\"},\n"
        "            {\"Value\": \"10 ALT4.ASPMX.L.GOOGLE.COM.\"}\n"
        "          ]\n"
        "        }\n"
        "      }]\n"
        "    }'"
    )
    P("Also configure SPF, DKIM, and DMARC TXT records — Google Admin "
      "console walks you through these.")

    page_break()


# ═══════════════════════════════════════════════════════════════════════
# PART X — ANDROID + GOOGLE PLAY
# ═══════════════════════════════════════════════════════════════════════

def part10_android():
    H1("Part X — Android Build & Google Play Console")
    P("This part covers everything from your first signed APK to a "
      "live-on-Play-Store app: Google Play Console enrollment, signing, "
      "build commands, app listing, and the staged rollout from internal "
      "testing to production.")

    H2("10.1  Google Play Developer Account")
    step(1, "Sign up at https://play.google.com/console/signup",
         "Use a corporate Google account (e.g., publishing@vastusetu.com). "
         "DO NOT use a personal Gmail — if that account dies, your apps die.")
    step(2, "Pay the one-time $25 USD fee",
         "Credit card. Google charges only once per developer account, ever.")
    step(3, "Choose 'Organization' account type (recommended)",
         "Unlocks team access and is what users expect to see on the listing. "
         "Requires DUNS number for verification — apply at "
         "https://www.dnb.com/duns-number.html (free, takes 30 days).")
    step(4, "Verify your identity",
         "Google will request a government ID and verify the company. "
         "Plan ~3 weeks for organization approval; individual approval is "
         "near-instant.")
    step(5, "Add team members",
         "Console → Users and permissions → Invite users. Roles: Admin, "
         "Release manager, Marketing manager, View only.")

    WARN("If your Play Console account is closed for policy violation, all "
         "your apps are removed AND the $25 fee + email are blacklisted. "
         "Treat the account like production infrastructure.")

    H2("10.2  Generate the Android Signing Keystore")
    P("Every released APK must be signed. The keystore IS your app's "
      "identity — lose it and you cannot publish updates ever again.")
    code_block(
        "# Generate a keystore (do this ONCE, then back up to multiple secure locations)\n"
        "keytool -genkey -v \\\n"
        "    -keystore vastusetu-release.keystore \\\n"
        "    -alias vastusetu \\\n"
        "    -keyalg RSA \\\n"
        "    -keysize 4096 \\\n"
        "    -validity 25000\n\n"
        "# Prompts:\n"
        "#   keystore password:           [generate strong, save in 1Password]\n"
        "#   re-enter password:           [same]\n"
        "#   first/last name:             [VastuSetu PropTech Pvt Ltd]\n"
        "#   organizational unit:         [Mobile]\n"
        "#   organization:                [VastuSetu PropTech Pvt Ltd]\n"
        "#   city:                         [Pune] (or wherever you're incorporated)\n"
        "#   state:                        [Maharashtra]\n"
        "#   country code (2 chars):       [IN]\n"
        "#   key password (alias):         [press Enter to use keystore password]"
    )

    WARN("BACK UP THE KEYSTORE TO AT LEAST THREE LOCATIONS:\n"
         "  1) Encrypted USB drive in a safe\n"
         "  2) Encrypted cloud backup (1Password vault, AWS Secrets Manager)\n"
         "  3) Physical printout of base64-encoded contents in a fireproof safe\n"
         "If you lose this file, you can NEVER ship updates to existing app "
         "users. Google will let you publish a NEW app, but existing installs "
         "will not auto-update.")

    H2("10.3  Enable Play App Signing")
    P("Recommended: let Google manage the upload key while you keep your own "
      "release key. If your release keystore is ever lost, Google can re-sign "
      "your APKs.")
    step(1, "First app upload to Play Console",
         "Console → Create app → Setup → App integrity → enroll in Play App Signing.")
    step(2, "Upload your release.keystore",
         "Console → Setup → App integrity → Upload key → upload your keystore.")
    step(3, "Save the upload key + app signing key fingerprints",
         "Console shows two SHA-256 fingerprints. You'll need them later for "
         "Firebase, Google Sign-In, and SafetyNet integration.")

    H2("10.4  Configure Flutter Signing")
    P("Add the keystore details to mobile/android/key.properties (NOT "
      "committed to git):")
    code_block(
        "# mobile/android/key.properties — gitignored\n"
        "storePassword=<keystore password from §10.2>\n"
        "keyPassword=<key password from §10.2>\n"
        "keyAlias=vastusetu\n"
        "storeFile=../app/release.keystore"
    )
    P("Update mobile/android/app/build.gradle.kts:")
    code_block(
        "// Top of file\n"
        "import java.io.FileInputStream\n"
        "import java.util.Properties\n\n"
        "val keystoreProperties = Properties()\n"
        "val keystorePropertiesFile = rootProject.file(\"key.properties\")\n"
        "if (keystorePropertiesFile.exists()) {\n"
        "    keystoreProperties.load(FileInputStream(keystorePropertiesFile))\n"
        "}\n\n"
        "android {\n"
        "    signingConfigs {\n"
        "        create(\"release\") {\n"
        "            keyAlias     = keystoreProperties[\"keyAlias\"] as String?\n"
        "            keyPassword  = keystoreProperties[\"keyPassword\"] as String?\n"
        "            storeFile    = keystoreProperties[\"storeFile\"]?.let { file(it as String) }\n"
        "            storePassword = keystoreProperties[\"storePassword\"] as String?\n"
        "        }\n"
        "    }\n"
        "    buildTypes {\n"
        "        release {\n"
        "            signingConfig = signingConfigs.getByName(\"release\")\n"
        "            isMinifyEnabled  = true\n"
        "            isShrinkResources = true\n"
        "            proguardFiles(getDefaultProguardFile(\"proguard-android-optimize.txt\"), \"proguard-rules.pro\")\n"
        "        }\n"
        "    }\n"
        "}",
        lang="kotlin"
    )

    H2("10.5  Build APK + AAB Locally")
    code_block(
        "cd mobile\n\n"
        "# Build release APK (for direct distribution / testing)\n"
        "flutter build apk --release \\\n"
        "    --build-name=1.0.0 \\\n"
        "    --build-number=1\n"
        "# Output: build/app/outputs/flutter-apk/app-release.apk  (~25 MB)\n\n"
        "# Build Android App Bundle (.aab) — what Play Store actually wants\n"
        "flutter build appbundle --release \\\n"
        "    --build-name=1.0.0 \\\n"
        "    --build-number=1\n"
        "# Output: build/app/outputs/bundle/release/app-release.aab  (~12 MB)\n\n"
        "# Verify signing\n"
        "jarsigner -verify -verbose -certs \\\n"
        "    build/app/outputs/bundle/release/app-release.aab"
    )

    H2("10.6  Set Up GitHub Secrets for CI Signing")
    P("So the release-mobile.yml workflow can sign builds without your laptop:")
    code_block(
        "# 1. Encode keystore as base64\n"
        "base64 -i mobile/android/app/release.keystore | pbcopy\n"
        "# Add to GitHub secret: ANDROID_KEYSTORE_BASE64\n\n"
        "# 2. Add keystore password\n"
        "# Settings → Secrets → Actions → New: ANDROID_KEYSTORE_PASSWORD = <password>\n\n"
        "# 3. Add key password\n"
        "# Settings → Secrets → Actions → New: ANDROID_KEY_PASSWORD = <key password>\n\n"
        "# 4. Add key alias\n"
        "# Settings → Secrets → Actions → New: ANDROID_KEY_ALIAS = vastusetu"
    )

    H2("10.7  Create the Play Console App Listing")
    H3("10.7.1  App details")
    step(1, "Console → Create app", "")
    step(2, "App name", "VastuSetu — Verified Property Search")
    step(3, "Default language", "English (India) — en-IN")
    step(4, "App or game", "App")
    step(5, "Free or paid", "Free (Razorpay processes premium subscriptions)")
    step(6, "Declarations", "Tick: Comply with Developer Program Policies + US export laws")

    H3("10.7.2  Store listing — required content")
    P("Console → Main store listing. Required to publish:")
    bullet("App name (max 30 chars): \"VastuSetu — Verified Properties\"")
    bullet("Short description (max 80 chars): \"India's trusted real estate platform with RERA-verified listings.\"")
    bullet("Full description (max 4000 chars): elaborate on RERA, KYC verification, fraud detection, builder ratings")
    bullet("App icon: 512×512 PNG, 32-bit alpha — your VastuSetu launcher icon")
    bullet("Feature graphic: 1024×500 PNG (no alpha)")
    bullet("Phone screenshots: 2–8 images, each at least 320px on the short side (provide 1080×1920 portrait)")
    bullet("7-inch tablet screenshots: optional but recommended")
    bullet("10-inch tablet screenshots: optional")
    bullet("Promo video: optional YouTube URL")

    H3("10.7.3  Privacy & data safety")
    P("Required since 2022 — Google verifies you against this disclosure.")
    bullet("Privacy policy URL — host on https://www.vastusetu.in/legal/privacy. Required.")
    bullet("Data Safety questionnaire (under App content → Data safety):\n  - Personal info (name, email, phone): Yes, collected\n  - Financial info: Yes, processed by Razorpay (not stored)\n  - Location: Yes, approximate + precise (with user consent)\n  - Photos: Yes (KYC + property listings)\n  - Files: Yes (KYC documents)\n  - Encryption in transit: Yes\n  - Encryption at rest: Yes\n  - Data deletion request: Yes (DPDP Act requirement)")

    H3("10.7.4  App content questionnaires")
    P("Multiple under App content menu. Complete all:")
    bullet("Content rating — IARC questionnaire. VastuSetu is rated Everyone.")
    bullet("Target audience — 18+")
    bullet("News app — No")
    bullet("COVID-19 contact tracing — No")
    bullet("Data safety (already done above)")
    bullet("Government apps — No")
    bullet("Advertising ID — Yes if you ship ads (we do, via VSAdvertisingGateway, so disclose)")

    H2("10.8  Staged Rollout — Tracks")
    P("Play Console has 4 release tracks. Use them in order: Internal → Closed → Open → Production.")
    three_col_table(
        rows=[
            ("Internal testing",  "Up to 100 testers from your team. Email-based invite list.", "Available within minutes — no review."),
            ("Closed testing",    "Up to thousands of testers. Email lists or Google Groups.", "Optional Google review (~1 day)."),
            ("Open testing",      "Anyone with opt-in URL can install. Public beta.",          "Light review (~1–2 days)."),
            ("Production",        "Live on the Store for everyone.",                            "Full review. First time: 7 days. Updates: 1–3 days."),
        ],
        header=["Track", "Who can install", "Review time"],
    )

    H2("10.9  First Production Release Procedure")
    step(1, "Push tag vmobile-1.0.0",
         "git tag vmobile-1.0.0 && git push origin vmobile-1.0.0\n"
         "release-mobile.yml builds the signed AAB and uploads to GitHub Releases.")
    step(2, "Download the AAB from GitHub Releases",
         "https://github.com/.../releases/tag/vmobile-1.0.0 → vastusetu-1.0.0.aab")
    step(3, "Console → Production → Create new release",
         "")
    step(4, "Upload app-release.aab",
         "Play Store will analyze it. Optionally enable ProGuard mapping file upload "
         "for de-obfuscated crash reports.")
    step(5, "Add release notes",
         "Max 500 chars per locale. \"Initial release. Verified properties, fraud "
         "detection, KYC-authenticated builders.\"")
    step(6, "Save → Review release",
         "Console flags any policy issues. Fix them before submitting.")
    step(7, "Roll out to production: 100% (or staged 10% → 50% → 100%)",
         "")
    step(8, "Wait for review",
         "Track at Console → Releases → Production → status. First-time review "
         "is up to 7 days; updates often clear in 24 hours.")

    NOTE("If your app is rejected, Console shows the reason and the policy "
         "section violated. Common first-time rejections: insufficient content "
         "rating, missing privacy policy, requesting unnecessary permissions, "
         "broken sign-up flow during reviewer testing.")

    H2("10.10  Post-Launch Operations")
    bullet("Monitor crashes via Console → Quality → Android vitals + Firebase Crashlytics")
    bullet("Read user reviews daily; respond within 24 hours when warranted")
    bullet("Track ANR (application not responding) rate; should stay below 0.47%")
    bullet("Push updates as Console-managed staged rollout (5% → 25% → 100%)")

    page_break()


# ═══════════════════════════════════════════════════════════════════════
# PART XI — iOS + APP STORE
# ═══════════════════════════════════════════════════════════════════════

def part11_ios():
    H1("Part XI — iOS Build & App Store Connect")
    P("Apple's process is more involved than Google's. Allow ~6 weeks from "
      "enrollment to first production release.")

    H2("11.1  Apple Developer Program Enrollment")
    step(1, "Visit https://developer.apple.com/programs/",
         "Click Enroll. You need an Apple ID (corporate, not personal) and a "
         "valid credit card.")
    step(2, "Enroll as an Organization (Apple Developer Program)",
         "$99 USD/year (≈₹8,500). Required for App Store distribution under "
         "your business name. Personal enrollment is also $99/year but uses "
         "your name — not appropriate for a business.")
    step(3, "Provide DUNS number",
         "Required for organization enrollment. Free at "
         "https://developer.apple.com/enroll/duns-lookup/. Takes 1–2 weeks.")
    step(4, "Identity verification",
         "Apple calls a phone number on the company's website to verify the "
         "applicant has authority to enroll. Make sure +91 office number is "
         "answered Mon–Fri 10am–6pm PT (the Apple team works in California).")
    step(5, "Sign agreements",
         "Paid Applications Agreement (required for any in-app purchases / "
         "Razorpay payments not allowed for digital goods on iOS — see §12.6) "
         "+ Free Applications Agreement.")

    WARN("First-year enrollment processing typically takes 2–6 weeks because "
         "of identity verification. Start enrollment in parallel with Phase III "
         "AWS work — DO NOT wait until you need the app live.")

    H2("11.2  App Store Connect — App Setup")
    P("Once your developer account is active, create the app entry:")
    step(1, "Visit https://appstoreconnect.apple.com",
         "Sign in with your Apple Developer account.")
    step(2, "My Apps → +",
         "Platform: iOS\n"
         "Name: VastuSetu — Verified Properties\n"
         "Primary language: English (India)\n"
         "Bundle ID: com.vastusetu.app  (must match your Xcode project)\n"
         "SKU: VASTUSETU-IOS-001")
    step(3, "Set up the app's metadata",
         "App Information → Privacy Policy URL: https://www.vastusetu.in/legal/privacy\n"
         "Category: Lifestyle (primary), Real Estate (secondary)")

    H2("11.3  Generate Distribution Certificate")
    P("Distribution certificates sign your IPA so the App Store and devices "
      "trust it. One per Apple Developer team — don't generate multiple.")
    step(1, "Apple Developer → Certificates, IDs & Profiles → Certificates → +",
         "Type: 'Apple Distribution' (covers App Store + Ad Hoc + dev signing)")
    step(2, "Generate a Certificate Signing Request (CSR)",
         "On macOS: open Keychain Access → Keychain Access menu → Certificate "
         "Assistant → Request a Certificate from a Certificate Authority. "
         "Fill in publishing@vastusetu.com, leave 'CA Email' blank, choose "
         "'Saved to disk', and 'Let me specify key pair information'. "
         "Set RSA, 2048 bits.")
    step(3, "Upload the CSR to Apple → download the .cer", "")
    step(4, "Double-click the .cer to install in Keychain Access", "")
    step(5, "Export as .p12 (with private key)",
         "Right-click the certificate in Keychain Access → Export. Format: "
         "Personal Information Exchange (.p12). Set a strong password — this "
         "becomes your APPLE_CERT_PASSWORD GitHub secret.")

    H2("11.4  Generate App Store Provisioning Profile")
    step(1, "Developer → Identifiers → App IDs → + → App",
         "Description: VastuSetu Mobile\n"
         "Bundle ID: Explicit → com.vastusetu.app\n"
         "Capabilities: enable Push Notifications, Sign in with Apple, "
         "Associated Domains, In-App Purchase, Maps")
    step(2, "Developer → Profiles → + → Distribution → App Store",
         "Select your App ID and your Distribution certificate. "
         "Name: 'VastuSetu — App Store'.")
    step(3, "Download the .mobileprovision",
         "Save it. This and the .p12 become GitHub secrets so CI can sign builds.")

    H2("11.5  Configure Flutter for iOS")
    P("Update mobile/ios/Runner/Info.plist with bundle identifier and app "
      "metadata:")
    code_block(
        "<key>CFBundleIdentifier</key>\n"
        "<string>com.vastusetu.app</string>\n"
        "<key>CFBundleDisplayName</key>\n"
        "<string>VastuSetu</string>\n"
        "<key>CFBundleShortVersionString</key>\n"
        "<string>1.0.0</string>\n"
        "<key>CFBundleVersion</key>\n"
        "<string>1</string>\n\n"
        "<!-- Required permission descriptions -->\n"
        "<key>NSLocationWhenInUseUsageDescription</key>\n"
        "<string>VastuSetu uses your location to show nearby properties and calculate commute times.</string>\n"
        "<key>NSCameraUsageDescription</key>\n"
        "<string>VastuSetu uses the camera to capture property photos and KYC documents.</string>\n"
        "<key>NSPhotoLibraryUsageDescription</key>\n"
        "<string>VastuSetu accesses your photo library to upload property photos and KYC documents.</string>\n"
        "<key>NSFaceIDUsageDescription</key>\n"
        "<string>VastuSetu uses Face ID to securely sign you in.</string>",
        lang="xml"
    )
    P("Generate ios/ExportOptions.plist for signed IPA exports:")
    code_block(
        "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n"
        "<!DOCTYPE plist PUBLIC \"-//Apple//DTD PLIST 1.0//EN\" \"http://www.apple.com/DTDs/PropertyList-1.0.dtd\">\n"
        "<plist version=\"1.0\">\n"
        "<dict>\n"
        "    <key>method</key>\n"
        "    <string>app-store</string>\n"
        "    <key>teamID</key>\n"
        "    <string>YOUR_TEAM_ID</string>      <!-- Apple Developer → Membership → Team ID -->\n"
        "    <key>uploadBitcode</key>\n"
        "    <false/>\n"
        "    <key>uploadSymbols</key>\n"
        "    <true/>\n"
        "    <key>compileBitcode</key>\n"
        "    <false/>\n"
        "    <key>signingStyle</key>\n"
        "    <string>manual</string>\n"
        "    <key>provisioningProfiles</key>\n"
        "    <dict>\n"
        "        <key>com.vastusetu.app</key>\n"
        "        <string>VastuSetu — App Store</string>\n"
        "    </dict>\n"
        "</dict>\n"
        "</plist>",
        lang="xml"
    )

    H2("11.6  Build IPA Locally (macOS only)")
    code_block(
        "cd mobile\n"
        "flutter build ipa --release \\\n"
        "    --build-name=1.0.0 \\\n"
        "    --build-number=1 \\\n"
        "    --export-options-plist=ios/ExportOptions.plist\n\n"
        "# Output: build/ios/ipa/Runner.ipa  (~30 MB)"
    )

    H2("11.7  Add iOS Signing Secrets to GitHub")
    code_block(
        "# 1. Encode the .p12 distribution cert\n"
        "base64 -i ~/Downloads/AppleDistribution.p12 | pbcopy\n"
        "# Add to GitHub secret: APPLE_DISTRIBUTION_CERT_BASE64\n\n"
        "# 2. .p12 password\n"
        "# Settings → Secrets → Actions → New: APPLE_CERT_PASSWORD = <password from §11.3>\n\n"
        "# 3. Encode the .mobileprovision\n"
        "base64 -i ~/Downloads/VastuSetu_AppStore.mobileprovision | pbcopy\n"
        "# Add to GitHub secret: APPLE_PROVISIONING_PROFILE_BASE64\n\n"
        "# 4. Random keychain password (CI creates an ephemeral keychain per run)\n"
        "# Settings → Secrets → Actions → New: APPLE_KEYCHAIN_PASSWORD = <openssl rand -base64 32>"
    )

    H2("11.8  Upload to App Store Connect — TestFlight")
    P("TestFlight is Apple's beta channel. Always submit to TestFlight first; "
      "Production submission auto-pulls the latest TestFlight build.")
    step(1, "Push tag vmobile-1.0.0",
         "release-mobile.yml builds the IPA and uploads it as a GitHub "
         "Release artifact.")
    step(2, "Use Transporter app (free, App Store) to upload the IPA",
         "Or use altool: xcrun altool --upload-app -f Runner.ipa -u <appleid> -p <app-specific-password>")
    step(3, "Wait ~30 minutes for processing",
         "App Store Connect → TestFlight → builds → status changes from "
         "'Processing' to 'Ready to Submit'.")
    step(4, "Add to internal testing group",
         "TestFlight → Internal Testing → +Group → name 'Engineering'. Add "
         "team Apple IDs. They get TestFlight invites within minutes.")
    step(5, "Optional: external testing",
         "TestFlight → External Testing → +Group. Up to 10,000 testers. "
         "Requires beta review — Apple checks the app once before letting "
         "external testers in (~24 hr).")

    H2("11.9  App Store Submission")
    H3("11.9.1  Required listing assets")
    bullet("App icon: 1024×1024 PNG (no alpha, no rounded corners — Apple rounds for you)")
    bullet("iPhone 6.7\" screenshots: 1290×2796 — at least 3, max 10")
    bullet("iPhone 6.5\" screenshots: 1242×2688 (or 1284×2778)")
    bullet("iPhone 5.5\" screenshots: 1242×2208")
    bullet("iPad 12.9\" screenshots (3rd gen): 2048×2732 — required if you support iPad")
    bullet("iPad 12.9\" screenshots (2nd gen): 2048×2732")

    H3("11.9.2  App description")
    bullet("Promotional text (170 chars, can update without re-review)")
    bullet("Description (4000 chars)")
    bullet("Keywords (100 chars total — comma-separated, used for App Store search)")
    bullet("Support URL: https://www.vastusetu.in/support")
    bullet("Marketing URL: https://www.vastusetu.in")

    H3("11.9.3  App Privacy declarations")
    P("App Store Connect → App Privacy → Get Started. Declare every type of "
      "data you collect:")
    bullet("Contact info: Email, Phone (used for app functionality)")
    bullet("Location: Precise + coarse (with consent, used for property search)")
    bullet("User content: Photos, KYC documents (used for app functionality)")
    bullet("Identifiers: User ID, Device ID")
    bullet("Usage data: App interactions (used for analytics)")
    P("For each: select 'Linked to user', 'Used to track' = No (unless you "
      "actually share with third parties).")

    H3("11.9.4  Submit for review")
    step(1, "App Store Connect → My Apps → VastuSetu → + Version → 1.0.0",
         "")
    step(2, "Add screenshots, description, support URL, etc.",
         "")
    step(3, "Select build (TestFlight build from §11.8)",
         "")
    step(4, "Answer Export Compliance",
         "Question: 'Does your app use encryption?' → Yes. \n"
         "Sub-question: Is the encryption exempt from US export rules? → "
         "Yes (you only use HTTPS + AES, both standard).")
    step(5, "Add demo account",
         "Apple reviewers test your app. Provide an email + password they "
         "can sign in with. Use a fake-but-realistic test account.")
    step(6, "Submit for Review",
         "Apple's first-time review takes 1–7 days. Updates often clear "
         "within 24 hours.")

    NOTE("Common rejections: app crashes during review, broken sign-up flow, "
         "missing privacy policy URL, requesting permissions you don't use, "
         "and (most painfully) Apple Pay / In-App Purchase errors. See §12.6 "
         "for the rule that catches everyone the first time.")

    H2("11.10  Post-Launch")
    bullet("Monitor crashes via Xcode → Window → Organizer → Crashes (or Firebase Crashlytics)")
    bullet("Read App Store reviews + reply (Apple lets developers respond from Console)")
    bullet("Phased release: App Store Connect → Version → Phased Release for Automatic Updates → 7 days")

    page_break()


# ═══════════════════════════════════════════════════════════════════════
# PART XII — RAZORPAY
# ═══════════════════════════════════════════════════════════════════════

def part12_razorpay():
    H1("Part XII — Razorpay Payment Integration")
    P("Razorpay is the payment processor used by VastuSetu. This part "
      "covers business setup, API key generation, and integration in the "
      "website + Android + iOS.")

    H2("12.1  Razorpay Business Account")
    step(1, "Sign up at https://dashboard.razorpay.com/signup",
         "Use a corporate email (publishing@vastusetu.com or finance@vastusetu.com).")
    step(2, "Enter business details",
         "Type: Private Limited Company (matches your incorporation)\n"
         "Name: VastuSetu PropTech Pvt Ltd\n"
         "PAN: <company PAN>\n"
         "GSTIN: <company GST number>\n"
         "Business category: Real Estate")
    step(3, "Upload KYC documents",
         "Required:\n"
         "  - Certificate of Incorporation\n"
         "  - PAN card (company)\n"
         "  - GST certificate\n"
         "  - Memorandum + Articles of Association\n"
         "  - Bank account proof (cancelled cheque or 6-month statement)\n"
         "  - Director's PAN + Aadhaar\n"
         "  - Director's address proof")
    step(4, "Wait for activation (~3 business days)",
         "Razorpay verifies KYC and activates your account. You can use Test "
         "Mode immediately while waiting.")
    step(5, "Verify bank account",
         "Razorpay drops ₹1 into your bank account. Confirm the deposit "
         "details on Dashboard → Settings → Banking. This unlocks settlements.")

    H2("12.2  Generate API Keys")
    P("Razorpay has two key pairs: Test Mode and Live Mode.")
    step(1, "Dashboard → Settings → API Keys",
         "")
    step(2, "Generate Test Keys (always available)",
         "Use these for dev + staging environments. Keys start with rzp_test_*.")
    step(3, "Once activated, generate Live Keys",
         "ONLY for production. Keys start with rzp_live_*. Treat like a "
         "credit card number — never log, never commit.")
    step(4, "Save in AWS Secrets Manager",
         "")
    code_block(
        "aws secretsmanager create-secret \\\n"
        "    --name vastusetu/prod/razorpay-key-id \\\n"
        "    --secret-string 'rzp_live_xxxxxxxxxxxxxx'\n\n"
        "aws secretsmanager create-secret \\\n"
        "    --name vastusetu/prod/razorpay-key-secret \\\n"
        "    --secret-string '<the secret shown ONCE during generation>'"
    )

    H2("12.3  Configure Webhook")
    P("Razorpay calls your /payments/webhook endpoint on every payment event "
      "(success, failure, refund, etc.). Webhooks are essential for "
      "reconciliation — never trust client-side payment-success callbacks alone.")
    step(1, "Dashboard → Settings → Webhooks → Create New",
         "URL: https://api.vastusetu.in/payments/webhook")
    step(2, "Subscribe to events",
         "✓ payment.captured\n"
         "✓ payment.failed\n"
         "✓ refund.created\n"
         "✓ refund.processed\n"
         "✓ subscription.activated\n"
         "✓ subscription.charged\n"
         "✓ subscription.cancelled")
    step(3, "Set webhook secret",
         "Generate a 32-char random string. Razorpay signs every callback "
         "with HMAC-SHA256 using this secret.")
    code_block(
        "aws secretsmanager create-secret \\\n"
        "    --name vastusetu/prod/razorpay-webhook-secret \\\n"
        "    --secret-string \"$(openssl rand -hex 32)\""
    )
    P("Your vs-payment-gateway verifies the signature on every webhook:")
    code_block(
        "// In RazorpayWebhookController\n"
        "@PostMapping(\"/webhook\")\n"
        "public ResponseEntity<Void> webhook(\n"
        "    @RequestHeader(\"X-Razorpay-Signature\") String signature,\n"
        "    @RequestBody String body) {\n"
        "    String expected = HmacUtils.hmacSha256Hex(webhookSecret, body);\n"
        "    if (!MessageDigest.isEqual(\n"
        "        signature.getBytes(StandardCharsets.UTF_8),\n"
        "        expected.getBytes(StandardCharsets.UTF_8))) {\n"
        "        throw BusinessException.unauthorized(\"INVALID_SIGNATURE\", ...);\n"
        "    }\n"
        "    paymentService.processWebhook(body);\n"
        "    return ResponseEntity.ok().build();\n"
        "}",
        lang="java"
    )

    H2("12.4  Web Integration (Next.js)")
    P("Use Razorpay Checkout JS — opens a hosted modal that collects card / "
      "UPI / netbanking details. Card data never touches your server (PCI-DSS).")
    code_block(
        "// website/src/app/property/[id]/checkout/page.tsx\n"
        "'use client';\n"
        "import Script from 'next/script';\n"
        "import { Button } from '@/components/ui/Button';\n\n"
        "declare global { interface Window { Razorpay: any; } }\n\n"
        "export default function Checkout({ orderId, amount }: Props) {\n"
        "  const open = async () => {\n"
        "    const options = {\n"
        "      key:  process.env.NEXT_PUBLIC_RAZORPAY_KEY_ID,\n"
        "      amount, currency: 'INR',\n"
        "      name:        'VastuSetu',\n"
        "      description: 'Premium subscription',\n"
        "      image:       'https://www.vastusetu.in/logo.png',\n"
        "      order_id:    orderId,   // Server-created via /payments/create-order\n"
        "      handler: async (response: any) => {\n"
        "        // Verify on server before granting access\n"
        "        await fetch('/api/payments/verify', {\n"
        "          method: 'POST', body: JSON.stringify(response),\n"
        "        });\n"
        "      },\n"
        "      prefill: { name: user.fullName, email: user.email, contact: user.phone },\n"
        "      theme:   { color: '#D2691E' },\n"
        "    };\n"
        "    new window.Razorpay(options).open();\n"
        "  };\n\n"
        "  return (\n"
        "    <>\n"
        "      <Script src=\"https://checkout.razorpay.com/v1/checkout.js\" strategy=\"lazyOnload\" />\n"
        "      <Button onClick={open}>Pay ₹{amount/100}</Button>\n"
        "    </>\n"
        "  );\n"
        "}",
        lang="tsx"
    )

    H2("12.5  Android Integration")
    P("Add the Razorpay Flutter plugin to mobile/pubspec.yaml:")
    code_block(
        "# pubspec.yaml\n"
        "dependencies:\n"
        "  razorpay_flutter: ^1.3.7\n"
        "  ...",
        lang="yaml"
    )
    P("In Flutter:")
    code_block(
        "import 'package:razorpay_flutter/razorpay_flutter.dart';\n\n"
        "class CheckoutScreen extends StatefulWidget {\n"
        "  final String orderId;\n"
        "  final int amount;\n"
        "  const CheckoutScreen({required this.orderId, required this.amount});\n"
        "  @override\n"
        "  State<CheckoutScreen> createState() => _CheckoutScreenState();\n"
        "}\n\n"
        "class _CheckoutScreenState extends State<CheckoutScreen> {\n"
        "  late Razorpay _razorpay;\n\n"
        "  @override\n"
        "  void initState() {\n"
        "    super.initState();\n"
        "    _razorpay = Razorpay()\n"
        "      ..on(Razorpay.EVENT_PAYMENT_SUCCESS, _onSuccess)\n"
        "      ..on(Razorpay.EVENT_PAYMENT_ERROR,   _onError)\n"
        "      ..on(Razorpay.EVENT_EXTERNAL_WALLET, _onWallet);\n"
        "  }\n\n"
        "  void _checkout() {\n"
        "    final options = {\n"
        "      'key':         dotenv.env['RAZORPAY_KEY_ID'],\n"
        "      'amount':      widget.amount,    // in paise\n"
        "      'currency':    'INR',\n"
        "      'name':        'VastuSetu',\n"
        "      'description': 'Premium subscription',\n"
        "      'order_id':    widget.orderId,\n"
        "      'theme':       { 'color': '#D2691E' },\n"
        "    };\n"
        "    _razorpay.open(options);\n"
        "  }\n\n"
        "  void _onSuccess(PaymentSuccessResponse r) async {\n"
        "    await api.verifyPayment(r.orderId, r.paymentId, r.signature);\n"
        "    context.go('/dashboard');\n"
        "  }\n"
        "  // ...error + wallet handlers\n"
        "}",
        lang="dart"
    )

    H2("12.6  iOS Integration — and the Apple Rule You Must Know")
    WARN("Apple's App Store Review Guidelines §3.1.1 states: any sale of "
         "DIGITAL goods or services consumed within an iOS app MUST go "
         "through Apple In-App Purchase. Apple takes a 30% cut (15% for "
         "subscriptions after year 1, or for small-business program "
         "members). RAZORPAY IS NOT ALLOWED for digital goods on iOS — "
         "Apple will reject your app.\n\n"
         "However, Apple allows Razorpay (or any payment processor) for "
         "PHYSICAL goods and SERVICES. VastuSetu sells subscriptions to a "
         "real-world service (property listing platform), so it falls under "
         "the 'reader' / 'multi-platform service' carve-out IF marketed and "
         "delivered correctly. The recent (2024) anti-steering ruling in "
         "the EU and US allows in-app links to web checkout.")
    P("Practical recommendation:", italic=True)
    bullet("Use Apple In-App Purchase for any subscription that's purely digital (e.g., Premium tier with no physical service deliverable)")
    bullet("Use Razorpay for any service that includes a real-world deliverable (property visit booking, RERA verification, agent connect, etc.)")
    bullet("In US + EU only, you may add a link to your website checkout (as of 2024 — confirm with Apple legal docs at submission time)")
    bullet("If unsure, talk to a lawyer specializing in App Store. Misclassification = rejection + delay.")

    H2("12.7  Subscription Setup (Razorpay Subscriptions)")
    step(1, "Dashboard → Subscriptions → Create Plan",
         "Plan name: Premium Buyer (₹299/mo)\n"
         "Period: Monthly\n"
         "Billing cycles: 0 (= ongoing)")
    step(2, "Repeat for: Premium Seller (₹999/mo), Pro Agent (₹2,499/mo)",
         "")
    step(3, "Server-side: create subscription per user via Razorpay API",
         "POST /v1/subscriptions with plan_id, customer_notify=1, total_count=12")
    step(4, "Razorpay auto-charges on renewal date",
         "Webhook subscription.charged fires after each successful charge.")

    H2("12.8  Reconciliation")
    P("Run nightly. Reconciles VastuSetu's payment records against Razorpay's "
      "settled payments. The vs-payment-gateway has a @Scheduled job that:")
    bullet("Fetches all payments from Razorpay since last reconciliation")
    bullet("Cross-checks against VSPaymentsTbl")
    bullet("Flags discrepancies (missing in DB, missing in Razorpay)")
    bullet("Alerts ops via PagerDuty if discrepancy > 0.1%")

    page_break()


# ═══════════════════════════════════════════════════════════════════════
# PART XIII — OPERATIONS
# ═══════════════════════════════════════════════════════════════════════

def part13_operations():
    H1("Part XIII — Operations, Monitoring & Disaster Recovery")
    P("Production isn't 'set up once' — it's a 24×7 operation. This part "
      "covers day-2 essentials.")

    H2("13.1  CloudWatch Dashboards")
    P("Create one master dashboard per environment showing:")
    bullet("ECS service health: running task count vs desired, per service")
    bullet("Application Load Balancer: requests/sec, latency p50/p95/p99, 4xx, 5xx")
    bullet("Aurora: connections, CPU, read/write IOPS, replica lag")
    bullet("Redis: cache hits/misses, evictions, CPU")
    bullet("Kafka: messages in/out per topic, consumer lag")
    bullet("OpenSearch: query latency, indexing rate, JVM heap usage")

    H2("13.2  Alarms")
    three_col_table(
        rows=[
            ("ALB 5xx > 10/min for 5 min",  "Severity: P1",  "PagerDuty + Slack #ops"),
            ("ECS service running < desired",   "Severity: P1",  "PagerDuty + Slack #ops"),
            ("Aurora CPU > 80% for 10 min",     "Severity: P2",  "Slack #ops"),
            ("Redis evictions > 0",             "Severity: P2",  "Slack #ops"),
            ("Kafka consumer lag > 1000",       "Severity: P2",  "Slack #ops"),
            ("Daily AWS spend > $X",            "Severity: P3",  "Email finance@vastusetu.com"),
            ("Razorpay webhook failures",       "Severity: P1",  "PagerDuty (this means money is broken)"),
            ("RERA SurePass.io 5xx",            "Severity: P3",  "Slack #ops"),
        ],
        header=["Trigger", "Severity", "Notification"],
    )

    H2("13.3  Backups")
    bullet("Aurora automatic backups: 7-day PITR enabled by default")
    bullet("Aurora manual snapshots: monthly, retained for 1 year (cross-region copy to ap-south-2)")
    bullet("S3 versioning: enabled on tfstate, kyc, exports buckets")
    bullet("Secrets Manager: versioning enabled (AWS keeps last 100 versions automatically)")

    H2("13.4  Disaster Recovery")
    P("Define your RTO (Recovery Time Objective) and RPO (Recovery Point "
      "Objective). VastuSetu starting targets:")
    two_col_table(
        rows=[
            ("RTO (time to recover)",    "4 hours"),
            ("RPO (data loss window)",   "5 minutes (Aurora WAL replication)"),
            ("DR region",                "ap-south-2 (Hyderabad)"),
            ("Failover trigger",         "Manual — ap-south-1 unrecoverable for >1 hour"),
        ],
    )
    P("Quarterly DR drill: spin up the entire stack in ap-south-2 from scratch "
      "using Terraform. Restore latest Aurora snapshot. Verify the website "
      "works at https://www.vastusetu.in (after Route 53 failover).")

    H2("13.5  Logging Pipeline")
    P("All application logs flow:")
    code_block(
        "  ECS task (stdout)\n"
        "    ↓\n"
        "  awslogs driver\n"
        "    ↓\n"
        "  CloudWatch Logs (/ecs/vastusetu/<gateway>)\n"
        "    ↓\n"
        "  CloudWatch Logs Insights (ad-hoc queries)\n"
        "    ↓ (optional)\n"
        "  Datadog / Splunk / OpenSearch dashboards\n"
        "    ↓ (optional)\n"
        "  S3 archive (cold storage, 7-year retention for compliance)"
    )

    H2("13.6  Cost Monitoring")
    bullet("Cost Explorer: weekly review by environment + service")
    bullet("AWS Trusted Advisor: monthly review of unused resources")
    bullet("Compute Savings Plans: commit to 1-year Compute SP for steady-state Fargate use (~30% savings)")
    bullet("Set monthly budget per environment in AWS Budgets ($100 dev, $500 staging, $2000 prod)")

    H2("13.7  Incident Response")
    P("When something breaks at 3 AM:")
    step(1, "Acknowledge the page",
         "PagerDuty within 5 minutes — even if you're going back to sleep, "
         "ack it so the next person doesn't get paged.")
    step(2, "Assess severity",
         "P1 = customer-impacting outage. P2 = degraded. P3 = warning.")
    step(3, "Mitigate before fixing",
         "If a deployment broke things: roll back. If Aurora is overloaded: "
         "scale up. Don't try to find the root cause while customers can't "
         "use the app.")
    step(4, "Communicate",
         "P1 — post in #incident-response Slack channel within 15 min.")
    step(5, "Postmortem within 48 hours",
         "Blameless postmortem template. Goals: timeline, root cause, what "
         "went well, what went poorly, action items.")

    page_break()


# ═══════════════════════════════════════════════════════════════════════
# PART XIV — POSTMAN
# ═══════════════════════════════════════════════════════════════════════

def part14_postman():
    H1("Part XIV — Postman API Testing & Collection Management")
    P("Every VastuSetu gateway has an OpenAPI 3.1 spec (the source of truth). "
      "Postman collections are auto-generated from those specs — never edit "
      "them by hand. This part covers generation, import, environment setup, "
      "auth flow, and CLI smoke tests via Newman.")

    H2("14.1  What's Already in the Repo")
    P("Open postman/ at the repo root:")
    code_block(
        "postman/\n"
        "├── README.md                                   # Quick reference\n"
        "├── environments/\n"
        "│   ├── local.postman_environment.json          # http://localhost:<port>\n"
        "│   ├── dev.postman_environment.json            # https://api-dev.vastusetu.in\n"
        "│   └── prod.postman_environment.json           # https://api.vastusetu.in\n"
        "├── collections/                                # Auto-generated; gitignored on first run\n"
        "│   ├── vs-user-gateway.postman_collection.json\n"
        "│   ├── vs-authentication-gateway.postman_collection.json\n"
        "│   ├── vs-property-gateway.postman_collection.json\n"
        "│   └── ... (one per gateway, 11 total)\n"
        "└── scripts/\n"
        "    └── generate-collections.sh                 # OpenAPI → Postman v2"
    )
    P("The .json files in collections/ are produced by running "
      "scripts/generate-collections.sh — that script reads each gateway's "
      "openapi.yaml and emits a Postman v2.1 collection.")

    H2("14.2  Prerequisites")
    P("Install once on every developer's workstation:")
    code_block(
        "# 1. Node.js 20 LTS (required by openapi-to-postmanv2 and Newman)\n"
        "#    macOS:   brew install node\n"
        "#    Ubuntu:  curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash - && sudo apt install nodejs\n"
        "#    Windows: https://nodejs.org/ → download LTS installer\n"
        "node --version    # should be v20.x or v22.x\n"
        "npm --version     # should be 10.x+\n\n"
        "# 2. Postman desktop app (for GUI use)\n"
        "#    https://www.postman.com/downloads/\n\n"
        "# 3. Newman CLI (for command-line / CI use)\n"
        "npm install -g newman newman-reporter-htmlextra\n"
        "newman --version  # should be 6.x+"
    )
    P("openapi-to-postmanv2 is invoked via npx by the generation script — "
      "no global install needed.")

    H2("14.3  Generate Collections from OpenAPI Specs")
    P("Run from the repo root:")
    code_block(
        "cd /path/to/VastuSetu_01Jun2026\n"
        "./postman/scripts/generate-collections.sh\n\n"
        "# Expected output:\n"
        "#   → Generating Postman collections from OpenAPI specs...\n"
        "#     OK    vs-user-gateway → vs-user-gateway.postman_collection.json (87521 bytes)\n"
        "#     OK    vs-authentication-gateway → ... (84203 bytes)\n"
        "#     OK    vs-property-gateway → ... (91488 bytes)\n"
        "#     ... (11 total)\n"
        "#   Generated: 11, skipped: 0, failed: 0"
    )
    P("Run this whenever any backend/<gateway>/src/main/resources/api-spec/"
      "openapi.yaml changes. The .json output overwrites the previous "
      "collection — diff in git to see what API surface changed.")
    NOTE("On a fresh clone, postman/collections/ is empty (gitignored). The "
         "first developer to run the script populates it. CI also runs it on "
         "PRs that touch openapi.yaml so reviewers see the diff.")

    H2("14.4  Import into Postman Desktop")
    step(1, "Open Postman → File → Import",
         "Or drag-drop the .json files onto the Postman window.")
    step(2, "Select all collections + environments",
         "Drag the entire postman/ folder. Postman skips non-Postman files."
         "\n\nYou should see:\n"
         "  Collections: 11 (one per gateway)\n"
         "  Environments: 3 (local, dev, prod)")
    step(3, "Choose an active environment",
         "Top-right environment dropdown → 'VastuSetu — Local'. Variables "
         "from the environment now resolve in requests.")
    step(4, "Verify a sample request",
         "Open vs-user-gateway → users → POST /users/register → Body tab. "
         "The Body should be pre-filled with realistic example data from the "
         "OpenAPI spec.")

    H2("14.5  Environment Files")
    P("Three environments are checked in. Each defines per-gateway baseUrl "
      "variables plus auth + test-data slots.")

    H3("14.5.1  Variables defined in every environment")
    three_col_table(
        rows=[
            ("userBaseUrl",        "http://localhost:8101 / https://api-dev.../users / https://api.../users", "Per-gateway base URL"),
            ("authBaseUrl",        "Same pattern, port 8102 / /auth path",       "Auth gateway"),
            ("propertyBaseUrl",    "Port 8103 / /properties",                     "Property gateway"),
            ("paymentBaseUrl",     "Port 8105 / /payments",                       "Payment gateway"),
            ("...",                "(8 more — one per gateway)",                  "See environments/local.postman_environment.json"),
            ("baseUrl",            "Default fallback for collection URL substitution", "Generic"),
            ("testEmail",          "test+local@vastusetu.com",                    "Test user for login"),
            ("testPassword",       "(in local) LocalDevPassword123! / (dev/prod) blank — set per dev",   "Test password (secret)"),
            ("testPhone",          "+919876543210",                               "Test phone"),
            ("accessToken",        "(populated by login pre-request script)",     "Bearer token used in subsequent calls"),
            ("refreshToken",       "(populated by login pre-request script)",     "Refresh token"),
            ("accessTokenExpiresAt","Unix-ms timestamp",                          "Used to skip re-login if token still valid"),
            ("userId",             "(populated by register/login response)",      "Used in /users/{userId}/* requests"),
            ("propertyId",         "(populated by GET /properties/search response)","Used in /property/{id} requests"),
        ],
        header=["Variable", "Default value", "Purpose"],
    )

    H3("14.5.2  Switching environments")
    P("Top-right of Postman, click the eye icon next to the environment "
      "dropdown to inspect or edit values. Three environments to toggle:")
    bullet("Local — talks to docker-compose stack on localhost (ports 8101–8111)")
    bullet("Dev — talks to https://api-dev.vastusetu.in (post deploy of dev environment)")
    bullet("Prod — talks to https://api.vastusetu.in. WARNING: real users.")

    WARN("Never run destructive collection requests (DELETE, refunds, mass-"
         "ban) against the Prod environment unless you're on-call AND a "
         "second engineer has reviewed. Many requests modify real customer "
         "data.")

    H2("14.6  Authentication Flow — Auto-login Pre-Request")
    P("Most VastuSetu endpoints require Authorization: Bearer <jwt>. To "
      "avoid pasting a token before each request, every collection has a "
      "collection-level pre-request script that auto-fetches a token if "
      "{{accessToken}} is missing or expired:")
    code_block(
        "// Auto-injected at collection level by openapi-to-postmanv2\n"
        "const tokenExpiry = pm.environment.get('accessTokenExpiresAt');\n"
        "const noToken = !pm.environment.get('accessToken');\n"
        "const expired = tokenExpiry && Date.now() > Number(tokenExpiry);\n\n"
        "if (noToken || expired) {\n"
        "    pm.sendRequest({\n"
        "        url: pm.environment.get('authBaseUrl') + '/auth/login',\n"
        "        method: 'POST',\n"
        "        header: { 'Content-Type': 'application/json' },\n"
        "        body: { mode: 'raw', raw: JSON.stringify({\n"
        "            identifier: pm.environment.get('testEmail'),\n"
        "            password:   pm.environment.get('testPassword')\n"
        "        })}\n"
        "    }, (err, res) => {\n"
        "        if (err)               { console.error('Login failed:', err); return; }\n"
        "        if (res.code !== 200)  { console.error('Login HTTP', res.code, res.json()); return; }\n"
        "        const data = res.json().data;\n"
        "        pm.environment.set('accessToken',  data.accessToken);\n"
        "        pm.environment.set('refreshToken', data.refreshToken);\n"
        "        pm.environment.set('accessTokenExpiresAt', String(Date.now() + 14 * 60 * 1000));\n"
        "        pm.environment.set('userId',       data.userId);\n"
        "    });\n"
        "}",
        lang="javascript"
    )
    P("Behavior:", italic=True)
    bullet("First call after starting Postman: pre-request runs login, saves token, then runs the actual request.")
    bullet("Subsequent calls within 14 minutes: skips login (token still valid).")
    bullet("After 14 minutes: re-runs login automatically.")
    bullet("If login itself fails (wrong testEmail/testPassword): error logged in Postman Console (View → Show Postman Console).")

    H3("14.6.1  Configure your test credentials")
    P("Before running collections, ensure environment has valid creds:")
    code_block(
        "# 1. Register a test user (one-time per environment)\n"
        "curl -X POST http://localhost:8101/users/register \\\n"
        "    -H 'Content-Type: application/json' \\\n"
        "    -d '{\n"
        "      \"email\": \"test+local@vastusetu.com\",\n"
        "      \"phone\": \"+919876543210\",\n"
        "      \"fullName\": \"Test Local\",\n"
        "      \"password\": \"LocalDevPassword123!\",\n"
        "      \"userType\": \"BUYER\"\n"
        "    }'\n\n"
        "# 2. Verify the user exists\n"
        "curl http://localhost:8101/actuator/health"
    )
    P("For dev/prod, set testEmail and testPassword per developer (don't "
      "commit the prod password to the env file).")

    H2("14.7  Running Collections in the GUI")
    H3("14.7.1  Single request")
    step(1, "Select the collection + active environment", "")
    step(2, "Open the request you want to run (e.g., POST /users/register)", "")
    step(3, "Click 'Body' tab to review/edit the example payload",
         "OpenAPI examples are auto-populated. Edit if you need different test data.")
    step(4, "Click 'Send'",
         "Response shows below in the Body tab. Status code, headers, and "
         "timing are at the top.")

    H3("14.7.2  Whole collection (Runner)")
    step(1, "Select the collection in the sidebar → click 'Run' icon (▶)",
         "Or right-click → 'Run collection'.")
    step(2, "In the Runner: select environment, choose iterations (1)",
         "Optional: upload a CSV/JSON file for data-driven testing.")
    step(3, "Click 'Run vs-user-gateway'",
         "Postman runs every request in order. Results show pass/fail with "
         "response time per request.")
    step(4, "Save run as a 'Test run' (optional)",
         "Useful for regression — re-run later and diff against the baseline.")

    H2("14.8  Newman — Run Collections from the Command Line")
    P("Newman is the CLI version of the Postman Runner. Use for CI smoke "
      "tests, scheduled health checks, or just because typing is faster.")
    H3("14.8.1  Basic invocation")
    code_block(
        "# Run a single collection against local environment\n"
        "newman run postman/collections/vs-user-gateway.postman_collection.json \\\n"
        "    -e postman/environments/local.postman_environment.json\n\n"
        "# Pretty HTML report\n"
        "newman run postman/collections/vs-user-gateway.postman_collection.json \\\n"
        "    -e postman/environments/local.postman_environment.json \\\n"
        "    -r htmlextra,cli \\\n"
        "    --reporter-htmlextra-export postman/reports/vs-user-gateway-$(date +%Y%m%d).html\n\n"
        "# JUnit XML for CI consumption\n"
        "newman run postman/collections/vs-user-gateway.postman_collection.json \\\n"
        "    -e postman/environments/local.postman_environment.json \\\n"
        "    -r junit \\\n"
        "    --reporter-junit-export postman/reports/vs-user-gateway-junit.xml"
    )
    H3("14.8.2  Run all collections in one go")
    code_block(
        "# Smoke test every gateway\n"
        "for collection in postman/collections/*.postman_collection.json; do\n"
        "  echo \"\\n>>> $(basename \"$collection\" .postman_collection.json)\"\n"
        "  newman run \"$collection\" \\\n"
        "      -e postman/environments/local.postman_environment.json \\\n"
        "      --bail        # stop the entire run on first failure\n"
        "done"
    )
    H3("14.8.3  Override environment variables on the CLI")
    P("Useful when you want to run against a specific dev branch deploy "
      "without touching the environment file:")
    code_block(
        "newman run vs-user-gateway.postman_collection.json \\\n"
        "    -e postman/environments/dev.postman_environment.json \\\n"
        "    --env-var \"userBaseUrl=https://api-pr-42.vastusetu.in/users\" \\\n"
        "    --env-var \"testEmail=dev-tester@vastusetu.com\" \\\n"
        "    --env-var \"testPassword=$DEV_PASSWORD\""
    )

    H2("14.9  Per-Gateway Quick Reference")
    P("Common test sequences per gateway. Open in Postman to follow along.")

    H3("14.9.1  vs-user-gateway")
    P("Smoke test sequence:", italic=True)
    bullet("POST /users/register — creates a new user (saves userId to env)")
    bullet("(auto) POST /auth/login — logs in (saves accessToken)")
    bullet("GET /users/{{userId}} — verify profile read")
    bullet("PUT /users/{{userId}} — update profile (city, occupation)")
    bullet("POST /users/{{userId}}/devices — register a device")
    bullet("GET /users/{{userId}}/devices — list devices")
    bullet("DELETE /users/{{userId}} — soft-delete (clean up test user)")

    H3("14.9.2  vs-authentication-gateway")
    bullet("POST /auth/login — returns JWT")
    bullet("POST /auth/risk-score — compute device + location + behavior risk")
    bullet("POST /auth/challenge — initiates MFA (OTP)")
    bullet("POST /auth/refresh-token — exchange refresh token for new access")
    bullet("POST /auth/logout — revokes the access token (added to Redis blacklist)")

    H3("14.9.3  vs-property-gateway")
    bullet("GET /properties/search?city=Bengaluru&priceMin=5000000 — query")
    bullet("POST /properties — create listing (saves propertyId to env)")
    bullet("GET /properties/{{propertyId}} — fetch detail")
    bullet("POST /properties/{{propertyId}}/verify — trigger RERA validation")
    bullet("DELETE /properties/{{propertyId}} — delist")

    H3("14.9.4  vs-payment-gateway")
    bullet("POST /payments/create-order — get Razorpay order_id")
    bullet("(simulate Razorpay webhook) POST /payments/webhook with X-Razorpay-Signature header — set the signature in pre-request via HMAC-SHA256(body, webhookSecret)")
    bullet("GET /payments/history/{{userId}} — verify payment recorded")
    bullet("POST /payments/refund — initiate refund")

    NOTE("To test webhooks locally without Razorpay actually calling you, use "
         "ngrok (`ngrok http 8105`) to expose your local payment gateway, "
         "then add the ngrok URL as a webhook in the Razorpay test dashboard. "
         "Your webhook controller will receive real signed payloads from "
         "Razorpay test mode.")

    H2("14.10  Updating Collections After API Changes")
    P("OpenAPI specs are the source of truth. When a backend developer "
      "changes an endpoint, regenerate.")
    step(1, "Backend dev edits backend/<gateway>/src/main/resources/api-spec/openapi.yaml",
         "Adds a new endpoint, changes a request schema, etc.")
    step(2, "Backend dev runs ./postman/scripts/generate-collections.sh",
         "Overwrites postman/collections/<gateway>.postman_collection.json.")
    step(3, "Backend dev commits both files together",
         "Single PR, single review.")
    step(4, "Reviewers see the .json diff in the PR",
         "Easy to spot accidental endpoint removals or breaking schema changes.")
    step(5, "After merge, every developer runs the script in their workspace",
         "Or they re-import the updated collection in Postman: File → Import "
         "→ select updated .json → Postman offers 'Replace existing collection'.")

    H2("14.11  CI Smoke-Test Workflow (Optional)")
    P("Add this to .github/workflows/smoke-tests.yml to run Newman against "
      "the dev environment after every release:")
    code_block(
        "name: Smoke tests (Newman)\n\n"
        "on:\n"
        "  workflow_run:\n"
        "    workflows: [\"Release — Backend (ECR)\"]\n"
        "    types: [completed]\n"
        "  schedule:\n"
        "    - cron: '*/30 * * * *'   # Every 30 min as a heartbeat\n"
        "  workflow_dispatch:\n\n"
        "jobs:\n"
        "  smoke:\n"
        "    if: github.event.workflow_run.conclusion == 'success' || github.event_name != 'workflow_run'\n"
        "    runs-on: ubuntu-latest\n"
        "    strategy:\n"
        "      fail-fast: false\n"
        "      matrix:\n"
        "        gateway:\n"
        "          - vs-user-gateway\n"
        "          - vs-authentication-gateway\n"
        "          - vs-property-gateway\n"
        "          - vs-payment-gateway\n"
        "    steps:\n"
        "      - uses: actions/checkout@v4\n"
        "      - uses: actions/setup-node@v4\n"
        "        with: { node-version: '20' }\n"
        "      - name: Install Newman + reporters\n"
        "        run: npm install -g newman newman-reporter-htmlextra\n"
        "      - name: Regenerate collections from OpenAPI specs\n"
        "        run: ./postman/scripts/generate-collections.sh\n"
        "      - name: Run smoke tests\n"
        "        env:\n"
        "          NEWMAN_TEST_EMAIL:    ${{ secrets.NEWMAN_TEST_EMAIL }}\n"
        "          NEWMAN_TEST_PASSWORD: ${{ secrets.NEWMAN_TEST_PASSWORD }}\n"
        "        run: |\n"
        "          newman run postman/collections/${{ matrix.gateway }}.postman_collection.json \\\n"
        "              -e postman/environments/dev.postman_environment.json \\\n"
        "              --env-var \"testEmail=$NEWMAN_TEST_EMAIL\" \\\n"
        "              --env-var \"testPassword=$NEWMAN_TEST_PASSWORD\" \\\n"
        "              -r cli,htmlextra \\\n"
        "              --reporter-htmlextra-export reports/${{ matrix.gateway }}.html\n"
        "      - uses: actions/upload-artifact@v4\n"
        "        if: always()\n"
        "        with:\n"
        "          name: smoke-${{ matrix.gateway }}\n"
        "          path: reports/${{ matrix.gateway }}.html\n"
        "      - name: Notify Slack on failure\n"
        "        if: failure()\n"
        "        uses: slackapi/slack-github-action@v1\n"
        "        with:\n"
        "          payload: |\n"
        "            {\n"
        "              \"text\": \"Smoke test failed: ${{ matrix.gateway }} on dev — see ${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}\"\n"
        "            }\n"
        "        env:\n"
        "          SLACK_WEBHOOK_URL: ${{ secrets.SLACK_WEBHOOK_URL }}",
        lang="yaml"
    )
    P("Required GitHub secrets:", italic=True)
    bullet("NEWMAN_TEST_EMAIL — pre-registered test user email in dev")
    bullet("NEWMAN_TEST_PASSWORD — that user's password")
    bullet("SLACK_WEBHOOK_URL — incoming webhook for #ops channel (optional)")

    H2("14.12  Troubleshooting")
    three_col_table(
        rows=[
            ("'EnvironmentVariable {{accessToken}} not found'",
             "Pre-request login failed. Open Postman Console (View → Show Postman Console) — usually means testEmail/testPassword is wrong, the auth gateway is down, or the user doesn't exist in this environment.",
             "Re-register the test user; verify auth gateway is reachable; check environment is selected."),
            ("HTTP 401 on every request despite login",
             "Token issued by one auth gateway can't be validated by another. Common when local docker-compose has stale RSA keys.",
             "Restart all gateways: `docker compose restart` and re-run the collection."),
            ("HTTP 404 from a known endpoint",
             "Path mismatch — your environment's <gateway>BaseUrl points to the wrong port or wrong path prefix.",
             "Check environment file matches port mappings in §8.2."),
            ("openapi-to-postmanv2 fails with 'Schema validation error'",
             "The openapi.yaml has a $ref to a missing schema or invalid YAML.",
             "Run `npx @redocly/cli lint backend/<gateway>/src/main/resources/api-spec/openapi.yaml` to find the issue."),
            ("Newman 'tunneling socket could not be established' (CI only)",
             "Corporate proxy or self-signed cert.",
             "Set NODE_TLS_REJECT_UNAUTHORIZED=0 only if absolutely needed; better to install the CA certificate properly."),
            ("Collection imports but every request says 'No environment'",
             "Forgot to also import the .postman_environment.json files OR didn't activate one in the dropdown.",
             "Top-right → select 'VastuSetu — Local'."),
            ("Postman desktop slow with 11 collections + 81 requests",
             "Normal. Collections are large (~85 KB each).",
             "Use Newman CLI for bulk runs; Postman GUI for single-request debugging."),
            ("Webhook tests fail signature verification",
             "X-Razorpay-Signature header missing or computed against the wrong secret.",
             "In the request's Pre-request Script: pm.request.headers.upsert({key:'X-Razorpay-Signature', value: CryptoJS.HmacSHA256(pm.request.body.raw, pm.environment.get('razorpayWebhookSecret')).toString()})"),
        ],
        header=["Symptom", "Likely cause", "Fix"],
    )

    page_break()


# ═══════════════════════════════════════════════════════════════════════
# APPENDICES
# ═══════════════════════════════════════════════════════════════════════

def appendices():
    H1("Appendix A — Required GitHub Secrets")
    P("All secrets configured at "
      "github.com/maheshakale-rgb/VastuSetu_01Jun2026/settings/secrets/actions:")

    three_col_table(
        rows=[
            ("AWS_ACCOUNT_ID",                  "12-digit AWS account number",                     "Backend + Website releases"),
            ("AWS_GHA_ROLE_ARN",                "arn:aws:iam::...:role/vastusetu-gha-release",     "Backend + Website releases"),
            ("WEBSITE_API_BASE_URL",            "https://api.vastusetu.in",                        "Website release (build-time env)"),
            ("ANDROID_KEYSTORE_BASE64",         "base64 of release.keystore",                      "Mobile release"),
            ("ANDROID_KEYSTORE_PASSWORD",       "keystore password",                                "Mobile release"),
            ("ANDROID_KEY_PASSWORD",            "key password (alias)",                             "Mobile release"),
            ("ANDROID_KEY_ALIAS",               "vastusetu",                                        "Mobile release"),
            ("APPLE_DISTRIBUTION_CERT_BASE64",  "base64 of .p12 certificate",                      "Mobile release"),
            ("APPLE_CERT_PASSWORD",             "Password for the .p12",                            "Mobile release"),
            ("APPLE_PROVISIONING_PROFILE_BASE64","base64 of .mobileprovision",                     "Mobile release"),
            ("APPLE_KEYCHAIN_PASSWORD",         "openssl rand -base64 32",                         "Mobile release"),
        ],
        header=["Secret name", "Value", "Used by workflow"],
    )

    H1("Appendix B — Cost Estimate")
    P("Monthly costs in USD for ap-south-1, excluding traffic egress and "
      "third-party API costs (Razorpay 2% per transaction, OpenAI per token, "
      "etc.). Conservative — actual spend will track CloudWatch billing alarm.")

    H2("Per-environment baseline")
    three_col_table(
        rows=[
            ("ECS Fargate (12 services × ~1 vCPU × ~2 GB)", "$0.04/vCPU/hour", "~$36 × 12 = $432"),
            ("Aurora MySQL r6g.large (writer + reader)",     "$0.29/instance/hour", "~$420"),
            ("ElastiCache Redis cache.t4g.small",             "$0.034/hour", "~$25"),
            ("MSK kafka.t3.small × 3",                        "$0.07/instance/hour", "~$155"),
            ("OpenSearch t3.small.search × 1 + 50 GB GP3",    "$0.058/hour + storage", "~$50"),
            ("Application Load Balancer",                     "$0.027/hour + LCU", "~$25"),
            ("NAT Gateway × 3 + EIP",                         "$0.058/hour each", "~$130"),
            ("S3 storage + requests",                         "varies by usage",   "~$15"),
            ("CloudWatch Logs (50 GB/month)",                 "$0.50/GB ingest + $0.03/GB store", "~$30"),
            ("Route 53 hosted zone + queries",                "$0.50/zone + $0.40/M queries", "~$5"),
            ("ACM certificates",                              "free",              "$0"),
            ("Secrets Manager (15 secrets)",                  "$0.40/secret/month", "~$6"),
            ("Cost Explorer / CloudTrail",                    "free for daily use", "$0"),
        ],
        header=["Component", "Unit cost", "Monthly estimate (USD)"],
    )

    P("Total per environment: ~$1,295/mo for production-shape infra.", bold=True)
    P("Dev environment with FARGATE_SPOT and single-AZ: ~$350/mo.", italic=True)

    H1("Appendix C — Quick Reference Cheatsheet")

    H2("Common AWS commands")
    code_block(
        "# List ECS services in cluster\n"
        "aws ecs list-services --cluster vastusetu-prod\n\n"
        "# Force redeploy a service (pull latest task def)\n"
        "aws ecs update-service --cluster vastusetu-prod --service vs-user-gateway \\\n"
        "    --force-new-deployment\n\n"
        "# SSH-style access into a running task\n"
        "TASK=$(aws ecs list-tasks --cluster vastusetu-prod --service-name vs-user-gateway \\\n"
        "       --query 'taskArns[0]' --output text)\n"
        "aws ecs execute-command --cluster vastusetu-prod --task $TASK \\\n"
        "    --container vs-user-gateway --interactive --command \"/bin/sh\"\n\n"
        "# Tail CloudWatch logs\n"
        "aws logs tail /ecs/vastusetu/vs-user-gateway --follow\n\n"
        "# Query Aurora password from Secrets Manager\n"
        "aws secretsmanager get-secret-value --secret-id rds!cluster-... \\\n"
        "    --query SecretString --output text | jq -r .password\n\n"
        "# Query latest ECR image tag\n"
        "aws ecr describe-images --repository-name vastusetu/vs-user-gateway \\\n"
        "    --query 'sort_by(imageDetails,&imagePushedAt)[-1]'"
    )

    H2("Release commands")
    code_block(
        "# Backend\n"
        "git tag v1.0.1 && git push origin v1.0.1\n\n"
        "# Website\n"
        "git tag vweb-1.0.1 && git push origin vweb-1.0.1\n\n"
        "# Mobile\n"
        "git tag vmobile-1.0.1 && git push origin vmobile-1.0.1"
    )

    H1("Appendix D — Required External Accounts Checklist")
    P("Set these up in parallel with AWS work — verification times vary.")

    four_col_table(
        rows=[
            ("AWS account",                 "https://aws.amazon.com",                     "Same day",        "Required for everything"),
            ("Domain registrar (vastusetu.in)", "Route 53 / GoDaddy",                    "Same day",        "Part IX"),
            ("Google Workspace / O365",      "https://workspace.google.com",              "Same day",        "Email setup §9.8"),
            ("GitHub organization (private)","https://github.com/organizations/new",      "Same day",        "Repository hosting"),
            ("Razorpay account",             "https://dashboard.razorpay.com/signup",     "3 days",          "Part XII"),
            ("Google Play Developer",        "https://play.google.com/console/signup",    "Same day (individual) / 3 weeks (org)", "Part X"),
            ("Apple Developer Program",      "https://developer.apple.com/programs/",     "2–6 weeks",       "Part XI"),
            ("DUNS number (for org enroll)", "https://www.dnb.com/duns-number.html",      "1–2 weeks",       "Required for both Apple + Google org accounts"),
            ("Razorpay KYC docs (PAN, GST, etc.)", "Self-prepared",                       "Same day",        "Part XII"),
            ("RERA / SurePass.io account",   "https://surepass.io",                       "1 week",          "External integration §5"),
            ("APISetu (Aadhaar verification)",    "https://www.apisetu.gov.in",          "1–2 weeks",       "External integration §5"),
            ("Google Cloud + Maps API key",  "https://console.cloud.google.com",          "Same day",        "Navigation gateway"),
            ("OpenAI API account",           "https://platform.openai.com",               "Same day",        "Customer support chatbot"),
            ("Firebase project (FCM + Crashlytics)", "https://console.firebase.google.com", "Same day",      "Mobile push notifications"),
            ("Sentry / Datadog (optional)",  "https://sentry.io / https://datadoghq.com", "Same day",        "Application monitoring"),
        ],
        header=["Account / Service", "Sign-up URL", "Time to activate", "Used in"],
    )

    H2("Critical-Path Order of Setup")
    P("Start in this order — many of the steps below depend on earlier "
      "accounts being approved:", italic=True)
    numbered("DUNS number (longest lead time — ~2 weeks)")
    numbered("Apple Developer Program enrollment (DUNS-blocked + 2–4 weeks more)")
    numbered("AWS account + IAM + region setup (Part III)")
    numbered("GitHub organization + secrets (Part II)")
    numbered("Domain + Route 53 (Part IX)")
    numbered("Aurora + Redis + MSK + OpenSearch (Part V)")
    numbered("ECR + first manual image push (Part VI)")
    numbered("ECS cluster + first service (Parts VII + VIII)")
    numbered("Razorpay business account + KYC (Part XII)")
    numbered("Google Play Developer enrollment (Part X)")
    numbered("APISetu + RERA SurePass.io accounts (external integrations)")
    numbered("Mobile builds + TestFlight + Play Console internal testing")
    numbered("App Store + Play Store production submissions")

    P("\nEnd of document. For questions or corrections: open an issue at "
      "github.com/maheshakale-rgb/VastuSetu_01Jun2026 with label 'docs'.",
      italic=True, color=MUTED)


# ═══════════════════════════════════════════════════════════════════════
# MAIN
# ═══════════════════════════════════════════════════════════════════════

if __name__ == "__main__":
    print("Building VastuSetu Setup & Operations Runbook...")
    build_cover()
    build_toc()
    part1_repository()
    part2_pipeline()
    part3_aws_iam()
    part4_vpc()
    part5_data()
    part6_ecr()
    part7_ecs_cluster()
    part8_per_gateway()
    part9_domain()
    part10_android()
    part11_ios()
    part12_razorpay()
    part13_operations()
    part14_postman()
    appendices()

    doc.save(OUTPUT)
    size_kb = os.path.getsize(OUTPUT) / 1024
    print(f"  Wrote {OUTPUT}")
    print(f"  Size: {size_kb:.1f} KB")
