# Demo: see the same path from two base stations

*Script `DemoScripts/script_demo_GPS_baseStation.m`; it shows `fcn_GPS_lla2enu`. Menu option 2 of `script_demo_GPS`.*

## How to run it

After `script_demo_GPS` has run once (it sets the path), type:
```
script_demo_GPS_baseStation
```
To open it at a panel, for example panel 4:
```
demoStartPanel = 4; script_demo_GPS_baseStation
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal: one point can have two different east and north values | An empty plot in meters |
| 2 of 6 | The setup: the two base stations the test track has had | Station B is north-east of station A |
| 3 of 6 | The path, measured from station A | Station A is the zero point |
| 4 of 6 | The same path, measured from station B, on the same axes | The path seems to move, but the track did not |
| 5 of 6 | The shift, as an arrow at each point | All arrows are alike: the step from A to B, the other way around |
| 6 of 6 | The summary | East, north and up mean nothing without their base station |

## The idea

ENU coordinates are measured from a base station. Take another base station, and every value changes. So data in ENU must always say which base station it used, and two data sets can only be compared if they used the same one.

```
stationA  = [40.8623031194444, -77.8362636138889, 333.817];  % degrees, degrees, meters
stationB  = [40.86368573,      -77.83592832,      344.189];
pathFromA = fcn_GPS_lla2enu(pathLLA, stationA);
pathFromB = fcn_GPS_lla2enu(pathLLA, stationB);
```

This matters in this repo too. The class `GPS` uses station B when no base station is given. The old Python copy, which is not maintained, uses station A.

## The last panel

![The last panel of the demo: the path measured from both base stations, with an arrow for the shift of each point](../Images/DemoExplanation_baseStation_lastPanel.png)

## Try this

- Put `stationB` 1 degree of longitude further east. The shift is then no longer the same for every point: "up" and "north" at the two stations point in clearly different directions.
- Turn `pathFromA` back into degrees with `fcn_GPS_enu2lla`, but give it `stationB` by mistake: the path lands about 150 m away.

## Where it is tested

`Functions/script_test_fcn_GPS_lla2enu.m`.
