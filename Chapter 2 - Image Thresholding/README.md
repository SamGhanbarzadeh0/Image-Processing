# Chapter 2 - Image Thresholding

Global and adaptive thresholding of grayscale images in MATLAB. The experiments compare the intensity histogram with rectangular and directional local means.

## Methods

| Method | Reference intensity |
|---|---|
| [Otsu](OTSU%20Binarization/README.md) | Global histogram |
| [Local mean](Simple%20Mean%20Binarization/README.md) | Rectangular neighborhood |
| [Wellner](Wellner%20Thresholding/README.md) | Directional neighborhood |
| [Bradley](Bradley%20Thresholding/README.md) | Integral-image local mean |

## Results

The experiment uses 60 synthetic images (128 x 128), crossing five foreground geometries with three illumination profiles, two contrast/noise settings, and two deterministic noise realizations. All 13 configurations use the same images. The foreground masks are compared using Dice and intersection over union (IoU).

| Configuration | Mean Dice | Minimum Dice | Mean IoU |
|---|---:|---:|---:|
| Otsu | 0.6118 | 0.2644 | 0.5176 |
| MATLAB Otsu | 0.6130 | 0.2638 | 0.5187 |
| Local mean (s=0) | 0.4684 | 0.2817 | 0.3226 |
| Local mean (s=0.12) | 0.7468 | 0.3260 | 0.6447 |
| MATLAB adaptive mean | 0.8105 | 0.4408 | 0.7154 |
| Wellner LR | 0.6814 | 0.3412 | 0.5398 |
| Wellner RL | 0.7374 | 0.3817 | 0.6055 |
| Wellner UD | 0.5364 | 0.1563 | 0.3975 |
| Wellner DU | 0.5553 | 0.0759 | 0.4180 |
| Bradley Pre | 0.4409 | 0.1080 | 0.3159 |
| Bradley Post | 0.4893 | 0.1589 | 0.3584 |
| Bradley Both (T=0.20) | 0.4574 | 0.0185 | 0.3771 |
| Bradley Both (T=0.08) | 0.8505 | 0.5124 | 0.7653 |

The centered Bradley window gives mean Dice 0.8505 at T=0.08 and 0.4574 at T=0.20. The corresponding values for the local mean are 0.7468 at s=0.12 and 0.4684 at s=0.

![Synthetic thresholding comparison](Figures/case_light_2.png)

![Cameraman](Figures/native_cameraman.png)

![Printed text](Figures/printedtext_comparison.png)

See the [figure gallery](Figures/README.md), [method summary](Results/method_summary.csv), [per-image metrics](Results/matched_metrics.csv), [synthetic arrays](Results/matched_arrays.mat), and [sample-image measurements](Results/native_method_results.csv). The [sample-image arrays](Results/native_image_arrays.mat) contain inputs and masks.

## Run

MATLAB R2024a with Image Processing Toolbox. Open a method folder and run its project script, or run the experiment from the repository root:

    run('tests/run_tests.m')
    run('tests/run_benchmark.m')

## Limitations

The synthetic images contain predefined shapes and illumination fields. Window sizes and sensitivities are held fixed within each configuration. The centered Bradley sensitivity of 0.08 was selected using synthetic images. The eight sample images have no reference masks; the reported segmentation measures are descriptive. Runtime depends on the computing environment.

## References

1. Otsu, N. (1979). A threshold selection method from gray-level histograms. *IEEE Transactions on Systems, Man, and Cybernetics*, 9(1), 62-66. https://doi.org/10.1109/TSMC.1979.4310076
2. Wellner, P. D. (1993). Adaptive thresholding for the DigitalDesk. EuroPARC Technical Report EPC-93-110.
3. Bradley, D., & Roth, G. (2007). Adaptive thresholding using the integral image. *Journal of Graphics Tools*, 12(2), 13-21. https://doi.org/10.1080/2151237X.2007.10129236
