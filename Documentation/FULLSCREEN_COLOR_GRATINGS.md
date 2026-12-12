# Fullscreen color gratings

Select **Forage_FullscreenColorGratings** in MarmoV6 (noise type 18).
In MarmoV6.m click **Initialize** and select the observer before the screen
opens. The pilot retains the forage target and photodiode patch. It makes
no phenotype call. For scripted sessions use, for example,
`[S,P] = Forage_FullscreenColorGratings('T_543_563')`.

| Observer argument | Model | Trials in three blocks |
|---|---|---:|
| `T_556_563` | Δ7, L 563 and M 556 nm | 63 |
| `T_543_556` | Δ13, L 556 and M 543 nm | 63 |
| `T_543_563` | Δ20, L 563 and M 543 nm | 63 |
| `all` | All three marmoset models interleaved | 189 |
| `human` | Human LMS, 558/530/420 nm | 63 |
| `sweep` or omitted | Original red–green balance sweep | Typically 108 |

Choose a pair from independently known genotype or phenotype. All marmoset
models use S = 423 nm. In combined runs each model retains its own controls,
even when the rendered images coincide. Only the model matching the animal
predicts its cone contrasts. The human preset uses S.humanConeCalibrationFile.
Only an explicit S.allowDummyHumanConeCalibration enables proxy previews.

Each LMS model gets L, M, S, L+M, L−M, S−(L+M) and achromatic gratings.
Each direction uses 80% of its own symmetric gamut. Compare responses using
the saved contrasts because amplitudes can differ between axes and models.
L−M specifies equal opposing cone contrasts without a photometric null constraint.
S.colorGratingObserver and PR.hNoise.bank.Observer record the selection.
Use the frame's axis index to read bank.Model, bank.Labels and bank.LMSRows
for LMS runs. The latter selects the L, M and S columns in bank.TargetContrast
and bank.RealizedF1. Human columns are L, M, S and photopic Y.

## Evidence and choices

[Martin and colleagues (2011), Methods and Fig. 1](https://pmc.ncbi.nlm.nih.gov/articles/PMC3112556/)
varied the relative intensities of opposing red and green components. At low
spatial frequency, a minimum in first-harmonic response accompanied by a phase
reversal near a predicted pigment null provided a check on the cone model.
Their aperture was tuned to each cell after initial testing with a 4° aperture.
Here the grating fills the screen to cover many receptive fields simultaneously.
Surround recruitment and retinal phase can therefore differ across cells.

[Response variability of marmoset parvocellular neurons (2007)](https://pmc.ncbi.nlm.nih.gov/articles/PMC2075379/)
motivates 4 Hz, 13 nominal cycles per trial (3.25 s), three repeats and a
very low frequency below 0.02 cycles/degree. Our vertical bars drift rightward
at 0.015, 0.25 or 1 cycle/degree. The latter two frequencies, 0.5 s interval,
balance grid and randomized complete blocks are pilot choices. At 0.015 cpd
the screen may show less than a full cycle. Local time means are fixed over
complete cycles, but the instantaneous screen average can change.

## Marmoset calibration and red–green sweep

Set S.marmosetCandidateCalibrationFile to the monitor's ConeMath2026 runtime,
or use SupportData/ConeCalibration/MarmosetCandidateCones/ConeMath2026_runtime.mat.
The preset requires the matching monitor, pigment model, calibration age at
most 365 days, empirical software gamma and 8-bit codes. Confirm geometry
and a refresh rate divisible by four. No proxy fallback is provided.

For red fraction f, the linear RGB excursion is proportional to
[f/Yr, −(1−f)/Yg, 0], where Yr and Yg are calibrated primary luminances.
Each component follows the same drifting cosine with opposite signs.
Only f = 0.5 cancels modeled photopic Y. The three additional calculated
balances null the modeled 563, 556 or 543 nm pigment individually. Blue
drive is fixed during R−G, which does not guarantee S-cone or rod silence.
The in-phase R+G control has equal luminance contributions and fixed blue.
The achromatic control scales all three primaries together. The common
absolute modulation budget uses 80% of the tightest gamut limit across
conditions. Cone contrasts vary with balance.

Inspect PR.hNoise.bank for the linear excursions, red fractions, checksum
and target versus predicted quantized F1 contrasts. Columns are 563, 556,
543, 423 nm, rod and photopic Y. RealizedF1 and MeanShift are calculations
on a sampled cycle, not spectral measurements. Before recording, measure
the background and both extrema for each axis, check intermediate codes,
verify timing with a photodiode and check for spatial nonuniformity.
The preset does not enforce measured spectral verification.

## Analysis and tests

PR.NoiseHistoryColumns labels the flip times, block, condition, axis index,
spatial and temporal frequencies, and center phase. Add 360 × cpd × xDeg
for an RF at horizontal screen position xDeg right of center. Account for
gaze and exclude saccades and target overlap. Check actual flip intervals,
select complete cycles and compare complex F1 across balances within each
spatial frequency. Inspect amplitude minima and phase on either side.
Interpret fine-grating responses cautiously because chromatic aberration
can introduce luminance cues.

Run the following from the repository root in MATLAB.

    addpath('tests','SupportFunctions')
    if isfolder('tests/color'), addpath('tests/color'); end
    test_fullscreen_color_gratings

The synthetic tests do not open a display or verify the physical monitor.
