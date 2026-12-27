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
Who uses it today: asked of RepoCensus (REQ_GPSClass_W009); until it answers, every method name and output shape counts as in use (D005).

## Start here
- State: `Documents/Claude/handoff.md`, `work_queue.md`, `decisions.md` (the kit's start-up hook, installed on each computer, shows Claude the top of the handoff and the open work at session start).
- Paths on this computer (where this repo is, Claude's work folder `Project_GPSClass`, git, MATLAB version): `CLAUDE.local.md`, one per computer, not committed. If it is missing, ask the user and create it from the kit's template.
- Design and reference docs: `Documents/Documentation_GPSClass_<topic>.md`.
- Using the Claude app instead of Claude Code: paste `Documents/Claude/claude_app_project_instructions.md` into the app project's instructions.

## Commands
All of these were run on 2026-12-27 in MATLAB R2025b; read the Gotchas first.
- Demo: `script_test_GPSclass.m`, from the repo root. Its first run needs the internet: it installs DebugTools, then plots a test-track path and checks LLA to ENU and back.
- Tests: every `Functions/script_test_*.m`, eight scripts, with `Functions/` on the path and nothing installed: `script_test_GPS.m` for the class, `script_test_fcn_GPS_*.m` for the six standalone functions, `script_test_fcn_compareCSConversion.m` for the comparison. No script in the repo runs them all.
- Comparison of the class, the standalone functions and MATLAB's own conversions, which makes the README's figures: `script_test_fcn_compareCSConcersion.m` in the root. It needs MATLAB toolboxes, among them the Aerospace Toolbox and the Mapping Toolbox (from the folders where MATLAB finds `lla2ecef` and `wgs84Ellipsoid`).

## Layout (only what differs from the profile's standard)
- `script_test_GPSclass.m` in the root is the demo; there is no `script_demo_` file (from the file list).
- `Functions/`: also holds the sample paths `sample_path_{LLA,ENU,XYZ}_data.csv` that the tests read (from script_test_fcn_compareCSConcersion.m:11).
- `Data/` and `Documents/`: only an unfilled README template each, before the kit (from Data/README_DATA.md, Documents/README_DOCUMENTS.md).
- `Python/`: `GPS.py` and a timing script, `GPS_test.py` (from the file list).
- `Releases/`: zip files of old releases, 2023-01 to 2023-04 (from the file list).
- `Images/Old/`: pictures of the Laps library, not of this one (from the file names).
- `dependencies.json`: the libraries this repo needs, added by a RepoCensus run (from git log 1054eba).

## Single sources ("one list in one place")
- Default base station (MATLAB): the properties at the top of `Functions/GPS.m`, calibrated 03/17/2023, altitude in the WGS 84 datum (from Functions/GPS.m:26-28 and D007). `Python/GPS.py:23-25` still has the older one.
- Input types and their checks: `Functions/fcn_GPS_checkInputsToFunctions.m` (from its header).
- Libraries to install: the list at `script_test_GPSclass.m:42-45`, with the version; `dependencies.json` names the same library without a version.
- Not single: the WGS84 constants are written in `GPS.m:40-42`, `fcn_GPS_lla2xyz.m:90-92`, `fcn_GPS_xyz2lla.m:91-93` and `Python/GPS.py:11-13` (same values in all four, compared by reading).   <!-- Other files point to the list instead of copying it (example: "what never goes to the student repo: README.md, 'What stays in this repo'"). -->

## Conventions for this repo
- Units: latitude and longitude in degrees, altitude in meters above the WGS84 ellipsoid, XYZ in meters; north and east are positive, south and west negative (from Functions/GPS.m:90-92). ENU in meters (from Functions/fcn_GPS_lla2enu.m:123-124).
- Column order: `[latitude longitude altitude]`, `[east north up]`, `[X Y Z]`, one point per row, N x 3 (from Functions/fcn_GPS_checkInputsToFunctions.m:9-10 and Functions/fcn_GPS_lla2xyz.m:108-111).
- `XYZ` in the code and `ECEF` in the README and the input checks are the same system (from Functions/fcn_GPS_lla2xyz.m:2-4).
- The class takes the base station as three numbers, or uses its default; the standalone functions always need `reference_LLA`, 1 x 3 (from Functions/GPS.m:60 and Functions/fcn_GPS_lla2enu.m:11).

## Related repos
- Change requests to any repo go to the shared folder `%USERPROFILE%\Desktop\Claude\Requests\<that repo>\`, never into that repo (skill `change-requests`, KIT-D052).   <!-- kit line: update_repo_kit.ps1 keeps it current -->
- Errata_Tutorials_DebugTools: this repo installs its release `DebugTools_v2023_04_22` and uses `fcn_DebugTools_addSubdirectoriesToPath` from it (from script_test_GPSclass.m:43-45, :230). Not on Claude's approved folders here: not read.
- TrafficSimulators_WideAreaCoordinateSystems: companion repo that compares the error of different conversion sequences (from README.md:99); no code here calls it.
- Repos that use this one: asked of RepoCensus (REQ_GPSClass_W009).

## Glossary
- LLA, or "Geodetic": latitude, longitude, altitude (from README.md:81 and Functions/fcn_GPS_lla2xyz.m:3).
- ENU: east, north, up, measured from a base station (from README.md:21).
- ECEF, or XYZ: earth-centered, earth-fixed (from README.md:21).
- Base station, or reference: the point where ENU is zero; the default is at the Penn State test track (from Functions/GPS.m:24-28, :55).
- Standalone: the `fcn_GPS_*` functions, as opposed to the class (from README.md).

## Gotchas
What running changes:
- `script_test_GPSclass.m` installs DebugTools into `Utilities/` under the current folder and keeps it between runs. With `flag_reinstall_utilities = 1` (:61) it deletes the whole `Utilities/` folder first (:196). Never keep own work in `Utilities/`; run it only from the repo root.
- `script_test_fcn_compareCSConcersion.m` saves 24 PNG figures into the current folder (Functions/fcn_compareCSConversion.m:164). Their names are those of the tracked files in `Images/`: run from there, it overwrites them; run from the root, it leaves 24 new files. It also clears the workspace (:3).
- Every test script and the demo close all open figures.

What surprises in the code:
- The class returns two shapes: `WGSLLA2ENU` and `ENU2WGSLLA` give N x 3, but `WGSXYZ2ENU` and `ENU2WGSXYZ` give 3 x N, and `WGSLLA2XYZ` and `WGSXYZ2LLA` take one point and give 3 x 1 (from Functions/GPS.m). The standalone functions always give N x 3.
- `ENU2WGSLLA` turns a 3 x N input to N x 3 by itself, except 3 x 3, which is always read as one point per row; the output of `WGSXYZ2ENU` must be turned by the caller: `ENU2WGSLLA(ENU')` (from its help text; D006).
- Longitude limits differ: the class accepts -180 to 360, the standalone functions -180 to 180 (from Functions/GPS.m:105 and Functions/fcn_GPS_checkInputsToFunctions.m:135).
- The Python and MATLAB defaults are two different base stations, so the same LLA point gives different ENU values (from Python/GPS.py:23-25 and Functions/GPS.m:26-28; Python/README_PYTHON.md).
- The file name `script_test_fcn_compareCSConcersion.m` in the root is misspelled ("Concersion"), as in the README. It is not the test in `Functions/` with the right spelling.
