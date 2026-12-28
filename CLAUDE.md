# GPSClass   (project code GPS)
<!-- Kit v0.9 (DRAFT), roles per KIT-D029. Made from Claude_BrennanStarterKit profiles: core, matlab on 2026-12-27. Fill in every <...>; delete sections that don't apply. Keep under ~100 lines: this file loads in every session in this repo. -->

**Owner: Sean Brennan (sbrennan@psu.edu)**   <!-- The repo owner (KIT-D029): reviews and merges into main (in branch mode Claude makes its own claude/ branches, KIT-D053; in owner-commits mode the owner makes them), approves exceptions, deletions and copies between repos. Skills say "the repo owner" and mean this person. -->

**Session marker: 🛰️ GPSClass**   <!-- One icon per project, from the list in the kit README; no two projects share one (KIT-D022). Every message starts with it, then the time. A second session on this project at the same time adds its role: 🛰️ GPSClass·UI. -->

**This file and `Documents/Claude/` are this project's rules and record.** Nothing else holds project rules (no copies in a Claude app project, no stray how-we-work files). If another document disagrees with this one, say so to the user.

## Never open   <!-- KIT-D042. Files and folders Claude must never read, search, copy or check, even when asked indirectly. Each line here ALSO gets deny rules in .claude/settings.json, so Claude Code enforces it: "Read(/<path>)", "Edit(/<path>)" and "Bash(*<distinctive part of the name>*)" (a single leading / means "from the repo root"; use /<folder>/** for a whole folder). Never "//C:/...": with the colon it matches nothing (sandbox test 2026-12-07). The Read rule stops Claude's file tools and cat; only the Bash rule stops Windows type and Get-Content; the rule in the global CLAUDE.md covers everything else (scripts, MATLAB, wildcard names). Delete this section only if the repo has no such files. -->
- (none: Sean Brennan, 2026-12-27)

## Git
- GitHub: ivsg-psu/FieldDataCollection_GPSRelatedCodes_GPSClass
- **Git mode: branch mode**   <!-- "branch mode" (default: Claude commits and pushes only claude/… branches; the repo owner merges into main) or "owner commits" (opt-out: Claude never commits). The two modes differ in .claude/settings.json. To switch modes, the repo owner runs the kit's update_repo_kit.ps1 -GitMode branch (or owner): it changes this line and the settings together, keeping the repo's own rules. Details: skill git-workflow. -->
- File sizes: under 20 MB may be committed; over 20 MB goes to `LargeData/` (never committed) unless the repo owner approves an exception, recorded in `Documents/Claude/style_exceptions.md` (KIT-D030). (GitHub warns at 50 MB and refuses 100 MB.) No `LargeData/` folder yet.

## Purpose
MATLAB code that converts GPS positions between three coordinate systems: latitude-longitude-altitude (LLA), east-north-up (ENU) and earth-centered XYZ (ECEF), for IVSG projects that measure with GPS; UTM is not supported (from README.md). It holds the same conversions twice: the class `Functions/GPS.m`, and standalone functions `fcn_GPS_*` written to test the class (from Functions/fcn_GPS_lla2enu.m:4). `Python/` holds an old Python copy of the class, not maintained (D004).
Who uses it today: asked of RepoCensus (REQ_GPSClass_W009); until it answers, every method name and output counts as in use (D005; the layout of outputs was changed by D012).

## Start here
- State: `Documents/Claude/handoff.md`, `work_queue.md`, `decisions.md` (the kit's start-up hook, installed on each computer, shows Claude the top of the handoff and the open work at session start).
- Paths on this computer (where this repo is, Claude's work folder `Project_GPSClass`, git, MATLAB version): `CLAUDE.local.md`, one per computer, not committed. If it is missing, ask the user and create it from the kit's template.
- Design and reference docs: `Documents/Documentation_GPSClass_<topic>.md`.
- Using the Claude app instead of Claude Code: paste `Documents/Claude/claude_app_project_instructions.md` into the app project's instructions.

## Commands
All of these were run on 2026-12-27 in MATLAB R2025b; read the Gotchas first.
- Demo: `script_demo_GPS.m`, from the repo root. It sets the path, installs nothing, and opens a menu of the three demos in `DemoScripts/`. Under `matlab -batch` the menu is skipped, unless `MATLABFLAG_GPS_DEMO_MENU_RESPONSES` gives answers (for example `1|2|3|q`).
- Tests: every `Functions/script_test_*.m`, with `Functions/` and `Data/` on the path: `script_test_GPS.m` for the class, one script for each function.
- Release check: the section "Check if repo is ready for release" of `script_demo_GPS.m`. It downloads DebugTools, and it does not run `script_test_GPS`: run that by name.
- Comparison of the class, the standalone functions and MATLAB's own conversions: `fcn_GPS_compareCSConversion`, shown by the demo `script_demo_GPS_compareMethods`. It needs MATLAB toolboxes, among them the Aerospace Toolbox and the Mapping Toolbox (from the folders where MATLAB finds `lla2ecef` and `wgs84Ellipsoid`).

## Layout (only what differs from the profile's standard)
- The repo follows IVSG template v1.10 (from the header of script_demo_GPS.m); its short name in code is `GPS`, not GPSClass.
- `Functions/GPS.m` is a class, so the release check lists it as "not a function"; its test is `script_test_GPS.m`.
- `Functions/DEPRECATED/` holds the two old function names, `fcn_compareCSConversion.m` and `fcn_setFigureFormat.m`, with their tests. They only call the functions with the new names, `fcn_GPS_...`, and warn (D015).
- `Data/`: one sample path in the three coordinate systems, described in `Data/README_DATA.md`.
- `Python/`: `GPS.py` and a timing script, `GPS_test.py`; not maintained (D004).

## Single sources ("one list in one place")
- Default base station (MATLAB): the properties at the top of `Functions/GPS.m`, calibrated 03/17/2023, altitude in the WGS 84 datum (from Functions/GPS.m and D007). `Python/GPS.py:23-25` still has the older one.
- Input types and their checks: `Functions/fcn_GPS_checkInputsToFunctions.m` (from its header). The rule for the layout of points, and the limits for LLA: the static methods in `Functions/GPS.m`.
- Libraries to install: `dependencies.json`, empty. The list of demos: `demoList` in `script_demo_GPS.m` (EDIT HERE).
- Not single: the WGS84 constants are written in `GPS.m`, `fcn_GPS_lla2xyz.m`, `fcn_GPS_xyz2lla.m` and `Python/GPS.py:11-13` (same values in all four, compared by reading).   <!-- Other files point to the list instead of copying it (example: "what never goes to the student repo: README.md, 'What stays in this repo'"). -->

## Conventions for this repo
- Units: latitude and longitude in degrees, altitude in meters above the WGS84 ellipsoid, XYZ in meters; north and east are positive, south and west negative (from Functions/GPS.m). ENU in meters (from the axis labels in Functions/fcn_GPS_lla2enu.m).
- Points are N x 3, one per row, in and out, everywhere: `[latitude longitude altitude]`, `[east north up]`, `[X Y Z]`. 3 x N input works with the warning `GPS:points:notNx3`; 3 x 3 is always read as one point per row (D011, D012; README.md, "How to give points").
- LLA input: latitude outside -90 to 90 or longitude outside -180 to 180 degrees is an error; altitude outside -500 to 15000 m is a warning (D012).
- `XYZ` in the code and `ECEF` in the README and the input checks are the same system (from Functions/fcn_GPS_lla2xyz.m:2-4).
- The class takes the base station as three numbers, or uses its default; the standalone functions always need `reference_LLA`, 1 x 3 (from Functions/GPS.m and Functions/fcn_GPS_lla2enu.m:11).
- The six conversions `fcn_GPS_*2*` and `fcn_GPS_compareCSConversion` take the figure number as `FigNum=` or, as in older code, as the last input; both at once is an error. -1 is fast mode in both forms (D016).

## Related repos
- Change requests to any repo go to the shared folder `%USERPROFILE%\Desktop\Claude\Requests\<that repo>\`, never into that repo (skill `change-requests`, KIT-D052).   <!-- kit line: update_repo_kit.ps1 keeps it current -->
- Errata_MATLAB_Templates: the bootstrap block, `Installer/` and `fcn_GPS_demoPanels`, `_demoMenu` and `_demoIcon` are copies from its release Templates_2026_12_24b. Fixes to them belong there.
- Errata_Tutorials_DebugTools: only the release check uses it.
- TrafficSimulators_WideAreaCoordinateSystems: companion repo that compares the error of different conversion sequences (from README.md, About The Project); no code here calls it.
- Repos that use this one: asked of RepoCensus (REQ_GPSClass_W009).

## Glossary
- LLA, or "Geodetic": latitude, longitude, altitude (from README.md, About The Project, and Functions/fcn_GPS_lla2xyz.m:3).
- ENU: east, north, up, measured from a base station (from README.md, introduction).
- ECEF, or XYZ: earth-centered, earth-fixed (from README.md, introduction).
- Base station, or reference: the point where ENU is zero; the default is at the Penn State test track (from Functions/GPS.m).
- Standalone: the `fcn_GPS_*` functions, as opposed to the class (from README.md).

## Gotchas
What running changes:
- `fcn_GPS_compareCSConversion` saves 3 or 6 PNG figures into the current folder, unless its last input is -1. To make the README's figures again: `Images/README_IMAGES.md`.
- The demo menu keeps its marks in `Data/answersSoFar_GPS_demo.mat` (git-ignored).
- Every test script closes all open figures.

What surprises in the code:
- The class's properties have new names since release GPSClass_v2026_12_27 (table: README.md, "What may break"); an old name is an error. A GPS object saved with the old names loads with the warning `GPS:loadobj:oldNames` and a base station of NaN (D018).
- Up to release GPSClass_v2023_06_29, `WGSXYZ2ENU` and `ENU2WGSXYZ` gave 3 x N, and `WGSLLA2XYZ` and `WGSXYZ2LLA` gave 3 x 1. Older code that uses them may turn the result; with exactly three points that is now wrong (D012).
- `GPS.m` works alone, without the other files: the layout and limit checks are static methods of the class, and `fcn_GPS_arrangePoints`, `fcn_GPS_checkLimitsLLA` and `fcn_GPS_checkColumnsXYZ` only call them.
- `WGSXYZ2ENU` and `ENU2WGSXYZ` warn once per MATLAB session (`GPS:points:outputIsNx3`). A test that expects no warning calls one of them first.
- The Python and MATLAB defaults are two different base stations, so the same LLA point gives different ENU values (from Python/GPS.py:23-25 and Functions/GPS.m; Python/README_PYTHON.md).
- The sample path's ENU file is measured from 40.7934, -77.8600, 351.7392 m, not from the default base station (Data/README_DATA.md).
