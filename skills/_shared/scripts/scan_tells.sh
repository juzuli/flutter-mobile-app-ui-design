#!/usr/bin/env bash
# scan_tells.sh - mechanical checks for the Flutter AI-tell catalog (tells.md).
#
# Usage:   bash scan_tells.sh [project_root] [--only path/inside/lib.dart ...]
# Env:     MAX_HITS=12   lines shown per tell before truncating
#
# Prints hits grouped by tell number, then metrics and a summary table.
# Hits are LEADS, not verdicts: triage each one per tells.md. Exit code is always 0
# unless the project has no lib/ folder.
#
# Works with macOS (BSD) and GNU tools; handles paths with spaces.

set -u

ROOT="${1:-.}"
shift || true
ONLY=()
if [ "${1:-}" = "--only" ]; then
  shift
  ONLY=("$@")
fi

ROOT="${ROOT%/}"
LIB="$ROOT/lib"
if [ ! -d "$LIB" ]; then
  echo "scan_tells: no lib/ folder under '$ROOT'" >&2
  exit 1
fi

MAX="${MAX_HITS:-12}"
# Theme/token files are allowed to hold raw colors, font sizes, radii, and shadows.
THEME_RE='(/theme/|/themes/|/tokens/|/design_system/|/styles?/|theme[a-z_]*\.dart$|tokens?\.dart$|colou?rs?\.dart$|palette\.dart$|spacing\.dart$|typography\.dart$)'
GEN_RE='\.(g|freezed|gr|config|mocks)\.dart$'

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# File lists (newline-separated, then null-separated for xargs).
if [ "${#ONLY[@]}" -gt 0 ]; then
  for f in "${ONLY[@]}"; do
    case "$f" in /*) echo "$f" ;; *) echo "$ROOT/$f" ;; esac
  done >"$TMP/all"
else
  find "$LIB" -name '*.dart' -type f | grep -vE "$GEN_RE" | sort >"$TMP/all"
fi
grep -vE "$THEME_RE" "$TMP/all" >"$TMP/ui" || true
tr '\n' '\0' <"$TMP/all" >"$TMP/all0"
tr '\n' '\0' <"$TMP/ui" >"$TMP/ui0"

rel() { sed "s|^$ROOT/||"; }

# grep_in <all|ui> <ERE>  -> file:line:text
grep_in() {
  local list="$TMP/$1"0
  [ -s "$list" ] || return 0
  xargs -0 grep -nE -- "$2" <"$list" 2>/dev/null | rel
}

# count_in <all|ui> <ERE> -> number of matching lines
count_in() {
  local n
  n=$(grep_in "$1" "$2" | wc -l | tr -d ' ')
  echo "${n:-0}"
}

SUMMARY="$TMP/summary"
: >"$SUMMARY"

# report <id> <title> <hits-text> [note]
report() {
  local id="$1" title="$2" hits="$3" note="${4:-}" n=0
  [ -n "$hits" ] && n=$(printf '%s\n' "$hits" | wc -l | tr -d ' ')
  printf '%-5s %-46s %s\n' "#$id" "$title" "$n" >>"$SUMMARY"
  [ "$n" -eq 0 ] && return 0
  printf '\n#%s %s  (%s)\n' "$id" "$title" "$n"
  [ -n "$note" ] && printf '   note: %s\n' "$note"
  printf '%s\n' "$hits" | head -n "$MAX" | sed 's/^/   /'
  [ "$n" -gt "$MAX" ] && printf '   ... %s more\n' "$((n - MAX))"
  return 0
}

check() { # check <id> <title> <all|ui> <ERE> [note]
  report "$1" "$2" "$(grep_in "$3" "$4")" "${5:-}"
}

echo "Flutter AI-tell scan: $ROOT"
echo "files: $(wc -l <"$TMP/all" | tr -d ' ') dart files ($(wc -l <"$TMP/ui" | tr -d ' ') outside theme/token files)"
echo "Hits are leads, not verdicts. Triage each per tells.md."

# ---------------------------------------------------------------- A. Visual
emoji_hits=""
if [ -s "$TMP/all0" ]; then
  emoji_hits=$(xargs -0 perl -CSD -ne 'print "$ARGV:$.:$_" if /[\x{1F000}-\x{1FAFF}\x{2600}-\x{27BF}\x{2B00}-\x{2BFF}\x{FE0F}]/; close ARGV if eof' <"$TMP/all0" 2>/dev/null | rel)
fi
report 1 "EMOJI ICON / emoji in UI strings" "$emoji_hits"

check 2 "TEMPLATE PURPLE" all \
  'Colors\.(deepPurple|purple|indigo|deepPurpleAccent|purpleAccent)|0x[fF]{2}(6366[fF]1|7[cC]3[aA][eE][dD]|8[bB]5[cC][fF]6|6750[aA]4|[aA]855[fF]7|4[fF]46[eE]5)'
report 2g "  gradients (LinearGradient, >1 triage)" "$(grep_in ui 'LinearGradient\(|RadialGradient\(|SweepGradient\(')"

# Card wrappers per UI file: Card( or BoxDecoration with boxShadow.
cards=""
while IFS= read -r f; do
  [ -n "$f" ] || continue
  c=$(grep -cE 'Card\(|boxShadow:' "$f" 2>/dev/null || true)
  if [ "${c:-0}" -gt 3 ]; then cards+="$(echo "$f" | rel): $c card/shadow wrappers"$'\n'; fi
done <"$TMP/ui"
report 3 "CARD-STACK SCREEN (>3 per file)" "${cards%$'\n'}" "feeds of discrete objects are exempt"

report 4 "ICON CHIP / low-alpha tint" "$(grep_in ui \
  'withOpacity\(0?\.(0[5-9]|1[0-9]?|2[0-5]?)\)|withValues\(alpha: ?0?\.(0[5-9]|1[0-9]?|2[0-5]?)\)|withAlpha\(([1-5][0-9]|6[0-4])\)' |
  grep -vE 'BoxShadow|shadowColor|Colors\.black')"
check 5 "SHADOW SOUP (BoxShadow outside theme)" ui 'BoxShadow\('
check 6 "GRAY SOUP / inline colors" ui \
  'Colors\.(grey|gray|black|white|blueGrey)([0-9]+)?(\[[0-9]+\]|\.shade[0-9]+)?|Color\(0x[0-9a-fA-F]{8}\)|Color\.fromARGB|Color\.fromRGBO' \
  'token/theme files are exempt; Colors.white on a photo scrim or Colors.transparent is fine'
check 7 "FLOATING PILL / bottom magic number" ui \
  'bottom: ?([2-9][0-9])(\.0)?[,)]|StadiumBorder\(' 'triage: is it a footer CTA hovering at a fixed offset?'
check 9 "GLASS SPAM (blur)" ui 'BackdropFilter\(|ImageFilter\.blur' 'allowed: iOS bar chrome via GlassSurface (platform-chrome.md); never cards/content'
check 10 "BADGE CONFETTI" ui "'(NEW|HOT|PRO|BETA)'|\"(NEW|HOT|PRO|BETA)\""
check 11 "OVERSIZED RADIUS (>= 20)" ui 'circular\((2[0-9]|[3-9][0-9]|[1-9][0-9]{2})(\.0)?\)'
check 12 "INLINE TYPE RAMP (fontSize outside theme)" ui 'fontSize: ?[0-9]'
check 13 "FONT CONVERGENCE" all \
  "GoogleFonts\.(poppins|nunito|montserrat|quicksand|lato|inter|raleway)|fontFamily: ?['\"](Poppins|Nunito|Montserrat|Quicksand|Lato|Inter|Raleway)"
dark_count=$(count_in all 'darkTheme:')
forced=$(grep_in all 'themeMode: ?ThemeMode\.(light|dark)')
light_only="$forced"
if [ "$dark_count" -eq 0 ]; then
  light_only="(no darkTheme: anywhere in lib/)${forced:+$'\n'$forced}"
fi
report 14 "LIGHT-ONLY THEME" "$light_only"
check 15 "MATERIAL 2 RELICS" all \
  'useMaterial3: ?false|primarySwatch|BottomNavigationBar\(|ButtonBar\(|accentColor|colorScheme\.(background|onBackground|surfaceVariant)|\.copyWith\(background:'
check 16 "STALE API (analyzer also flags)" all \
  '\.withOpacity\(|WillPopScope|textScaleFactor|MaterialStateProperty|MaterialState\.|activeColor:'

# ---------------------------------------------------------------- B. Structural
mapped=""
while IFS= read -r f; do
  [ -n "$f" ] || continue
  if grep -qE 'SingleChildScrollView|ListView\(|Column\(' "$f" 2>/dev/null; then
    m=$(grep -nE '\.map\(' "$f" 2>/dev/null | sed "s|^|$(echo "$f" | rel):|")
    [ -n "$m" ] && mapped+="$m"$'\n'
  fi
done <"$TMP/ui"
report 17 "MAPPED COLUMN (.map in scroll file)" "${mapped%$'\n'}" 'unbounded data = hard fail; bounded static lists are fine'
check 18 "MAGIC PADDING-TOP" ui \
  'top: ?([3-9][0-9])(\.0)?[,)]|padding\.top ?\+|MediaQuery\.of\(context\)\.padding\.top'
chev=$(count_in ui 'chevron_right|arrow_forward_ios|keyboard_arrow_right|CupertinoIcons\.(forward|chevron_forward|right_chevron)')
push=$(count_in ui 'Navigator\.(of\(context\)\.)?push|\.push\(|\.pushNamed\(|context\.(go|push)\(|GoRouter\.of')
check 19 "CHEVRON EVERYWHERE" ui \
  'chevron_right|arrow_forward_ios|keyboard_arrow_right|CupertinoIcons\.(forward|chevron_forward|right_chevron)' \
  "chevrons: $chev, push/go calls: $push - more chevrons than pushes means chevrons on non-navigating rows"
report 20 "HAND-ROLLED MODAL (scrim)" "$(grep_in ui 'Colors\.black(54|45|38|87)|Colors\.black\.with(Opacity|Values)\(' |
  grep -vE 'BoxShadow|shadowColor')" 'triage: a dark overlay + bool flag inside a Stack?'
check 21 "DRAWER AS PRIMARY NAV" ui '(^|[^a-zA-Z])(Drawer|NavigationDrawer)\(|drawer:'
check 22 "FIXED-PIXEL LAYOUT" ui \
  'width: ?([2-9][0-9]{2})(\.0)?[,)]|size\.width ?\* ?0?\.[0-9]|sizeOf\(context\)\.width ?\* ?0?\.[0-9]'
check 23 "TAP TARGET STRIPPED" ui \
  'constraints: ?(const )?BoxConstraints\(\)|MaterialTapTargetSize\.shrinkWrap|VisualDensity\.compact|minimumSize: ?(const )?Size\.zero'
check 24 "KEYBOARD ROULETTE" ui 'resizeToAvoidBottomInset: ?false' 'also shoot form screens with ShotVariant.keyboard'
check 26 "POSTER SCREEN (centered column)" ui 'MainAxisAlignment\.center' 'fine for empty/auth/interstitial; triage data screens'
cont=$(count_in ui 'Container\(')
report 28 "CONTAINER SOUP (informational)" "$([ "$cont" -gt 15 ] && echo "$cont Container( calls outside theme files")"
check 29 "NESTED SCROLL HACK" ui 'shrinkWrap: ?true|NeverScrollableScrollPhysics'

# ---------------------------------------------------------------- C. Navigational
check 32 "FIVE-TABS-PLUS-FAB" all 'centerDocked|FloatingActionButtonLocation\.center'
check 33 "SETTINGS/LOGOUT TAB (check labels)" all "label: ?['\"](Settings|Log ?out|Profile)['\"]" 'only a finding when the label is a bottom-nav destination'
check 34 "CUSTOM ROUTE (kills swipe/predictive back)" all 'PageRouteBuilder\('
check 35 "MANUAL BACK BUTTON" ui 'Icons\.arrow_back|Icons\.arrow_back_ios|CupertinoIcons\.(back|chevron_back)|automaticallyImplyLeading: ?false'
check 37 "POP TRAP" all 'WillPopScope|canPop: ?false'
check 54 "DATED PLATFORM CHROME (bars)" all 'BottomNavigationBar\(|CupertinoTabBar\(|CupertinoTabScaffold\(|bottomNavigationBar:' 'triage with iPhone + Android shots: floating glass bar on iOS, NavigationBar on Android (platform-chrome.md)'

# ---------------------------------------------------------------- D. Copy
check 39 "GREETING HEADER" ui "['\"](Welcome back|Hello,|Hi,|Hey,|Good (morning|afternoon|evening))"
check 40 "THREE-SLIDE ONBOARDING" ui 'PageView(\.builder)?\(|SmoothPageIndicator|DotsIndicator'
check 41 "DIALOGS FOR EVERYTHING" ui 'showDialog|showCupertinoDialog|showAdaptiveDialog|AlertDialog\(' 'allowed: destructive/irreversible confirmations only'
copy_hits=$(grep_in ui "(['\"][^'\"]*(—|–)[^'\"]*['\"])|(['\"][^'\"]*! ?['\"])|John Doe|Jane Doe|Acme|[Ll]orem ipsum|[Ss]uccessfully|Awesome!|Oops")
report 42 "EXCLAMATION VOICE / em dash / fake data" "$copy_hits"
fields=$(count_in ui '(TextField|TextFormField|CupertinoTextField)\(')
labels=$(count_in ui 'labelText:|label: ?(const )?Text\(')
hints=$(count_in ui 'hintText:')
kbd=$(count_in ui 'keyboardType:')
autofill=$(count_in ui 'autofillHints:')
action=$(count_in ui 'textInputAction:')
pal=""
if [ "$fields" -gt 0 ] && { [ "$labels" -lt "$fields" ] || [ "$autofill" -eq 0 ] || [ "$kbd" -eq 0 ]; }; then
  pal="fields: $fields  labels: $labels  hintText: $hints  keyboardType: $kbd  autofillHints: $autofill  textInputAction: $action"
fi
report 43 "PLACEHOLDER-AS-LABEL (field metrics)" "$pal"

# ---------------------------------------------------------------- E. Motion & interaction
check 44 "SILENT TAP (GestureDetector / killed splash)" ui \
  'GestureDetector\(|splashColor: ?Colors\.transparent|highlightColor: ?Colors\.transparent|NoSplash\.splashFactory'
check 45 "INKWELL (check child for invisible ink)" ui 'InkWell\('
check 46 "SPINNER-ONLY LOADING" ui 'CircularProgressIndicator|CupertinoActivityIndicator|!snapshot\.hasData'
builders=$(count_in ui '(FutureBuilder|StreamBuilder)')
errs=$(count_in ui 'hasError|\.error\b|AsyncError|error:')
refresh=$(count_in ui 'RefreshIndicator|CupertinoSliverRefreshControl')
states=""
if [ "$builders" -gt 0 ] && [ "$errs" -lt "$builders" ]; then
  states="FutureBuilder/StreamBuilder: $builders  error branches: $errs  RefreshIndicator: $refresh"
fi
report 47 "MISSING STATES (builder metrics)" "$states"
check 48 "HAPTICS (check vocabulary)" ui 'HapticFeedback\.'
check 49 "DECORATIVE ENTRANCE" ui '\.animate\(\)|FadeInDown|FadeInUp|SlideInUp|AnimationLimiter|staggered'
reduced=$(count_in all 'disableAnimations')
scal=$(grep_in all 'TextScaler\.noScaling|textScaler: ?(const )?TextScaler\.linear\(1(\.0)?\)|textScaleFactor: ?1(\.0)?[,)]')
anim=$(count_in ui 'AnimationController|Animated[A-Z][a-zA-Z]*\(|\.animate\(')
if [ "$anim" -gt 0 ] && [ "$reduced" -eq 0 ]; then
  scal="${scal:+$scal$'\n'}($anim animation sites, 0 checks of MediaQuery.disableAnimationsOf)"
fi
report 50 "IGNORED USER SETTINGS" "$scal"

# ---------------------------------------------------------------- F. Behavioral & a11y
ib=$(count_in ui 'IconButton(\.[a-zA-Z]+)?\(')
tt=$(count_in ui 'tooltip:')
sem=""
if [ "$ib" -gt "$tt" ]; then sem="IconButton: $ib  tooltip: $tt (each icon-only button needs a tooltip/label)"; fi
report 53 "MISSING SEMANTICS (metrics)" "$sem"

echo
echo "================ summary (tell, check, hits) ================"
sort -t'#' -k2 -n "$SUMMARY" | awk '$NF != "0"'
echo "(tells with 0 hits omitted; tells 8, 25, 27, 30, 31, 36, 38, 51, 52 need code reading or screenshots)"
