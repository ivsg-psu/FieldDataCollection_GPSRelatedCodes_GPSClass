# Work queue: GPSClass   (updated 2026-12-28)
Next IDs: Q019 · S001 · W022 · D020 · T002 · B007 · L002 · R001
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
- **DebugTools**: the IVSG library that holds the release check; the code itself does not need it.

## Priorities
*As of: 2026-12-28 07:41*
*One card per topic, its open W- and T-items inside, ranked in the user's order (#1 first); 7 cards or fewer recommended. Only this repo's own work. Fields and rules: skill session-handoff, cards.md.*

### #1 The records and links are right for people who read the repo on GitHub
*Four places in `CLAUDE.md` name lines of the README by number. Two of the numbers are out of date (81 and 99; the text is now on lines 85 and 103).*
- **Status:** Waiting
- **Goal:** G2
- **What:** `CLAUDE.md` names the README's sections, not its line numbers.
- **Why:** Line numbers go stale at each change of the README; section names rarely do.
- **How:** Four small text changes, only with Sean's yes in this session's chat (Q018).
- **Then:** Claude commits it on the open `claude/` branch, for the next batch of work.
- **Next by:** Sean
- **Next:** Answer Q018.
- **Sean's part:** Light: one click for `CLAUDE.md`
- **Duration:** Claude 2 min, Sean 1 min
- **Can start:** now
- **Waits on:** Q018
- **As of:** 2026-12-28 07:41
- **W-items:**
  - W021 (Claude, waiting on Q018): the four places in `CLAUDE.md` name the README's sections

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- Q018: May Claude replace the four README line numbers in `CLAUDE.md` by section names? "README.md:81" and "README.md:99" become "README.md, About The Project"; "README.md:21" (twice) becomes "README.md, introduction". (A) Yes, use section names (recommended): they stay right when the README changes. (B) Only correct the two wrong numbers, to 85 and 103. (C) Leave `CLAUDE.md` as it is: two references stay wrong. (W021)

### Tests to run
*T-step ranges and the design file they are in.*
- 

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- 

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- L001 (Claude, 2026-12-27 10:53) A script that rewrites files checks that no original line is lost before it writes, and the diff's deleted lines and the number of tests are compared with before, not only "all passed". Commit 403e33e cut seven test scripts empty, and "55 of 55 passed" hid it (74 sections before). MATLAB's `regexp` ignores matches of length zero, so `^(?!%)` gave []. → skill matlab-from-claude

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*


## Finished (newest first)
- 2026-12-28 W020: the README's links work on `main`, opened in a browser that was not signed in: the 5 different web links answer with status 200, all 32 pictures load, and every link inside the page has its heading. Not opened: the badge addresses at the bottom, which nothing on the page uses. Also checked: GPSClass_v2026_12_27 is out and marked Latest, and `main` (41aaa9e) holds exactly the content of 19716b6. The line numbers in `CLAUDE.md` are now W021.
- 2026-12-27 W018: the repo follows template v1.10, with the exceptions in `style_exceptions.md`; closed by the release GPSClass_v2026_12_27. `CLAUDE.md` corrected (Q017 A, D019). Two small faults found in the last read: the README said `WGSXYZ2LLA` takes one point at a time, and two comments in `Functions/GPS.m` said a latitude or longitude out of range brings a warning (it is an error).
- 2026-12-27 W019: the class's public properties, and the method inputs named after them, are camelCase (D018). Old names are errors. Found on the way: an object saved in a file with the old names loaded silently with the default base station; it now loads with a warning and a base station of NaN. Guard: TEST cases 20015 to 20017 in `Functions/script_test_GPS.m`. 83 of 83 results are exactly the same as before.
- 2026-12-27 W018, first parts: seven functions take the figure number in both forms, with fast mode (D016); the exceptions are recorded (D017); the sections the kit's template check found missing are in; the class has the header, history and end marks of the template.
- 2026-12-27 W017: every `.m` file compared with template v1.10, rule by rule. Fixed: headers, sections, version lines, error IDs, plotting calls with handles, camelCase names, and the full form of 13 test scripts. 22 sets of numbers are exactly the same as before.
- 2026-12-27 B006: `fcn_GPS_xyz2lla` never finished for points very far away (5 of 5 tried were still running after 3 s). Cause: its loop had no limit, the same fault as B003 in the class. Fix: an error after 100 rounds. Guard: the BUG case in `Functions/script_test_fcn_GPS_xyz2lla.m`.
- 2026-12-27 Release check on commit 79a128a, in a fresh clone from GitHub: 222 of 222 sections and the class test 23 of 23, no warnings (the run before: 211 and 21). `CLAUDE.md` brought up to date after it (Q012 A).
- 2026-12-27 W016: Sean's answers to Q010, Q011 and the XYZ check (D012): every class method gives N x 3 (1 x 3 for one point), and two of them say so once per session; latitude and longitude out of range are errors everywhere; three XYZ points in columns bring a warning (`fcn_GPS_checkColumnsXYZ`).
- 2026-12-27 W015: points are N x 3 in every class method and every `fcn_GPS_` conversion; 3 x N works with the warning `GPS:points:notNx3`; 3 x 3 is always one point per row; LLA outside the limits warns (`GPS:points:outsideLimits`). New: `fcn_GPS_arrangePoints`, `fcn_GPS_checkLimitsLLA`; the rule itself is in `Functions/GPS.m`. Tests for 1 to 4 points in both layouts and for each limit from both sides.
- 2026-12-27 B005: `WGSXYZ2LLA` gave one wrong answer for several points, and `WGSXYZ2ENU` a wrong 3 x 3 table for one point as a column, both without an error. Found by reading, then by TEST case 20008 of `Functions/script_test_GPS.m`, which failed first. Fixed with W015.
- 2026-12-27 T001: the three demos, passed. Sean, 10:49 AM, in the Kit's chat, passed on by the Kit: "The demos have been reviewed for GPS - they look great, and are very clear both conceptually and in presentation."
- 2026-12-27 W014: checked for the release: no code calls the two old function names except their wrappers and tests; every other function has the form `fcn_GPS_<name>`; `GPS.m` is a class. The wrappers are recorded in `style_exceptions.md`. The test scripts show all of the template's sections.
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
