# Decisions: GPSClass
<!-- Kit v0.9. Append-only: add entries at the bottom; never edit an old one. To change a decision, add a new entry that says "supersedes D###". Decisions in the words of the person who made them. -->

## Entry format

```
## D### · YYYY-MM-DD HH:MM ET · <who decided>
<What was decided.>  ← <Q-ID or S-ID it answers, if any>
Why: <reason>
Affects: <W-IDs, files, skills>
```

---

## D001 · 2026-12-27 · Sean Brennan (sbrennan@psu.edu)
Set up this repo from Claude_BrennanStarterKit with profiles core, matlab.
Why: uniform behavior across projects.
Affects: CLAUDE.md, .claude/, Documents/Claude/.

## D002 · 2026-12-27, before 04:13 ET · Sean Brennan, passed on by the Kit's session (not in Sean's own words)
No private files in this repo (Never open: none). Project code GPS, icon 🛰️. MATLAB R2025b on this computer.
Why: answers to the Kit's set-up questions.
Affects: CLAUDE.md, CLAUDE.local.md.

## D003 · 2026-12-27, 04:22 to 04:26 ET · Sean Brennan, passed on by the Kit's session (not in Sean's own words)
Both goals stand: right conversions shown by tests (G1), and install and run from the README alone (G2).  ← Q001 A (Kit Q372)
Affects: work_queue.md, Goals.

## D004 · 2026-12-27, 04:22 to 04:26 ET · Sean Brennan, passed on by the Kit's session (not in Sean's own words)
Keep `Python/` as an old copy, with a note that it is not maintained and its two faults; change nothing else in it.  ← Q003 B (Kit Q376)
Affects: W008, Python/README_PYTHON.md.

## D005 · 2026-12-27 04:26 ET · the Kit's session (Q002 was not put to Sean)
Treat every method name and output shape of the class as in use, and change none; ask RepoCensus who uses it.  ← Q002
Affects: W009, every change to Functions/.

## D006 · 2026-12-27 04:31 ET · Claude, open to change by Sean
A 3 x 3 input to `ENU2WGSLLA` is read as three points, one per row.
Why: 3 x 3 fits both shapes; one point per row is the documented shape and the one `WGSLLA2ENU` gives. Cost: exactly three points given on their side (for example straight from `WGSXYZ2ENU`, which gives 3 x N) came out right before and now do not.
Affects: B001, Functions/GPS.m, callers (asked in REQ_GPSClass_W009).

## D007 · 2026-12-27 04:37 ET · Sean Brennan, passed on by the Kit's session (not in Sean's own words)
The test track base station's altitude, 344.189 m, is in the WGS 84 datum.
Why: a source for what `Functions/GPS.m` says (altitude above the WGS84 ellipsoid).
Affects: nothing to change.

## D008 · 2026-12-27 04:46 ET · Sean Brennan, by click in this repo's chat
"Yes, download once" (DebugTools_v2023_04_22, for the clean install test) and "Yes, update it" (`CLAUDE.md`, facts only).  ← Q004 A, Q005 A
Affects: W010, W011.

## D009 · 2026-12-27, between 04:48 and 05:00 ET · Sean Brennan, by click in this repo's chat
Remove `Releases/` and `Images/Old/` ("Remove both"). Replace the two root scripts by the template's names and move the sample files ("Yes, replace them"). For `fcn_compareCSConversion` and `fcn_setFigureFormat`: "(B) but keep wrapped versions of their old name that exposes a warning and indicates the fix."  ← Q006 A, Q007 A, Q008 B
Why: the move to IVSG template v1.10. The Kit's session passed on Sean's word of 04:45: "No releases of repos that have known issues".
Affects: W012, script_demo_GPS.m, DemoScripts/, Functions/, Data/, Images/.
Later the same morning, also by click: "Yes, update it" (`CLAUDE.md` after the template move, facts only).  ← Q009 A

## D010 · 2026-12-27 10:49 ET · Sean Brennan, in the Kit's chat, passed on by the Kit
"For GPS, there's still some functions that don't follow the template format: fcn_GPS_<name>. There's 2 of them: fcn_compareCSConversion and fcn_setFigureFormat. These are simple name changes and can start now."
State then: both were already renamed in commit 5a72c99, and the files with the old names are the wrappers of D009. They stay, unless Sean says otherwise.
Affects: W014, style_exceptions.md.

## D011 · 2026-12-27 10:58 ET · Sean Brennan, in the Kit's chat, passed on by the Kit
"The bug it found with 3 points is a real one, and Sean has hit it before. A big issue is that there is mixed formatting of inputs, for example allowing 3xN versus Nx3. Sean (and MATLAB defaults) prefer Nx3 formatting. Sean's suggestion is to enforce this, consistently, throughout GPS and throw warnings, but not errors, to anyone still using 3xN. The real problem arises in situations where N=3, causing the 3-point problem found here. The best and probably only way to avoid this is to disambiguate this with clear consistency and documentation in the headers. Another check would be to look for out-of-bounds data entries such as LLA data where lat or lon is outside the (-180 to 180 deg) long range, and (-90 to 90deg) range for lat, and (-500 to 15000meters) range for altitude."
Affects: W015, every method and function that takes points; confirms D006.

## D012 · 2026-12-27, between 11:01 and about 11:20 ET · Sean Brennan, by click in the Kit's chat, passed on by the Kit
1. `WGSXYZ2ENU` and `ENU2WGSXYZ` give N x 3 from this release on: "A, but as mentioned, let's add a warning. And as well, let us put an item into RepoCensus to find all repos that would be callers to fix this where we can." (The Kit's A was "Nx3 now".) The Kit reads "a warning" as: once per MATLAB session, with its own identifier. One point is 1 x 3 from every method: the Kit's reading of "consistently, throughout GPS".
2. Latitude outside -90 to 90 or longitude outside -180 to 180 degrees is always an error, in the class too. Altitude outside -500 to 15000 m is a warning.
3. Yes to a warning for three XYZ points that seem to be in columns.
← Q011 B, Q010 (neither option)
Affects: W016. Supersedes D005 for the output layout of the four class methods.
Later the same day, by click in this repo's chat (read at 15:15): "Yes, update it" (`CLAUDE.md`, the facts about points).  ← Q012 A

## D013 · 2026-12-27 15:25 ET · Sean Brennan, in the Kit's chat, passed on by the Kit
"Release is blocked until all fixes are in, template is followed, and all items that can reasonably be fixed are fixed. Incorrect naming convention on functions is clearly a fixable item."
Affects: W017, W018, the release GPSClass_v2026_12_27 (its request of 3:16 PM is withdrawn).

## D014 · 2026-12-27, just after 15:25 ET · Sean Brennan, by click in the Kit's chat, passed on by the Kit
"Delete both" (Kit Q400 A): the files `fcn_compareCSConversion.m` and `fcn_setFigureFormat.m`, which still had the old names. Old code that calls them stops with an "undefined function" error; the release notes give the new names.  ← Q013 A
Affects: W018, README.md, style_exceptions.md. Supersedes D009 for these two files (the wrappers of Q008).

## D015 · 2026-12-27 15:39 ET · Sean Brennan, in the Kit's chat, passed on by the Kit
"Ah - this makes sense now. Sean's practice of handling deprecated codes (and wrappers for the same) is to explicitly move code into a DEPRCATED folder which is a subfolder within Functions. We should make this more explicit in Template (send a message), if it isn't there already. And for now, let's suggest that here to GPS that a DEPRECATED folder would be a good option. And please give GPS Sean's apologies about this confusion, but the unspoken convention and the mix-up in requests that resulted from that."
So the two old names are back as wrappers that warn, with their tests, in `Functions/DEPRECATED/`, and will be removed in a later release.  ← Q013
Affects: W018, README.md, style_exceptions.md. Supersedes D014.

## D016 · 2026-12-27 15:54 ET · Sean Brennan, by click in the Kit's chat, passed on by the Kit
"Accept both forms" (Kit Q402 A): the six conversions and `fcn_GPS_compareCSConversion` also take the figure number as `FigNum=`, with `FigNum=-1` as fast mode. The older form goes on working with the same results.  ← Q014 A
Affects: W018.

## D017 · 2026-12-27 15:56 ET · Sean Brennan, in the Kit's chat, passed on by the Kit
Kit Q403, first "Yes, keep all three". What still holds: the class keeps the name `GPS` (with `script_test_GPS.m`), and five functions have no `FigNum` option (named in `style_exceptions.md`). At 15:57, on the class: "GPS repo contains a class-style function (GPS), that may require Template to better define. So GPS has some leeway in how to handle this, especially as this is the first repo to push this through the review process."  ← Q015
Affects: W018, style_exceptions.md.

## D018 · 2026-12-27, just before 16:00 ET · Sean Brennan, in the Kit's chat, passed on by the Kit
"B, but with context: Sean wants all functions that use GPS to be checked, due to the 3 points error possibility. So now is absolutely the best time to rename properties for consistency." The public properties of the class, and the method inputs named after them, are camelCase from this release on. The old names are errors, not aliases, so that every caller is looked at.  ← Q015 (third part)
Affects: W019, README.md. Replaces, for the property names, the first answer in D017 and the "in use" rule of D005.

## D019 · 2026-12-27 21:21 ET · Sean Brennan, in this repo's chat
"Yes, correct them": three facts in `CLAUDE.md` (the folder of the two old function names, the new property names, `FigNum=` in seven functions).  ← Q017 A
Affects: W018, CLAUDE.md.

## D020 · 2026-12-28 07:42 ET · Sean Brennan, by click in this repo's chat
"Yes, section names": `CLAUDE.md` names the README's sections instead of its line numbers, which go out of date.  ← Q018 A
Affects: W021, CLAUDE.md.
