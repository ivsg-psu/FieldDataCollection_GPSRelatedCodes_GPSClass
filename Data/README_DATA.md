# README_DATA.md
Last update:  2026-12-27 by S. Brennan (drafted with Claude)

IVSG template: README_DATA v1.0 (2026-11-29)

## Description

One sample path of 647 points, given in the three coordinate systems this repo converts between. The test scripts and the demo script_demo_GPS_compareMethods read these files. Each file has one point per row and no header line.

| File | Columns | Units |
|---|---|---|
| sample_path_LLA_data.csv | latitude, longitude, altitude | degrees, degrees, meters |
| sample_path_ENU_data.csv | east, north, up | meters |
| sample_path_XYZ_data.csv | X, Y, Z (earth-centered, ECEF) | meters |

The ENU file is measured from the base station at latitude 40.7934 degrees, longitude -77.8600 degrees and altitude 351.7392 m.

Where the path was recorded or made, and when, is not known: the files came into the repo without a note. (The files were in the Functions folder until release GPSClass_v2026_12_27.)

---

## Getting Started

* To see the data used, run script_demo_GPS, then the demo script_demo_GPS_compareMethods. Its panel 2 draws the path.
* To read a file: `pathLLA = readmatrix('sample_path_LLA_data.csv');`

### Dependencies

* Nothing else must be installed to read the files.

---
## Help

The main README.md says how to set up the repo and what each conversion does.
