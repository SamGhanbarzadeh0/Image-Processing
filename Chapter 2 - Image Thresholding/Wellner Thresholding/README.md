# Wellner-style directional thresholding

[WellnerImage.m](WellnerImage.m) estimates local intensity from adjacent samples along one of four directions. The current pixel is excluded from the mean. The reference length is one eighth of the corresponding image dimension, rounded to the nearest integer with a minimum of one pixel.

[Project3_WellnerThresholding.m](Project3_WellnerThresholding.m) compares four directions and three padding rules at a sensitivity of 0.15. This finite directional window is a variation of the streaming formulation described by Wellner.

Reference: [Wellner (1993), Adaptive thresholding for the DigitalDesk](https://europe.naverlabs.com/research/publications/adaptive-thresholding-for-the-digitaldesk/).
