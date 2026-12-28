# Style exceptions (approved by the repo owner; see matlab-ivsg-style §5)

The two old names `fcn_compareCSConversion` and `fcn_setFigureFormat` need no row: they are wrappers in `Functions/DEPRECATED/`, where replaced code may keep its old name (D015; skill matlab-ivsg-style §3a). They warn, and will be removed in a later release.

| Rule | Path | Reason | Approved by | Date |
|---|---|---|---|---|
| MUST 1 names | Functions/GPS.m | a class, not a function; a new name would break every caller (D017) | Sean Brennan | 2026-12-27 |
| MUST 1 names | Functions/script_test_GPS.m | the test of the class GPS, named after it (D017) | Sean Brennan | 2026-12-27 |
| MUST 3 function layout, no FigNum option | Functions/fcn_GPS_arrangePoints.m | draws nothing (D017) | Sean Brennan | 2026-12-27 |
| MUST 3 function layout, no FigNum option | Functions/fcn_GPS_checkLimitsLLA.m | draws nothing (D017) | Sean Brennan | 2026-12-27 |
| MUST 3 function layout, no FigNum option | Functions/fcn_GPS_checkColumnsXYZ.m | draws nothing (D017) | Sean Brennan | 2026-12-27 |
| MUST 3 function layout, no FigNum option | Functions/fcn_GPS_checkInputsToFunctions.m | draws nothing (D017) | Sean Brennan | 2026-12-27 |
| MUST 3 function layout, no FigNum option | Functions/fcn_GPS_setFigureFormat.m | takes the handle of the figure to format in its place (D017) | Sean Brennan | 2026-12-27 |
