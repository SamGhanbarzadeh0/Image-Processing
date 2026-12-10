# Image Processing

MATLAB implementations of global and adaptive image thresholding. The examples examine the role of local intensity, window placement, and illumination in binary segmentation.

## Chapters

| Chapter | Topics |
|---|---|
| [Chapter 2 - Image Thresholding](Chapter%202%20-%20Image%20Thresholding/README.md) | Otsu, local mean, Wellner-style and Bradley-style thresholding. |

MATLAB R2024a and Image Processing Toolbox are used for the experiments.

## Thresholding examples

![Local and global thresholding under uneven illumination](Chapter%202%20-%20Image%20Thresholding/Figures/case_light_2.png)

Mean Dice on the 60 synthetic images was 0.8505 for centered Bradley thresholding at T=0.08, 0.8105 for MATLAB adaptive mean, and 0.6118 for Otsu. The [chapter results](Chapter%202%20-%20Image%20Thresholding/README.md) contain all 13 configurations and the [figure gallery](Chapter%202%20-%20Image%20Thresholding/Figures/README.md) includes the MATLAB sample images.

![Thresholding of the cameraman image](Chapter%202%20-%20Image%20Thresholding/Figures/native_cameraman.png)
