# Work queue: GPSClass   (updated 2026-12-27)
Next IDs: Q010 · S001 · W014 · D010 · T002 · B005 · L001 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Claude drafts them marked (draft); the user confirms.*
- **G1 Every conversion between LLA, ENU and ECEF gives the right answer, for one point or many, and a test shows it.** Done when: every class method and every `fcn_GPS_*` function has a test that compares values and passes.
- **G2 A new user can install and run this code from the README alone.** Done when: every step and link in the README works on a fresh copy of the repo.

## Names
*Names a cold reader (who knows the user's projects but not this session) would not know.*
- **The class**: `Functions/GPS.m`, the MATLAB class that converts positions and knows a default base station.
- **The standalone functions**: `Functions/fcn_GPS_*.m`, the same conversions without the class, written to test it.
- **LLA, ENU, ECEF (or XYZ)**: latitude-longitude-altitude; east-north-up from a base station; earth-centered coordinates.
- **Base station**: the point where ENU is zero; the default is at the Penn State test track.
- **DebugTools**: the IVSG library that this repo's demo downloads into `Utilities/`.

## Priorities
*As of: 2026-12-27 05:06*
*One card per topic, its open W- and T-items inside, ranked in the user's order (#1 first); 7 cards or fewer recommended. Only this repo's own work. Fields and rules: skill session-handoff, cards.md.*

### #1 People who install the class get the corrected conversions, in a repo that follows the current template
*All known wrong results are fixed, and the repo is on IVSG template v1.10. The released class, GPSClass_v2023_06_29, still has the errors.*
- **Status:** Waiting
- **Goal:** G2
- **What:** Sean looks at the three demos, then one merge and one release.
- **Why:** The released class converts exactly three points wrongly and can hang at satellite heights.
- **How:** Sean runs the demo script and watches the demos; Claude fixes what Sean notes, then sends the release request.
- **Then:** Sean merges and makes the release GPSClass_v2026_12_27.
- **Next by:** Sean
- **Next:** T001, below.
- **Sean's part:** Light: watch three demos, 5 min; then one merge and one release, 15 min
- **Duration:** Claude 15 min, Sean 20 min
- **Can start:** now
- **Waits on:** Sean's look at the demos (T001)
- **As of:** 2026-12-27 05:06
- **W-items:**
  - T001 (Sean, light): the look and the pace of the three demos
## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- 

### Tests to run
*T-step ranges and the design file they are in.*
- **T001** The look and the pace of the three demos. Code has checked that they play to the end, print nothing and show the right numbers; only a person can judge how they read.
  - In MATLAB, open `script_demo_GPS.m` in this repo and run it. In the menu, press "play all" (the triangle with 1 → 3).
  - Judge: is the text above each plot clear, is there time to read it, is anything hard to see or in the wrong place?
  - Answer "T001: pass", or name the demo and panel, for example "demo 2, panel 5: ...".

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- 

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- 

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*


## Finished (newest first)
- 2026-12-27 W013: `CLAUDE.md` brought up to date after the template move (Sean's yes: Q009 A).
- 2026-12-27 W012: the repo is on IVSG template v1.10: main demo with menu, three demos as panels with explanation files, empty dependency list, tests for every function, standard flags, README with release notes, pictures named after their use, `Releases/` and `Images/Old/` removed. Commit 5a72c99. Release check: 161 of 161 sections passed, no warnings; the class test 14 of 14; a fresh clone from GitHub ran all three demos. Every file inside the removed zips matches a version in git history (compared by git's own SHA-1).
- 2026-12-27 W011: clean install tried with the real download (Sean's yes: Q004 A): the demo ran to the end in an empty folder, 7 s.
- 2026-12-27 W010: `CLAUDE.md` brought up to date with the fixes (Sean's yes: Q005 A).
- 2026-12-27 B003, W005: `WGSXYZ2LLA` never finished for some points at satellite heights (at 20,000 km and latitude 1, still running when stopped after 8 s). Cause: altitude was missing from one derivative. Fix: `Functions/GPS.m`, which now also gives an error after 100 rounds. Guard: the BUG case (10 to 400,000 km) and TEST 20006 in `Functions/script_test_GPS.m`.
- 2026-12-27 B004, W004: the comparison figures multiplied altitude errors by 111111 (a 2 m error showed as 222222 m) and mixed altitude in with the degrees. Fix: `Functions/fcn_compareCSConversion.m`; longitude is now also scaled by the cosine of the latitude. All 24 README figures made new. Guard: `Functions/script_test_fcn_compareCSConversion.m`.
- 2026-12-27 B001, W001: `ENU2WGSLLA` turned exactly three correct points on their side. Shown by a test that failed first (error up to 0.0059 degrees), then passed. Cause: the check for 3 x N input also caught 3 x 3. Fix: `Functions/GPS.m`; a 3 x 3 input is now always one point per row. Guard: the BUG case in `Functions/script_test_GPS.m`. Commit: see git log.
- 2026-12-27 B002, W007: the demo deleted `Utilities/` on every run, and the second run left DebugTools missing. Shown by running it twice in a temporary copy, with a stand-in for the download. Fix: `script_test_GPSclass.m`, now only with `flag_reinstall_utilities = 1`. The real download was not run. Guard: none kept in the repo; the check is `claudeRun_demoTwice.m` in Claude's work folder.
- 2026-12-27 W002: the demo's round-trip checks use `abs`; the limits (1E-12 degrees, 1E-6 m) still hold.
- 2026-12-27 W003: the six function tests compare values and run to the end (before: no `assert`, and four stopped early). New: `Functions/script_test_GPS.m`. All 7 pass.
- 2026-12-27 W006: README lines corrected (clone address, links, dependencies, folders, main script). The badge definitions at the bottom name this repo too; nothing on the page uses them. Links were not opened.
- 2026-12-27 W008: `Python/README_PYTHON.md` says the folder is an old copy, with its two faults (Q003 B). The Python code is unchanged.
- 2026-12-27 W009: RepoCensus asked which repos use the class (REQ_GPSClass_W009).
- 2026-12-27 Project set up from Claude_BrennanStarterKit (core, matlab).
