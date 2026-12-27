# README_IMAGES.md

IVSG template: README_IMAGES v1.2 (2026-12-16)

This folder keeps the images that the README and the Markdown documents in `Documents/` use. Nothing else goes here: scratch pictures, review pictures and test output stay outside the repo.

## Names: after the image's use, never a work item

- **For a document:** `<DocTopic>_<what>.png`, where `<DocTopic>` is the document's name without `Documentation_GPS_`. Example: `DemoExplanation_baseStation_lastPanel.png`.
- **For the README:** named after the function it shows, for example `fcn_GPS_lla2enu.png`. Pictures that show no single function start with `README_`.
- **The comparison figures:** `fcn_GPS_compareCSConversion_<conversion>_<pair>.png`, with `_meters` at the end when errors in degrees are shown in meters. The pairs are `classVsMATLAB`, `standaloneVsMATLAB` and `classVsStandalone`.

## Making the comparison figures again

`fcn_GPS_compareCSConversion` saves its figures in the current folder, under longer names such as `enu2lla-Difference between GPS class and MATLAB built-in.png`. Run it in an empty folder, then copy the files here under the names above.

## Linking and size

Link an image by a relative path from the document, for example:

    ![The last panel of the demo](../Images/DemoExplanation_baseStation_lastPanel.png)

Keep each image small. Every file must stay under the repo's 20 MB limit.
