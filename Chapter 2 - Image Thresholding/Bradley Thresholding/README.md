# Bradley-style adaptive thresholding

[BradleyImage.m](BradleyImage.m) calculates a local mean from four entries of a summed-area table. The threshold is $(1-T)M$, with sensitivity $T$ and neighborhood mean $M$.

[IntegralImage.m](IntegralImage.m) and [IntegralImagePlus.m](IntegralImagePlus.m) compute the summed-area table in two accumulation orders. [Project4_BradleyThresholding.m](Project4_BradleyThresholding.m) compares padding and window placement, using $T=0.08$ for centered windows and $T=0.20$ for one-sided windows.

Reference: [Bradley and Roth (2007)](https://doi.org/10.1080/2151237X.2007.10129236).
