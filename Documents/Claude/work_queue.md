# Work queue: GPSClass   (updated 2026-12-27)
Next IDs: Q004 · S001 · W012 · D008 · T001 · B005 · L001 · R001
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
*As of: 2026-12-27 04:44*
*One card per topic, its open W- and T-items inside, ranked in the user's order (#1 first); 7 cards or fewer recommended. Only this repo's own work. Fields and rules: skill session-handoff, cards.md.*

### #1 People who install the class get the corrected conversions
*All known wrong results are fixed and tested on the branch. The released class, GPSClass_v2023_06_29, still has them.*
- **Status:** Waiting
- **Goal:** G2
- **What:** Try a clean install, bring `CLAUDE.md` up to date, then ask for one merge and one release.
- **Why:** The released class converts exactly three points wrongly and can hang at satellite heights.
- **How:** Run the demo in an empty folder with the real download, then send the request with its evidence.
- **Then:** Sean merges and makes the release GPSClass_v2026_12_27.
- **Next by:** Sean
- **Next:** Answer yes or no to W010 and W011 in this repo's chat.
- **Sean's part:** Light: two answers now, then one merge and one release, 15 min
- **Duration:** Claude 15 min, Sean 15 min
- **Can start:** when Sean has answered
- **Waits on:** Sean's word on the download (W011) and on `CLAUDE.md` (W010)
- **As of:** 2026-12-27 04:44
- **W-items:**
  - W011 (Claude, waiting): the demo installs and runs in an empty folder with the real DebugTools download. Resumes when: Sean says yes to that download in this repo's chat; next: `claudeRun_cleanInstall.m` in Claude's scratch folder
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
- 2026-12-27 B003, W005: `WGSXYZ2LLA` never finished for some points at satellite heights (at 20,000 km and latitude 1, still running when stopped after 8 s). Cause: altitude was missing from one derivative. Fix: `Functions/GPS.m`, which now also gives an error after 100 rounds. Guard: the BUG case (10 to 400,000 km) and TEST 20006 in `Functions/script_test_GPS.m`.
- 2026-12-27 B004, W004: the comparison figures multiplied altitude errors by 111111 (a 2 m error showed as 222222 m) and mixed altitude in with the degrees. Fix: `Functions/fcn_compareCSConversion.m`; longitude is now also scaled by the cosine of the latitude. All 24 README figures made new. Guard: `Functions/script_test_fcn_compareCSConversion.m`.
- 2026-12-27 B001, W001: `ENU2WGSLLA` turned exactly three correct points on their side. Shown by a test that failed first (error up to 0.0059 degrees), then passed. Cause: the check for 3 x N input also caught 3 x 3. Fix: `Functions/GPS.m`; a 3 x 3 input is now always one point per row. Guard: the BUG case in `Functions/script_test_GPS.m`. Commit: see git log.
- 2026-12-27 B002, W007: the demo deleted `Utilities/` on every run, and the second run left DebugTools missing. Shown by running it twice in a temporary copy, with a stand-in for the download. Fix: `script_test_GPSclass.m`, now only with `flag_reinstall_utilities = 1`. The real download was not run. Guard: none kept in the repo; the check is `claudeRun_demoTwice.m` in Claude's work folder.
- 2026-12-27 W002: the demo's round-trip checks use `abs`; the limits (1E-12 degrees, 1E-6 m) still hold.
- 2026-12-27 W003: the six function tests compare values and run to the end (before: no `assert`, and four stopped early). New: `Functions/script_test_GPS.m`. All 7 pass.
- 2026-12-27 W006: README lines corrected (clone address, links, dependencies, folders, main script). Links were not opened. Left: the badge definitions at the bottom still name PointToPointAssociation, but nothing on the page uses them.
- 2026-12-27 W008: `Python/README_PYTHON.md` says the folder is an old copy, with its two faults (Q003 B). The Python code is unchanged.
- 2026-12-27 W009: RepoCensus asked which repos use the class (REQ_GPSClass_W009).
- 2026-12-27 Project set up from Claude_BrennanStarterKit (core, matlab).
