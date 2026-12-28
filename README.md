

<!--
The following template is based on:
Best-README-Template
Search for this, and you will find!
>
<!-- PROJECT LOGO -->
<br />
<p align="center">
  <!-- <a href="https://github.com/ivsg-psu/FieldDataCollection_GPSRelatedCodes_GPSClass">
    <img src="images/logo.png" alt="Logo" width="80" height="80">
  </a> -->

  <h2 align="center"> FieldDataCollection_GPSRelatedCodes_GPSClass
  </h2>

<img src=".\Images\README_testTrackPath.png" >

  <p align="center">
    The purpose of this code is to support conversions among coordinate systems commonly used for GPS data. These include: East-North-Up (ENU), Latitude-Longitude-Altitude (LLA), and Earth-Centered-Earth-Fixed (ECEF) systems.  Note that UTM coordinates are not yet supported.
    <br />
    <a href="https://github.com/ivsg-psu/FieldDataCollection_GPSRelatedCodes_GPSClass"><strong>Explore the docs »</strong></a>
    <br />
    <br />
    <a href="https://github.com/ivsg-psu/FieldDataCollection_GPSRelatedCodes_GPSClass/blob/main/script_demo_GPS.m">View Demo</a>
    ·
    <a href="https://github.com/ivsg-psu/FieldDataCollection_GPSRelatedCodes_GPSClass/issues">Report Bug</a>
    ·
    <a href="https://github.com/ivsg-psu/FieldDataCollection_GPSRelatedCodes_GPSClass/issues">Request Feature</a>
  </p>
</p>



IVSG template: README v1.1 (2026-12-12)

<!-- TABLE OF CONTENTS -->
<details open="open">
  <summary><h2 style="display: inline-block">Table of Contents</h2></summary>
  <ol>
    <li>
      <a href="#about-the-project">About the Project</a>
    </li>
    <li>
      <a href="#getting-started">Getting Started</a>
      <ul>
        <li><a href="#installation">Installation</a></li>
      </ul>
    </li>
    <li><a href="structure">Repo Structure</a>
	    <ul>
	    <li><a href="#directories">Top-Level Directories</li>
	    <li><a href="#dependencies">Dependencies</li>
	    <li><a href="#functions">Functions</li>
	    </ul>
    </li>
    <li><a href="#usage">Usage</a></li>
	    <ul>
	    <li><a href="#how-to-give-points">How to give points</a></li>
	    <li><a href="#examples">Examples</li>
	    </ul>
    <li><a href="#comparing-coordinate-system-conversion-algorithms">Comparing coordinate system conversion algorithms</a></li>
	    <ul>
	    <li><a href="#lla-to-ecef">LLA to ECEF</li>
      <li><a href="#lla-to-enu">LLA to ENU</li>
      <li><a href="#enu-to-ecef">ENU to ECEF</li>
      <li><a href="#enu-to-lla">ENU to LLA</li>
      <li><a href="#ecef-to-enu">ECEF to ENU</li>
      <li><a href="#ecef-to-lla">ECEF to LLA</li>
	    </ul>
    <li><a href="#license">License</a></li>
    <li><a href="#release-notes">Release notes</a></li>
    <li><a href="#contact">Contact</a></li>
  </ol>
</details>



<!-- ABOUT THE PROJECT -->
## About The Project

<!--[![Product Name Screen Shot][product-screenshot]](https://example.com)-->

For nearly every project within the Intelligent Vehicles and Systems Group (IVSG), GPS data is a key means of obtaining measurements. Such data is usually reported in Latitude Longitude Altitude (LLA) coordiantes to position the measurement relative to the Earth's sphere. However, the use of LLA data is difficult: the numbers produced by GPS are not intuitive to human understanding, the required precision in measurement - often 6 decimals or more - makes data entry difficult to process on single-precision variables, the number lengths make data prone to error and difficult to spot errors, and the coordinate sytem itself is not isometric ("length preserving"). For example, a degree of latitude - due to the original definition of the meter as 1/10,000,000th the distance from the equator to the north pole - always corresponds to (10^7/90) or approximately 111,111 meters. However, a degree of longitude is this distance ONLY around the equator. At the north pole, a degree of longitude corresonds to zero meters. Thus, longitude degrees change in "length" by a factor of 100,000! 

As well, different tool sets use different coordinate systems. For example:

* Traffic simulation tools (SUMO for example) tend to use UTM coordinates

* 3D modeling simulation tools (CARLA, for example) tend to use ENU coordinates

* Mapping systems tend to use LLA coordinates

Thus, there is a need for better data representations and coordinate systems. But each coordinate system encounters challenges, particularly because the representation of roadways typically assumes a "flat" surface. Thus, as the scale of a local area becomes large enough, the errors between a flat approximation versus a spherical approximation begin to grow and can become so pronounced that data begin to disagree depending on the origin used for the flat representation. When operating vehicles over a "large" area, for example tens to hundreds of kilometers, these errors can be so large that one cannot tell, on the "edge" of a mapped region, which lane or which road a vehicle is operating in - even though the so-called precision of the GPS measurement is reporting centimeter-level accuracy.

In the ADS project, we need conversions among the coordinate systems as below: 

<img src=".\Images\README_coordinateSystems.png"  >

This "GPSclass" code assists in performing large the coordinate systems for GPS data, including East-North-Up (ENU), Latitude-Longitude-Altitude (LLA) and Earth-Centered-Earth-Fixed (ECEF) systems. 

NOTE: a companion repository, https://github.com/ivsg-psu/TrafficSimulators_WideAreaCoordinateSystems , reviews the above issues, showing calculations for different transformation sequences, and reveals that particular transformation sequences generate less error than others. 
   

<!-- GETTING STARTED -->
## Getting Started

To get a local copy up and running follow these simple steps.

### Installation

1.  It's recommended to run MATLAB R2025b, the release this code is tested on. The demos need at least R2021a. 

2. Clone the repo
   ```sh
   git clone https://github.com/ivsg-psu/FieldDataCollection_GPSRelatedCodes_GPSClass
   ```
3. Run the main code in the root of the folder (script_demo_GPS.m). It puts this repo's folders on the MATLAB path. It installs nothing and needs no internet connection.
4. Confirm it works! If the code works, the script runs without errors and opens a menu of demos in its own window. Click a demo (or type its number) to watch it: it plays as panels, with buttons along the bottom to step back and forward, pause, change speed, and close. The first demo converts a path at the Penn State Test Track.

## Repo structure
<!-- STRUCTURE OF THE REPO -->
### Directories
The following are the top level directories within the repository:
<ul>
	<li>/DemoScripts folder: Demo scripts that show the code at work, each as panels a reader can step through. The menu of script_demo_GPS runs them. Each has an explanation file, Documents/Documentation_GPS_DemoExplanation_&lt;topic&gt;.md.</li>
	<li>/Documents folder: Descriptions of the functionality and usage of the various MATLAB functions and scripts in the repository.</li>
	<li>/Functions folder: The GPS class (GPS.m), the standalone conversion functions, and their test scripts. Its subfolder DEPRECATED holds old function names that still work, with a warning, and will be removed in a later release.</li>
  <li>/Data folder: The sample paths that the tests and a demo read, described in README_DATA.md.</li>
  <li>/Images folder: The images that this README and the documents use (see Images/README_IMAGES.md).</li>
  <li>/Installer folder: The standard installer for libraries, a copy from DebugTools. This repo needs no libraries, so only the release check uses it.</li>
  <li>/Python folder: An old Python copy of the class. It is not maintained; see Python/README_PYTHON.md.</li>
</ul>

### Dependencies

This repo needs no other library: its list of libraries, dependencies.json, is empty. The comparison function, fcn_GPS_compareCSConversion.m, its test and its demo also call MATLAB's own conversion functions (for example lla2ecef, enu2ecef and wgs84Ellipsoid), which come with MATLAB toolboxes, among them the Aerospace Toolbox and the Mapping Toolbox.

<!-- FUNCTION DEFINITIONS -->
### Functions
**Basic Support Functions**
<ul>
	<li>
    fcn_GPS_checkInputsToFunctions.m : Checks the variable types commonly used in the GPS class to ensure that they are correctly formed.
    <br>
  </li> 
	<li>
    fcn_GPS_arrangePoints.m : Turns points given one per column (3 x N) to one per row, with a warning.
    <br>
  </li> 
	<li>
    fcn_GPS_checkLimitsLLA.m : Stops when a latitude or longitude is out of range, and warns when an altitude is outside the usual limits.
    <br>
  </li> 
	<li>
    fcn_GPS_checkColumnsXYZ.m : Warns when three XYZ points seem to be given one per column.
    <br>
  </li> 
	<li>
    fcn_GPS_setFigureFormat.m : Gives a figure the size, font and grid of the comparison figures below.    <br>
  </li> 
	<li>
    fcn_GPS_demoPanels.m, fcn_GPS_demoMenu.m, fcn_GPS_demoIcon.m : Play the demos, show their menu, and draw their buttons. They are copies from the IVSG template.
    <br>
  </li> 
    

</ul>

**Core Functions**

*The plots in this section are generated by the test scripts,i.e.,script_test_fcn_fcnname, for these core functions.*

<ul>  
	<li>
    fcn_GPS_enu2lla.m : transforms a path(s) in ENU coordinate system to Geodetic coordinate system.
    <br>
    <img src=".\Images\fcn_GPS_enu2lla.png" width="400" height="300">
  </li>	
	<li>
    fcn_GPS_enu2xyz.m : transforms a path(s) in ENU coordinate system to ECEF coordinate system. 
    <br>
    <img src=".\Images\fcn_GPS_enu2xyz.png" width="400" height="300">
  </li>	
	<li>
    fcn_GPS_lla2enu.m: transforms a path(s) in Geodetic coordinate system to ENU coordinate system.
    <br>
    <img src=".\Images\fcn_GPS_lla2enu.png" width="400" height="300">
  </li>	
	<li>
    fcn_GPS_lla2xyz.m : transforms a path(s) in Geodetic coordinate system to ECEF coordinate system. 
    <br>
    <img src=".\Images\fcn_GPS_lla2xyz.png" width="400" height="300">
    </li>	
	<li>
    fcn_GPS_xyz2enu.m : transforms a path(s) in ECEF coordinate system to ENU coordinate system. 
    <br>
    <img src=".\Images\fcn_GPS_xyz2enu.png"  width="400" height="300">
  </li>	
	<li>
    fcn_GPS_xyz2lla.m : transforms a path(s) in ECEF coordinate system to Geodetic coordinate system. 
    <br>
    <img src=".\Images\fcn_GPS_xyz2lla.png"  width="400" height="300">
  </li>	
</ul>
Each of the functions has an associated test script, using the convention

```sh
script_test_fcn_fcnname
```
where fcnname is the function name as listed above.

As well, each of the functions includes a well-documented header that explains inputs and outputs. These are supported by MATLAB's help style so that one can type:

```sh
help fcn_fcnname
```
for any function to view function details.

## Comparing coordinate system conversion algorithms
This section lists comparison of the coordinate conversion algorithms for LLA, ENU and ECEF, from the GPS class, standalone code, and MATLAB built-in code.

The function fcn_GPS_compareCSConversion.m is used to generate all the plots in this section. The demo script_demo_GPS_compareMethods shows the same comparison step by step. 

### LLA to ECEF

The following functions are used: 

- gpsObj.WGSLLA2XYZ (GPS class, supports one point at a time)
- fcn_GPS_lla2xyz (Standalone,vectorized)
- lla2ecef (MATLAB built-in, ,vectorized)

The results are below:
<ul>
	<li>
    <img src=".\Images\fcn_GPS_compareCSConversion_lla2xyz_classVsMATLAB.png" width="640" height="350">
    <img src=".\Images\fcn_GPS_compareCSConversion_lla2xyz_standaloneVsMATLAB.png" width="640" height="350">
    <img src=".\Images\fcn_GPS_compareCSConversion_lla2xyz_classVsStandalone.png" width="640" height="350">
</ul>

### LLA to ENU
The following functions are used: 

- gpsObj.WGSLLA2ENU (GPS class,vectorized)
- fcn_GPS_lla2enu (Standalone,vectorized)
- lla2enu (MATLAB built-in,vectorized)

The results are below:
<ul>
	<li>
    <img src=".\Images\fcn_GPS_compareCSConversion_lla2enu_classVsMATLAB.png" width="640" height="350">
    <img src=".\Images\fcn_GPS_compareCSConversion_lla2enu_standaloneVsMATLAB.png" width="640" height="350">
    <img src=".\Images\fcn_GPS_compareCSConversion_lla2enu_classVsStandalone.png" width="640" height="350">

</ul>

### ENU to ECEF
The following functions are used: 

- gpsObj.ENU2WGSXYZ (GPS class,vectorized)
- fcn_GPS_enu2xyz (Standalone,vectorized)
- enu2ecef (MATLAB built-in, supports one point at a time)

The results are below:
<ul>
	<li>
    <img src=".\Images\fcn_GPS_compareCSConversion_enu2xyz_classVsMATLAB.png" width="640" height="350">
    <img src=".\Images\fcn_GPS_compareCSConversion_enu2xyz_standaloneVsMATLAB.png" width="640" height="350">
    <img src=".\Images\fcn_GPS_compareCSConversion_enu2xyz_classVsStandalone.png" width="640" height="350">
</ul>

### ENU to LLA
The following functions are used: 

- gpsObj.ENU2WGSLLA (GPS class,vectorized)
- fcn_GPS_enu2lla (Standalone,vectorized)
- enu2lla (MATLAB built-in,vectorized)

The results are below:
<ul>
	<li>
    <img src=".\Images\fcn_GPS_compareCSConversion_enu2lla_classVsMATLAB.png" width="640" height="350">
    <img src=".\Images\fcn_GPS_compareCSConversion_enu2lla_standaloneVsMATLAB.png" width="640" height="350">
    <img src=".\Images\fcn_GPS_compareCSConversion_enu2lla_classVsStandalone.png" width="640" height="350">
</ul>

*The figures above show latitude and longitude only, in degrees. The figures below show all three errors in meters: a degree of latitude counts as 111,111 meters, a degree of longitude as that times the cosine of the latitude, and altitude is already in meters.*
<ul>
	<li>
    <img src=".\Images\fcn_GPS_compareCSConversion_enu2lla_classVsMATLAB_meters.png" width="640" height="350">
    <img src=".\Images\fcn_GPS_compareCSConversion_enu2lla_standaloneVsMATLAB_meters.png" width="640" height="350">
    <img src=".\Images\fcn_GPS_compareCSConversion_enu2lla_classVsStandalone_meters.png" width="640" height="350">
</ul>

### ECEF to ENU
The following functions are used: 

- gpsObj.WGSXYZ2ENU (GPS class,vectorized)
- fcn_GPS_xyz2enu (Standalone,vectorized)
- ecef2enu (MATLAB built-in,supports one point at a time)

The results are below:
<ul>
	<li>
    <img src=".\Images\fcn_GPS_compareCSConversion_xyz2enu_classVsMATLAB.png" width="640" height="350">
    <img src=".\Images\fcn_GPS_compareCSConversion_xyz2enu_standaloneVsMATLAB.png" width="640" height="350">
    <img src=".\Images\fcn_GPS_compareCSConversion_xyz2enu_classVsStandalone.png" width="640" height="350">
</ul>

### ECEF to LLA
The following functions are used: 

- gpsObj.WGSXYZ2LLA (GPS class,supports one point at a time)
- fcn_GPS_xyz2lla (Standalone,vectorized)
- ecef2lla (MATLAB built-in,vectorized)

The results are below:
<ul>
	<li>
    <img src=".\Images\fcn_GPS_compareCSConversion_xyz2lla_classVsMATLAB.png" width="640" height="350">
    <img src=".\Images\fcn_GPS_compareCSConversion_xyz2lla_standaloneVsMATLAB.png" width="640" height="350">
    <img src=".\Images\fcn_GPS_compareCSConversion_xyz2lla_classVsStandalone.png" width="640" height="350">  
</ul>

*The figures above show latitude and longitude only, in degrees. The figures below show all three errors in meters: a degree of latitude counts as 111,111 meters, a degree of longitude as that times the cosine of the latitude, and altitude is already in meters.*
<ul>
	<li>
    <img src=".\Images\fcn_GPS_compareCSConversion_xyz2lla_classVsMATLAB_meters.png" width="640" height="350">
    <img src=".\Images\fcn_GPS_compareCSConversion_xyz2lla_standaloneVsMATLAB_meters.png" width="640" height="350">
    <img src=".\Images\fcn_GPS_compareCSConversion_xyz2lla_classVsStandalone_meters.png" width="640" height="350">  
</ul>






<!-- USAGE EXAMPLES -->
## Usage
<!-- Use this space to show useful examples of how a project can be used.
Additional screenshots, code examples and demos work well in this space. You may
also link to more resources. -->

### How to give points

**Points are N x 3: one point per row.** This holds for the class and for all functions, for what you give and for what you get. One point is 1 x 3.

* **3 x N (one point per column) still works, with a warning** (`GPS:points:notNx3`). Please turn such points yourself: write `points'` in place of `points`.
* **Exactly three points (3 x 3) are always read as one point per row.** Their size cannot show a mistake: three points given one per column are converted wrongly. For ENU there is no warning. For three XYZ points near the ground, the code can mostly tell, and warns (`GPS:points:maybeColumns`); `help fcn_GPS_checkColumnsXYZ` says what it misses. So always give one point per row.
* **Older code:** up to release GPSClass_v2023_06_29, `WGSXYZ2ENU` and `ENU2WGSXYZ` gave one point per column. If your code turns their result, take that out. These two methods say so once per MATLAB session (`GPS:points:outputIsNx3`).

**Latitude, longitude and altitude are checked** when you give them:

| | Allowed | Outside |
|---|---|---|
| Latitude | -90 to 90 degrees | an error |
| Longitude | -180 to 180 degrees | an error; for 180 to 360 degrees, subtract 360 |
| Altitude | -500 to 15000 meters | the warning `GPS:points:outsideLimits`; the point is still converted |

To switch a warning off, for example the altitude warning for satellites: `warning('off','GPS:points:outsideLimits')`.

### Examples

1. Run the main script to set up the workspace and open the menu of demos:

   ```sh
   script_demo_GPS
   ```
    The first demo shows the main class of this code, GPS.m: it converts a path at the test track from LLA to ENU and back.

2. Convert points with the class. Give one point per row (see [How to give points](#how-to-give-points)):

   ```matlab
   gps_object = GPS(40.86368573, -77.83592832, 344.189);     % base station: latitude (deg), longitude (deg), altitude (m)
   ENU = gps_object.WGSLLA2ENU(LLA(:,1), LLA(:,2), LLA(:,3)); % east, north, up (m)
   LLA = gps_object.ENU2WGSLLA(ENU);                          % latitude (deg), longitude (deg), altitude (m)
   ```

3. Convert points with a standalone function, and plot them:

   ```matlab
   baseStation = [40.86368573, -77.83592832, 344.189];
   ENU = fcn_GPS_lla2enu(LLA, baseStation, FigNum=1);         % FigNum: the figure to plot into; leave it out for no plot
   ENU = fcn_GPS_lla2enu(LLA, baseStation, FigNum=-1);        % -1: fast mode, without input checks and plots
   ```

For more examples, see the test scripts in the [Functions folder](https://github.com/ivsg-psu/FieldDataCollection_GPSRelatedCodes_GPSClass/tree/main/Functions), such as script_test_GPS.m for the class and script_test_fcn_GPS_xyz2lla.m for one standalone function.

<!-- LICENSE -->
## License

Distributed under the MIT License. See `LICENSE` for more information.


## Release notes

Releases are listed newest first.

### GPSClass_v2026_12_27

Corrects the GPS class for exactly three points, for several points at once and for points at satellite heights; reads points the same way everywhere, one per row; adds demos and tests that compare values; and brings the repo to the IVSG template v1.10.

**Fixed**

* **Three points at once:** `ENU2WGSLLA` converted exactly three points, given one per row, wrongly and without an error. In our test the result was off by up to 0.0059 degrees, several hundred meters.
* **Satellite heights:** `WGSXYZ2LLA`, and `ENU2WGSLLA` which uses it, never finished for some points far above the ground, for example at 20,000 km near the equator. They now give the right answer up to the distance of the moon, and an error instead of an endless loop if there is no answer.
* **Several points in `WGSXYZ2LLA`:** with two or more points it gave one wrong answer, without an error. It now converts them all.
* **One point as a column in `WGSXYZ2ENU`:** it gave a wrong 3 x 3 table, without an error. It now gives the right answer.
* **Comparison figures:** the comparison function multiplied altitude errors, already in meters, by the meters in a degree. The figures in this README are new.
* **README:** the clone address, links, dependencies and folder list are corrected.

**What's new**

* **One layout for points:** every method and function takes and gives N x 3, one point per row. 3 x N input works everywhere too, with a warning that says what to change. See [How to give points](#how-to-give-points).
* **`FigNum=` in seven functions:** the six conversions `fcn_GPS_lla2enu`, `fcn_GPS_lla2xyz`, `fcn_GPS_enu2lla`, `fcn_GPS_enu2xyz`, `fcn_GPS_xyz2enu`, `fcn_GPS_xyz2lla`, and `fcn_GPS_compareCSConversion`, take the figure number by name, for example `fcn_GPS_lla2enu(LLA, baseStation, FigNum=1)`. `FigNum=-1` is fast mode: no plots and no input checks. The older form, `fcn_GPS_lla2enu(LLA, baseStation, 1)`, goes on working and gives the same results; use the new one in new code. Giving both at once is an error.
* **Checks:** an altitude outside -500 to 15000 meters brings a warning, and so do three XYZ points that seem to be given one per column.
* **Demos:** `script_demo_GPS` opens a menu of three demos that play as panels, each with an explanation file in Documents.
* **No libraries to install:** the code runs without DebugTools and without an internet connection.
* **Tests:** `script_test_GPS` tests the class, and every function has a test that compares values.

**What may break**

* **The properties of the class have new names.** An old name stops with the error "Unrecognized property" (for the two constants: "has no Constant property"). Write the new name in your code, and while you are there, check that the points you give are one per row:

  | Old name | New name |
  |---|---|
  | `reference_latitude` | `referenceLatitude` |
  | `reference_longitude` | `referenceLongitude` |
  | `reference_altitude` | `referenceAltitude` |
  | `A_EARTH` | `aEarth` |
  | `NAV_E2` | `navE2` |

* **GPS objects saved in a .mat file** by an earlier release do not keep their base station. They load with the warning `GPS:loadobj:oldNames` and a base station of NaN, so every answer that uses it is NaN. Make the object again with `GPS(latitude, longitude, altitude)`, and save it again.
* **`WGSXYZ2ENU` and `ENU2WGSXYZ` now give N x 3, one point per row.** They gave 3 x N. If your code turns the result, take that out. This matters most with exactly three points, where a turned result is read wrongly. The two methods say so once per MATLAB session.
  * before: `ENU = gps_object.WGSXYZ2ENU(XYZ)';`
  * now: `ENU = gps_object.WGSXYZ2ENU(XYZ);`
* **`WGSLLA2XYZ` and `WGSXYZ2LLA` now give one point as a row, 1 x 3.** They gave a column, 3 x 1. Code that turns the result, or puts it together with other columns, must change.
* **Exactly three points, one per column:** a 3 x 3 input fits both layouts. It is now always read as one point per **row**. If your points are in columns, turn them yourself. This is right for any number of points in columns:
  * before: `LLA = gps_object.ENU2WGSLLA(ENU);`
  * now: `LLA = gps_object.ENU2WGSLLA(ENU');`
* **Longitudes of 180 to 360 degrees are an error in the class too.** Subtract 360: write -77.84 in place of 282.16.
* **New warnings:** code that gives points one per column, an altitude outside -500 to 15000 meters, or three XYZ points in columns now prints a warning. Each has a name, so you can switch it off: `GPS:points:notNx3`, `GPS:points:outsideLimits`, `GPS:points:maybeColumns` and `GPS:points:outputIsNx3`.
* **An error where a call used to hang:** `WGSXYZ2LLA` and `ENU2WGSLLA` used to run forever for some points. Up to the distance of the moon they now give the answer. For points very much farther away they may stop with the error `GPS:WGSXYZ2LLA:didNotSettle`, and `fcn_GPS_xyz2lla` with `GPS:xyz2lla:didNotSettle`, so code that converts such points must be ready for it.
* **Main script:** `script_test_GPSclass` is now `script_demo_GPS`. The comparison script in the root folder is now the demo `script_demo_GPS_compareMethods`.
* **Two functions have new names.** The old names still work, with a warning that gives the new name, from the folder Functions/DEPRECATED. They will be removed in a later release, so write the new name in your code; the inputs and outputs are the same:
  * before: `fcn_compareCSConversion`, now: `fcn_GPS_compareCSConversion`
  * before: `fcn_setFigureFormat`, now: `fcn_GPS_setFigureFormat`
* **Sample paths:** the three `sample_path_..._data.csv` files are now in the Data folder.

**Known issues**

* **Python:** the copy in the Python folder is old and not maintained. It needs a file that is not in this repository, and its default base station is an older one.

### Earlier releases

* GPSClass_v2023_06_29: a 3 x N path given to the class is turned to N x 3; updated installer.
* GPSClass_v2023_04_21: the new base station coordinates of the test track, calibrated on 2023/03/17; `ENU2WGSLLA` uses the default base station correctly.


<!-- CONTACT -->
## Contact
Sean Brennan - sbrennan@psu.edu

Project Link: [https://github.com/ivsg-psu/FieldDataCollection_GPSRelatedCodes_GPSClass](https://github.com/ivsg-psu/FieldDataCollection_GPSRelatedCodes_GPSClass)



<!-- MARKDOWN LINKS & IMAGES -->
<!-- https://www.markdownguide.org/basic-syntax/#reference-style-links -->
[contributors-shield]: https://img.shields.io/github/contributors/ivsg-psu/FieldDataCollection_GPSRelatedCodes_GPSClass.svg?style=for-the-badge
[contributors-url]: https://github.com/ivsg-psu/FieldDataCollection_GPSRelatedCodes_GPSClass/graphs/contributors
[forks-shield]: https://img.shields.io/github/forks/ivsg-psu/FieldDataCollection_GPSRelatedCodes_GPSClass.svg?style=for-the-badge
[forks-url]: https://github.com/ivsg-psu/FieldDataCollection_GPSRelatedCodes_GPSClass/network/members
[stars-shield]: https://img.shields.io/github/stars/ivsg-psu/FieldDataCollection_GPSRelatedCodes_GPSClass.svg?style=for-the-badge
[stars-url]: https://github.com/ivsg-psu/FieldDataCollection_GPSRelatedCodes_GPSClass/stargazers
[issues-shield]: https://img.shields.io/github/issues/ivsg-psu/FieldDataCollection_GPSRelatedCodes_GPSClass.svg?style=for-the-badge
[issues-url]: https://github.com/ivsg-psu/FieldDataCollection_GPSRelatedCodes_GPSClass/issues
[license-shield]: https://img.shields.io/github/license/ivsg-psu/FieldDataCollection_GPSRelatedCodes_GPSClass.svg?style=for-the-badge
[license-url]: https://github.com/ivsg-psu/FieldDataCollection_GPSRelatedCodes_GPSClass/blob/master/LICENSE.txt








