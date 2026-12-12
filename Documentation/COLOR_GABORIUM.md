# Dense color Gabor mapping

Choose **Forage_ColorGaborium** (type 19) in MarmoV6.m. Initialize with a
known marmoset pair, all three pairs, or human. The observer names and
calibration files follow [fullscreen color gratings](FULLSCREEN_COLOR_GRATINGS.md).
Scripted example: `[S,P] = Forage_ColorGaborium('T_543_563')`.

## Color sampling

| P.colorNoiseMode | What varies | Interpretation |
|---|---|---|
| 1 (default) | One calibrated axis per trial, independent signs per patch | L, M, S, L+M, L−M, S−(L+M), achromatic in shuffled blocks |
| 2 | Three independent Gaussian weights per patch in linear RGB | Broadband primary noise. The observer affects contrast interpretation, not the random draws |
| 3 | Independent binary L, M and S weights per patch | Simultaneous cone noise with one model per trial |

[Reid and Shapley (2002)](https://www.jneurosci.org/content/22/14/6158)
used binary m-sequence grids to map cone contributions in macaque LGN.
[Horwitz (2021)](https://pmc.ncbi.nlm.nih.gov/articles/PMC8219838/)
used a 10 by 10 grid with 0.2° checks, independent Gaussian RGB draws
and 60 Hz updates for LGN characterization. Those studies motivate modes
1 and 2. [Weller and Horwitz](https://faculty.washington.edu/ghorwitz/wordpress/wp-content/uploads/2018/01/Weller.pdf)
also describe independent binary cone draws in cortical white-noise mapping.

This pilot replaces checks with random, overlapping Gabor carriers. Neighboring
pixels share spatial structure. Use the actual stimulus covariance when fitting
RFs. A raw spike-triggered average can blur the estimated filter. The random
signs are pseudorandom draws, not an m-sequence. Phase is also randomized.

## Defaults and units

At each 60 Hz update, 1,800 centers fall in a 40° square around screen center.
The Nov02 reference supplies the sigma range and support. Frequencies are
uniform from 0.5 to min(16, 0.45 × pixels/degree) cpd. Orientations and
phases span the full circle. Each 10 s trial starts with a fresh field.
Repeated display frames reuse the same field. The update rate must divide
the display rate. Probe and photodiode overlays are outside the noise model.

P.colorNoiseGain defaults to 0.4. In mode 1 it scales the grating bank's
axis-specific excursion. In mode 2 it sets the Gaussian standard deviation
as a fraction of each primary's symmetric headroom. Mode 3 rescales the
three isolating vectors together so all eight sign combinations fit before
gain. These are coefficient scales, not matched RMS contrasts.

Signed RGB excursions add in a floating-point buffer. At pixels exceeding
gamut the sum scales back along its RGB direction before empirical gamma
encoding. This nonlinear step can affect covariance. Check its incidence
on your rig, particularly for Gaussian noise. Measure rendered colors,
silent-cone leakage and photodiode cadence before collecting data.

## Replay

Use PR.NoiseHistoryColumns and PR.NoiseHistory. In mode 2 axisIndex is zero.
In mode 3 it indexes the first of the model's three isolating rows. A zero
holdIndex marks the first flip of a new field.

    h = PR.hNoise;
    r = PR.NoiseHistory(1,:);
    f = stimuli.colorGaborField(h.cfg,h.bank,r(2),r(5));
    [rgb,limited,linear] = stimuli.colorGaborReplay(f,S.colorGratingCalibration,S.screenRect);
    fractionLimited = mean(limited(:));

RGB codes and linear targets exclude task overlays. Run
`addpath('tests','SupportFunctions'); test_color_gaborium` for numerical
tests. If the fixtures have moved, add tests/color as well. Pass true to
open a small PTB window for GPU readback. This test skips timing checks.
