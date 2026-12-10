# Otsu thresholding

Otsu selects the threshold that maximizes between-class variance. [ComputeHistogram.m](ComputeHistogram.m) counts integer intensity levels and quantizes normalized floating-point inputs into 256 bins. [OtsuThreshold.m](OtsuThreshold.m) evaluates cumulative probabilities and moments.

$$
\sigma_B^2(t)=w_0(t)w_1(t)[\mu_0(t)-\mu_1(t)]^2
$$

Run [Project1_OtsuBinarization.m](Project1_OtsuBinarization.m) to examine the histogram, variance curve, and binary image.

Reference: [Otsu (1979)](https://doi.org/10.1109/TSMC.1979.4310076).
