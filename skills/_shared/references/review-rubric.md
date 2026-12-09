# Design Review Rubric

The audit method shared by `flutter-design-review`, `flutter-redesign-screen`, and
`flutter-redesign-app`. It produces rated findings, two headline scores, and a
regression baseline.

## Contents
- [The two passes](#the-two-passes)
- [First-impression narration](#first-impression-narration)
- [The Trunk Test](#the-trunk-test)
- [Finding format & impact ratings](#finding-format--impact-ratings)
- [The ten categories](#the-ten-categories)
- [Scoring math](#scoring-math)
- [The baseline file & regression deltas](#the-baseline-file--regression-deltas)
- [Honesty rules](#honesty-rules)

## The two passes

**Static pass (always possible):** stack sniff (pubspec, `lib/` layout, theme files,
router, state library), run `scripts/scan_tells.sh` and triage every hit, run
`flutter analyze`, then read the code against the ten categories below. Every scan hit
becomes a finding or is dismissed with a one-line reason.

**Visual pass (almost always possible in Flutter):** render the screens with the
`design_shots.dart` harness (screenshots.md) - light, dark, large text, plus the
keyboard variant for forms and the small device for anything with rows of text. This
is real rendering of the real widgets, headless, no simulator. When a simulator or
emulator is available and the user wants it, a live run adds what the harness cannot
show: real keyboard behavior, scrolling feel, haptics, platform fonts, network images.

Per screen in the visual pass: look at the shots, write the first-impression narration,
run the Trunk Test, check tap-target sizes against the code, and open every
`*.errors.txt` the harness wrote (layout overflows are findings). Always include:
- a **scrolled** shot: does content slide under the status bar, notch, or a floating bar
  with no bar or scrim behind it?
- the screen **inside the app shell** on iPhone and Android: are the tab bar and top bar
  current for each platform (tell 54, platform-chrome.md), or a 2018 Material 2 bar?

## First-impression narration

Before analyzing a rendered screen, record the 5-second reaction in first person,
present tense: where the eye lands first, second, what gets skipped, what feels off.
Two to four sentences, no hedging. ("My eye goes to the purple header, then the three
stat tiles; I skip the tiles' labels because the emoji are bigger than the numbers. The
plant list starts below the fold and every row looks equally urgent.")

The narration is evidence for findings, not a finding itself. Only write it from a
rendered screen (a shot or a device). In a code-only review, write "N/A: no rendered
screens" rather than imagining a first impression from code.

## The Trunk Test

Drop onto each screen cold and answer:
1. What app is this?
2. What screen am I on?
3. Where am I in the app's structure?
4. How do I get back?

Score PASS / PARTIAL / FAIL per screen. **A FAIL is automatically a high-impact
finding** regardless of polish - a phone has no persistent chrome to rescue a
disoriented user. Grade Q1 only on entry screens (tab roots, deep-link landings);
interior screens are graded on Q2-Q4. PARTIAL = one graded question shaky; FAIL = the
user would not know where they are or how to get back.

## Finding format & impact ratings

```
FINDING-012 [high | states] Plant list has no error or empty state
  where: lib/screens/home_screen.dart:68 (FutureBuilder)
  evidence: scan #47 "builders: 1 error branches: 0"; home-iphone-light.png shows spinner only
  tell: #47
  fix: switch over loading/empty/error/data with RefreshIndicator (skeletons.md, state cycle)
```

Impact ratings:
- **high** - breaks usability, trust, accessibility, or platform expectations: Trunk Test
  FAIL, submit hidden behind the keyboard, trapped back button, unreadable contrast,
  layout overflow (yellow-black stripes), destructive action with no confirmation,
  global text-scaling disabled.
- **medium** - visibly wrong but recoverable: gray soup, inline type ramp, chevrons on
  switch rows, spinner-only loading, dialogs for success messages, card-stack layout,
  missing dark mode.
- **polish** - detail-level: radius drift on one component, container soup, a slightly
  overshooting animation.

Number findings sequentially and keep numbers stable within a report and across the
baseline (a fixed finding keeps its number with `status: fixed`).

## The ten categories

1. **Navigation & IA** - destinations, containers, header ownership, back behavior,
   deep links (navigation.md)
2. **Screen anatomy** - safe areas, AppBar ownership, thumb zone, spacing scale,
   top-alignment (flutter-mobile-app-ui-design 5)
3. **Typography** - text roles from the theme, hierarchy, scaling, overflow (6.1)
4. **Color & theming** - roles not values, one accent, dark mode parity, contrast (6.2)
5. **Surfaces & grouping** - card discipline, tone over shadow, shape lock (6.3)
6. **States** - loading / empty / error / refresh / offline (6.4)
7. **Interaction & motion** - press feedback, ripples, tap targets, motion with a job,
   reduced motion (7)
8. **Forms & input** - labels, keyboard types, autofill, actions, keyboard handling (5)
9. **Performance signals** - builders vs mapped lists, nested scroll hacks, blur,
   rebuild scope, image sizing (8)
10. **Copy & content** - voice, greetings, exclamation, em dashes, fake data (6.7)

## Scoring math

Mechanical, no vibes. Score numerically, report as letters.

Per category: start at 4.0; each **high** finding subtracts 1.0; each **medium**
subtracts 0.5; **polish** subtracts nothing (listed, not scored). Floor 0. **A category
with nothing in scope to judge (no forms on a dashboard, no motion on a static list) is
N/A and left out of the mean**; counting it as 4.0 launders real problems into a better
letter.
Letter bands: A >= 3.7 · A- >= 3.4 · B+ >= 3.1 · B >= 2.7 · C+ >= 2.1 · C >= 1.7 ·
D >= 0.7 · F below.

- **Design Score** = the mean of the applicable categories, as a letter, then **capped by
  open high-impact findings: 1-2 open → at most B; 3-5 → at most C; 6 or more → at most
  D.** A mean lets clean categories dilute trust-breaking defects; the caps keep the
  letter honest.
- **AI Slop Score** = how template-like the scope looks, from the number of **distinct
  tells present** (each tell counts once however many lines hit it; with several
  screens in scope, average per screen and count the shared shell with each tab root):
  0-2 **A** · 3-4 **B** · 5-7 **C** · 8-12 **D** · 13+ **F**. It measures template-ness,
  not correctness: an app built against the catalog can score A on slop and still carry
  real defects. When a real defect recurs and maps to no tell, propose it as a new tell.
- **Sanity check before reporting.** If your own first impression calls the screen
  generic, templated, or broken and the letters come out B or better, the math was
  misapplied: recheck the N/A categories, the high-finding cap, and the tell count.

What the letters mean, for the reply: **A** ship it · **B** solid, a few fixable issues
· **C** works, but looks generated or has real problems · **D** needs a redesign · **F**
broken or unusable in places.

Show the arithmetic compactly (category, highs, mediums, value, letter; N/A rows marked)
so the user can check it.

## The baseline file & regression deltas

Write `design-baseline.json` at the project root on every review or redesign run:

```json
{
  "tool": "flutter-design-review",
  "version": 1,
  "date": "2026-12-08",
  "scope": ["lib/screens/home_screen.dart"],
  "designScore": "C",
  "slopScore": "D",
  "categories": { "navigation": "B", "states": "D" },
  "findings": [
    { "id": "FINDING-012", "impact": "high", "category": "states", "tell": 47,
      "summary": "Plant list has no error or empty state", "status": "open" }
  ],
  "shots": "test/design_shots/shots/before/",
  "unverified": ["real keyboard on device", "network images"]
}
```

If a baseline exists: report the delta first (per-category letter changes, new
findings, resolved findings), then the full report. Refresh the same file; never fork a
second baseline.

**Report-only mode writes only review artifacts, never test or app files:**
`design-baseline.json` at the project root and a `design-review/` folder (the full
report and the shots it cites). Render in a temporary copy of the project so no harness
or test file lands in the user's `test/` folder. Tell the user both are safe to delete.
If the user asked for zero writes, write nothing and put everything in the reply.

## Honesty rules

- State which passes ran. If no shots were rendered, say: "No screens were rendered; the
  visual checks (overflow, safe areas, dark mode, text scaling, keyboard) are not
  verified." If shots ran but no device: "Rendered headlessly; real keyboard, scrolling,
  haptics, platform fonts, and network images are not verified."
- Harness artifacts are not app defects: emoji drawn as boxes in Cupertino-styled text, Roboto
  standing in for SF Pro on non-Mac hosts, SF weights between Regular and Bold, blank
  network images (screenshots.md). Never file findings on them.
- A dismissed scan hit gets its one-line reason in the report.
- Scores follow the math. Do not round up because the app is "almost there".
