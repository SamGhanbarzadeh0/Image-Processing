# Local mean thresholding

[LocalMeanThreshold.m](LocalMeanThreshold.m) compares each pixel with the mean of a padded rectangular neighborhood. The threshold is $(1-s)M$, where $s$ is the contrast margin and $M$ is the local mean. [ImageMean.m](ImageMean.m) computes rectangle sums from a summed-area table.

[Project2_PadArrayMeanBinarization.m](Project2_PadArrayMeanBinarization.m) compares preceding, following, and centered windows with replicate, symmetric, and circular padding. The example uses $s=0.12$.
