---
name: flutter-design-review
description: Audit the UI design of a Flutter app or screen without changing its code - scans for AI-generated-UI tells, renders the real screens headlessly (light, dark, large text, keyboard), writes numbered findings rated high/medium/polish with evidence, computes a Design Score and an AI Slop Score, and saves a design-baseline.json so later redesigns show a delta. Use whenever someone asks to review, audit, critique, rate, score, or sanity-check the design, UI, UX, look, or polish of a Flutter app, screen, or widget ("what's wrong with this screen?", "does this look professional?", "is my app's UI any good?"), including before a redesign. Report-only by default; fixes happen only if the user asks, via flutter-redesign-screen's loop.
---

# flutter-design-review: Audit, Don't Touch

Produces an honest, evidence-backed design report for a Flutter app or screen. It does
not edit app code. Part of the flutter-mobile-app-ui-design suite.

Read in full before starting:
- `../_shared/references/review-rubric.md` - passes, narration, Trunk Test, finding
  format, the ten categories, scoring math, baseline, honesty rules
- `../_shared/references/tells.md` - the findings vocabulary
- `../_shared/references/screenshots.md` - how to render the screens

Judge against `../flutter-mobile-app-ui-design/SKILL.md` (sections cited as 5, 6.2, ...) and the
blocks in `../_shared/blocks/` for archetype screens.

## Flow

1. **Scope.** Which screens? A named screen or flow → those. "The app" → every tab root
   plus the primary flow from each (reconstruct the route tree from the router or the
   `Navigator` calls if there is no Nav Read). Say the scope in one line.
2. **Stack sniff.** `pubspec.yaml`, `flutter --version`, theme location, router, state
   library, `MOBILE-DESIGN.md` (if present, judge against its commitments, not your
   own preferences), and an existing `design-baseline.json` (if present, this run reports a delta).
3. **Static pass.**
   - `bash ../_shared/scripts/scan_tells.sh <project_root>` (add `--only <files>` for a
     screen-scoped review) and triage every hit: finding, or dismissed with a reason.
   - `flutter analyze` - deprecated APIs and warnings in scope are evidence for tell 16.
   - Read each in-scope screen against the ten categories; look for the tells the scan
     cannot see (8, 25, 27, 30, 36, 38, 51, 52).
4. **Visual pass.** Render in a **temporary copy** of the project (`cp -R` it to a temp
   folder; skip `build/` and `.dart_tool/`) so the user's `test/` folder gets no harness
   or test files. In the copy, add `../_shared/assets/design_shots.dart` under
   `test/design_shots/`, write one shot test per screen with realistic fake data, and run
   with `--dart-define=SHOT_PHASE=review`. Variants: light, dark, large text; a scrolled
   shot; the screen inside the app shell on iPhone and Android; `keyboard` for forms and
   `ShotDevice.small` for text-heavy rows. Open every PNG and every `*.errors.txt`. Then,
   per screen: first-impression narration, Trunk Test. If rendering is impossible (no
   SDK, build broken), continue static-only and say so.
5. **Findings.** Numbered `FINDING-001...` in the rubric format, each with `where`,
   `evidence` (scan line, analyzer line, or shot file), `tell` when one maps, and a
   concrete `fix` in plain words (what to change and where). The report is for the
   user: name the pattern and the Flutter widget ("swap the FutureBuilder for a
   loading/empty/error switch"), and keep skill file names and section numbers out of
   it. Tell numbers may appear with their name ("tell #47, missing states").
6. **Score.** Rubric math: applicable categories only (N/A left out), Design Score capped
   by the number of open high findings, AI Slop Score from the count of distinct tells.
   Run the rubric's sanity check against your own first impression.
7. **Save.** Write or refresh `design-baseline.json` (format in the rubric). Write the
   full report (template below) to `design-review/report.md` and copy the shots it cites
   to `design-review/shots/`, both at the project root. Delete the temporary copy.
8. **Reply** in the short format below. Lead with the delta if a baseline existed.

## The reply (what the user reads)

The user asked a question; answer it in plain words. Aim for 400-700 words. The
full report holds the detail.

```markdown
**Verdict:** <one or two sentences: what the screen is, how bad, the biggest problem.>

**Design: C · AI Slop: F**: <one line on what each letter means here, e.g. "works, but
has five serious problems" / "nearly every AI-template default is present">

**What's wrong, worst first**
1. <problem in plain words>: <where / what you saw> → <the fix in one line>
2. ...
(5-7 items; the rest are in the full report)

**What's working:** <1-3 things to keep>

**Fix first:** <the 2-3 changes that move the score most, in order>

Full report with all <N> findings, the score table, and screenshots:
`design-review/report.md`. I also wrote `design-baseline.json` so the next review can
show what changed. Both are safe to delete. No app code was changed.
<one line on what was not verified>
```

Write for someone who has not read this skill: no skill file names, section numbers, or
bare tell numbers in the reply (name the pattern instead: "a purple gradient header").
Tell numbers belong in the full report.

## Full report template (`design-review/report.md`)

```markdown
# Design review: <scope>

Passes: static ✓ · rendered headless ✓ (iphone/android light/dark/large-text, scrolled, in shell) · device ✗
Shots: design-review/shots/

## Scores
**Design: C · AI Slop: F**  (Design capped at C: 5 high findings open · 27 distinct tells)

| Category | High | Medium | Value | Letter |
|---|---|---|---|---|
| Navigation & IA | 1 | 1 | 2.5 | C+ |
| Forms & input | - | - | N/A | - |
| ... | | | | |

## First impressions
<per screen, 2-4 sentences, first person, from the rendered shots>

## Trunk Test
| Screen | Result | Why |

## Findings
### High
FINDING-001 [high | forms] Save button hidden behind the keyboard
  where: ... evidence: ... tell: #24 (keyboard roulette) fix: <plain words>
### Medium
### Polish

## Dismissed scan hits
- #26 lib/main.dart:95 MainAxisAlignment.center - empty "coming soon" placeholder, correct use

## What's working (keep these)

## Not verified
<live-device-only checks, harness limits>

## Suggested next step
```

## Rules

- **Report-only.** The only files written are `design-baseline.json` and the
  `design-review/` folder (report + cited shots). Nothing in `lib/` or `test/`, no
  dependency changes; render in a temporary copy. If the user asked for zero writes,
  write nothing and put the report and baseline JSON in the reply.
- **Evidence or it is not a finding.** Every finding cites a line, a scan hit, or a shot.
  Style opinions without evidence go in "Polish" at most.
- **Harness artifacts are not findings**: emoji as boxes in Cupertino-styled text, Roboto
  standing in for SF Pro on non-Mac hosts, blank network images (screenshots.md).
- **Scores follow the math.** No rounding up for "almost there".
- **Fix mode is opt-in.** If the user asks to fix, switch to `flutter-redesign-screen`
  (one screen) or `flutter-redesign-app` (many), using this report as the audit.
