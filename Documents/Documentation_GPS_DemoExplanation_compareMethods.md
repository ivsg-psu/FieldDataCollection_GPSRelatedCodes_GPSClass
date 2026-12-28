# Demo: compare three ways to do each conversion

*Script `DemoScripts/script_demo_GPS_compareMethods.m`; it shows `fcn_GPS_compareCSConversion`. Menu option 3 of `script_demo_GPS`.*

It needs the MATLAB toolboxes that hold MATLAB's own conversions, among them the Aerospace Toolbox and the Mapping Toolbox. The other demos do not.

## How to run it

After `script_demo_GPS` has run once (it sets the path), type:
```
script_demo_GPS_compareMethods
```
To open it at a panel, for example panel 3:
```
demoStartPanel = 3; script_demo_GPS_compareMethods
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 4 | The goal: do the class, the standalone functions and MATLAB agree? | An empty plot in meters |
| 2 of 4 | The setup: one path of 647 points, known in all three coordinate systems | The same path is the start of every conversion |
| 3 of 4 (6 steps) | The largest difference between two ways, one conversion per step | The bars are in nanometers (nm), billionths of a meter |
| 4 of 4 | The summary | The three ways agree; what is left is rounding |

## The idea

The three ways are written separately, so an error in one would show as a difference. A computer keeps about 16 digits of a number. Earth-centered coordinates are millions of meters, so their last digit is about one nanometer, and no way of computing can agree better than that.

```
gpsObject  = GPS(baseStationLLA(1), baseStationLLA(2), baseStationLLA(3));
comparison = fcn_GPS_compareCSConversion('lla2enu', pathLLA, baseStationLLA, gpsObject, FigNum=-1);  % -1: no figures
max(abs(comparison.diffAg13))   % class minus MATLAB, in meters
```

Without the `-1`, the function draws the histograms shown in the README and saves them as PNG files in the current folder.

## The last panel

![The last panel of the demo: the largest difference between each two ways, for each of the six conversions, in nanometers](../Images/DemoExplanation_compareMethods_lastPanel.png)

## Try this

- Make the path 1000 times larger (`pathENU = 1000*pathENU`) and compare `'enu2xyz'` again: the differences stay about as small.
- Compare `'lla2enu'` with a wrong base station for the class only: the bars become meters, not nanometers.

## Where it is tested

`Functions/script_test_fcn_GPS_compareCSConversion.m`.
