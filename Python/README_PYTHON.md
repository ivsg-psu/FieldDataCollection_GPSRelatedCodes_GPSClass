# README_PYTHON.md

**This folder is an old copy and is not maintained.** Use the MATLAB class, `Functions/GPS.m`, instead.

Two known faults (found by reading the code on 2026-12-27; the code was not run):

- `GPS.py` and `GPS_test.py` import `ecef`, and `GPS_test.py` also imports `ellipsoid`. Neither file is in this repository, so the code does not start as it is.
- The default base station in `GPS.py` (latitude 40.8623031194444, longitude -77.8362636138889, altitude 333.817 m) is the older one at the test track. The MATLAB class uses the one calibrated on 03/17/2023. With the defaults, the same point therefore gives different ENU values in Python and in MATLAB, by roughly 150 m in north.
