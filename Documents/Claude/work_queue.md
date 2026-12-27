# Work queue: GPSClass   (updated 2026-12-27)
Next IDs: Q004 · S001 · W009 · D003 · T001 · B001 · L001 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Claude drafts them marked (draft); the user confirms.*
- **G1 (draft) Every conversion between LLA, ENU and ECEF gives the right answer, for one point or many, and a test shows it.** Done when: every class method and every `fcn_GPS_*` function has a test that compares values and passes.
- **G2 (draft) A new user can install and run this code from the README alone.** Done when: every step and link in the README works on a fresh copy of the repo.

## Names
*Names a cold reader (who knows the user's projects but not this session) would not know.*
- **The class**: `Functions/GPS.m`, the MATLAB class that converts positions and knows a default base station.
- **The standalone functions**: `Functions/fcn_GPS_*.m`, the same conversions without the class, written to test it.
- **LLA, ENU, ECEF (or XYZ)**: latitude-longitude-altitude; east-north-up from a base station; earth-centered coordinates.
- **Base station**: the point where ENU is zero; the default is at the Penn State test track.
- **DebugTools**: the IVSG library that this repo's demo downloads into `Utilities/`.

## Priorities
*As of: 2026-12-27 04:17*
*One card per topic, its open W- and T-items inside, ranked in the user's order (#1 first); 7 cards or fewer recommended. Only this repo's own work. Fields and rules: skill session-handoff, cards.md.*

### #1 The conversions are right for any number of points, and the tests would show it if they were not
*Reading the code turned up one likely wrong result (exactly three ENU points) and tests that cannot fail. Nothing has been run yet, so each suspicion below names the small test that settles it.*
- **Status:** Now
- **Goal:** G1
- **What:** Settle each suspected error with a small test, then fix what the tests confirm.
- **Why:** Other work relies on these positions, and today's tests would let a wrong value through.
- **How:** One failing test first, then the fix, then the test again; hidden MATLAB runs.
- **Then:** Claude asks Sean about a release, if a wrong result is confirmed.
- **Next by:** Claude
- **Next:** Convert three ENU points in one call and one at a time with `ENU2WGSLLA`, and compare (W001).
- **Sean's part:** Unattended: nothing until a fix is ready
- **Duration:** Claude 1 hour
- **Can start:** now
- **As of:** 2026-12-27 04:16
- **W-items:**
  - W001 (Claude, now): `ENU2WGSLLA` gives the right answer for exactly three points. `Functions/GPS.m:265` turns every input with three rows on its side, so a correct 3 x 3 input is probably converted wrongly, with no error; next: the test above
  - W002 (Claude, now): the demo's check finds errors of either sign. `script_test_GPSclass.m:125` and `:147` take `max` of the difference without `abs`, so a large negative error passes; next: add `abs`, then see whether the limits (1E-12 degrees) still hold
  - W003 (Claude, now): the six function tests check values and run to the end. None has an `assert`, and four (enu2xyz, lla2xyz, xyz2enu, xyz2lla) hold cases marked [ERROR] that stop the script, so the later cases never run; next: catch the expected errors, compare values
  - W004 (Claude, now): the comparison figures show altitude correctly. `Functions/fcn_compareCSConversion.m:149`, `:156` and `:163` multiply all three columns by 111111 meters per degree, altitude (already in meters) too, and the figures in the README come from it; next: compute the three columns apart and compare
  - W005 (Claude, now): `WGSXYZ2LLA` works at great height. `Functions/GPS.m:231` leaves altitude out of a derivative that `Functions/fcn_GPS_xyz2lla.m:144-145` includes, and the loop has no limit on its rounds; near the ground the result should be the same; next: compare both at 0, 10 and 20,000 km, with a time limit

### #2 A new user can install and run the code from the README
*The README was adapted from another repo and still points there in several places. The demo's installer also misbehaves on a second run, by reading.*
- **Status:** Now
- **Goal:** G2
- **What:** Correct the README lines that are wrong, and make the demo safe to run twice.
- **Why:** Someone following the README today gets a failing clone command and another repo's documents.
- **How:** Edit only the wrong lines and keep the README's layout; test the demo twice in one MATLAB session.
- **Then:** Sean reviews the README change with the next merge.
- **Next by:** Claude
- **Next:** Correct the README lines listed in W006.
- **Sean's part:** Light: read the README change, 5 min
- **Duration:** Claude 45 min, Sean 5 min
- **Can start:** now
- **As of:** 2026-12-27 04:16
- **W-items:**
  - W006 (Claude, now): the README is right. The clone address has `https://` twice (line 113); the links for documents and demo go to PointToPointAssociation (lines 23, 26, 328, 350-359); "No dependencies" (line 131), but the demo installs DebugTools; line 124 describes point and patch association; line 324 names another main script than line 115; `Python/`, `Releases/` and the comparison function are not mentioned
  - W007 (Claude, now): the demo can run twice in one MATLAB session. `script_test_GPSclass.m:54-58` deletes `Utilities/` on every run, but the "already set up" flag stays in the workspace (the `clear flag*` at `:172` is inside a function), so the second run probably does not install DebugTools again (`:61`); next: run it twice and look for the folder

### #3 The Python version of the class is either working or clearly marked as old
*`Python/GPS.py` does the same conversions as the MATLAB class, but by reading it cannot start here, and its default base station is the older one.*
- **Status:** Waiting
- **Goal:** G1
- **What:** Repair the Python version, mark it as old, or remove it, as Sean chooses.
- **Why:** The same point gives different ENU values in Python and in MATLAB, by about 150 m north and 10 m up (estimated from the two base stations).
- **Next by:** Sean
- **Next:** Answer Q003.
- **Sean's part:** Light: one answer, 2 min
- **Duration:** Claude 45 min for a repair, Sean 2 min
- **Can start:** when Q003 is answered
- **Waits on:** Sean's answer to Q003
- **As of:** 2026-12-27 04:17
- **W-items:**
  - W008 (Claude, waiting): `Python/GPS.py` runs and agrees with MATLAB. Line 5 imports `ecef`, which is not in the repo; lines 23-25 hold the deprecated base station; for a single point, lines 77-79 probably build a 3 x 3 table instead of three numbers; `GPS_test.py:15` and `:20` are Python 2 lines. Resumes when: Sean answers Q003

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to. Asked in the Kit's chat, from the report SETUP_GPSClass.md.*
- **Q001** Are these the right two goals for GPSClass: (G1) every conversion between LLA, ENU and ECEF is right and a test shows it, and (G2) a new user can install and run the code from the README alone? (A) Yes, both: Claude removes the draft marks. (B) Only G1: the README work moves to the end. (C) Other goals: Sean names them.
- **Q002** Which repos or projects use the GPS class today? (A) Sean names them: Claude lists them in `CLAUDE.md` and checks them before any change to names or results. (B) Not known: Claude treats every method name and output shape as in use and changes none. (C) None any more: names and shapes may be changed freely.
- **Q003** What should happen to the `Python/` folder, a Python version of the GPS class? By reading, it cannot start here (it needs a file `ecef.py` that is not in the repo) and its default base station is the older one that MATLAB marks as deprecated. (A) Keep it and repair it: Sean says where `ecef.py` and `ellipsoid.py` are, and Claude sets the 2023 base station. (B) Keep it as an old copy: Claude only adds a note that it is not maintained. (C) Remove it in a commit that Sean reviews.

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

## Finished (newest first)
- 2026-12-27 Project set up from Claude_BrennanStarterKit (core, matlab).
