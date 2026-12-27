# Work queue: GPSClass   (updated 2026-12-27)
Next IDs: Q004 · S001 · W011 · D007 · T001 · B003 · L001 · R001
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
*As of: 2026-12-27 04:31*
*One card per topic, its open W- and T-items inside, ranked in the user's order (#1 first); 7 cards or fewer recommended. Only this repo's own work. Fields and rules: skill session-handoff, cards.md.*

### #1 The conversions are right at every height, and the README's comparison figures are too
*The three-point error is fixed and every conversion now has a test that compares values. Two suspicions from reading the code are left, both not yet tested.*
- **Status:** Now
- **Goal:** G1
- **What:** Settle W004 and W005 with a small test each, then fix what the tests confirm.
- **Why:** They are the last known doubts about results, and a release should hold every known fix.
- **How:** A failing test first, then the fix, then all tests again; hidden MATLAB runs.
- **Then:** Claude asks Sean for a merge and a release: the released class still converts exactly three points wrongly.
- **Next by:** Claude
- **Next:** Compare `WGSXYZ2LLA` with `fcn_GPS_xyz2lla` at 0, 10 and 20,000 km (W005).
- **Sean's part:** Light: one merge and one release, 15 min, when asked
- **Duration:** Claude 45 min, Sean 15 min
- **Can start:** now
- **As of:** 2026-12-27 04:31
- **W-items:**
  - W005 (Claude, now): `WGSXYZ2LLA` works at great height. In `Functions/GPS.m`, the line `cc = (1 - GPS.NAV_E2) * ...` leaves altitude out of a derivative that `Functions/fcn_GPS_xyz2lla.m:144-145` includes, and the loop has no limit on its rounds; next: the comparison above, with a time limit
  - W004 (Claude, now): the comparison figures show altitude correctly. `Functions/fcn_compareCSConversion.m:149`, `:156` and `:163` multiply all three columns by 111111 meters per degree, altitude (already in meters) too, and figures in the README come from it; next: compute the three columns apart and compare
  - W010 (Claude, waiting): `CLAUDE.md` matches today's code (list in Item notes). Resumes when: Sean says yes in this repo's chat

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- None numbered. W010 needs a yes: may Claude bring four statements in `CLAUDE.md` up to date after this session's fixes?

### Tests to run
*T-step ranges and the design file they are in.*
- 

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- 

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- 

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*
- **W010**, out of date in `CLAUDE.md` since this session: (1) Gotchas: "deletes the whole `Utilities/` folder on every run" is now true only with `flag_reinstall_utilities = 1`. (2) Gotchas: `ENU2WGSLLA` no longer turns three correct points on their side. (3) Gotchas: the six test scripts no longer run `clear all`. (4) "waiting on Sean (Q002)", twice: now asked of RepoCensus (REQ_GPSClass_W009). Also new: `Functions/script_test_GPS.m`, the test of the class.

## Finished (newest first)
- 2026-12-27 B001, W001: `ENU2WGSLLA` turned exactly three correct points on their side. Shown by a test that failed first (error up to 0.0059 degrees), then passed. Cause: the check for 3 x N input also caught 3 x 3. Fix: `Functions/GPS.m`; a 3 x 3 input is now always one point per row. Guard: the BUG case in `Functions/script_test_GPS.m`. Commit: see git log.
- 2026-12-27 B002, W007: the demo deleted `Utilities/` on every run, and the second run left DebugTools missing. Shown by running it twice in a temporary copy, with a stand-in for the download. Fix: `script_test_GPSclass.m`, now only with `flag_reinstall_utilities = 1`. The real download was not run. Guard: none kept in the repo; the check is `claudeRun_demoTwice.m` in Claude's work folder.
- 2026-12-27 W002: the demo's round-trip checks use `abs`; the limits (1E-12 degrees, 1E-6 m) still hold.
- 2026-12-27 W003: the six function tests compare values and run to the end (before: no `assert`, and four stopped early). New: `Functions/script_test_GPS.m`. All 7 pass.
- 2026-12-27 W006: README lines corrected (clone address, links, dependencies, folders, main script). Links were not opened. Left: the badge definitions at the bottom still name PointToPointAssociation, but nothing on the page uses them.
- 2026-12-27 W008: `Python/README_PYTHON.md` says the folder is an old copy, with its two faults (Q003 B). The Python code is unchanged.
- 2026-12-27 W009: RepoCensus asked which repos use the class (REQ_GPSClass_W009).
- 2026-12-27 Project set up from Claude_BrennanStarterKit (core, matlab).
