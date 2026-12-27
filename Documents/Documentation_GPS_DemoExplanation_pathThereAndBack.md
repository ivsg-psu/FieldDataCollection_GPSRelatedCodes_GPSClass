# Demo: turn a path from degrees into meters, and back

*Script `DemoScripts/script_demo_GPS_pathThereAndBack.m`; it shows the class `GPS`, with `WGSLLA2ENU` and `ENU2WGSLLA`. Menu option 1 of `script_demo_GPS`.*

## How to run it

After `script_demo_GPS` has run once (it sets the path), type:
```
script_demo_GPS_pathThereAndBack
```
To open it at a panel, for example panel 3:
```
demoStartPanel = 3; script_demo_GPS_pathThereAndBack
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 5 | The goal: positions in degrees, wanted in meters | An empty plot with degrees on both axes |
| 2 of 5 | The setup: 27 points around the test track, and a base station | A degree is a large step: the whole track fits in less than 0.01 degrees |
| 3 of 5 | The same path in meters east and north of the base station | The base station is at 0 m, 0 m, and the track has its true shape |
| 4 of 5 | The meters turned back into degrees, as circles | Every circle lands on its point |
| 5 of 5 | The summary | There and back changes nothing that matters |

## The idea

A GPS receiver gives latitude and longitude, which are angles. A degree of latitude is about 111 km everywhere, but a degree of longitude gets shorter away from the equator: at the test track, about 84 km. So distances and shapes cannot be read from degrees. ENU coordinates (east, north, up) are lengths in meters, measured from a base station.

```
gpsObject = GPS(40.86368573, -77.83592832, 344.189);  % base station: degrees, degrees, meters
pathENU   = gpsObject.WGSLLA2ENU(pathLLA(:,1), pathLLA(:,2), pathLLA(:,3));
pathLLA   = gpsObject.ENU2WGSLLA(pathENU);            % one point per row
```

## The last panel

![The last panel of the demo: the test track in meters east and north of its base station](../Images/DemoExplanation_pathThereAndBack_lastPanel.png)

## Try this

- Change the base station's altitude by 10 m and run it again: only "up" changes, not the picture.
- Keep only three points of the path. Give them one per row, as here: `ENU2WGSLLA` reads a 3 x 3 input as one point per row.

## Where it is tested

`Functions/script_test_GPS.m`.
