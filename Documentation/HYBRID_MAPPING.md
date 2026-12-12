# Hybrid Gaborium and controlled closure triad

Both presets use PR_ForageProceduralNoise and its normal post-flip timestamps.
These stimuli are for experimental screening, not a validated RF-mapping replacement.

## Presets

- Forage_HybridGaborium: 1,800 slots, 32 layouts, eight matched Phi conditions;
  0.75/1.5 cpd compounds, initially 5% replacement, sigma 0.6667 degrees,
  compound contrast 0.10. The background now follows the verified Nov02 settings.
- Forage_BalancedGaboriumReference: fraction zero, 2,500 independent backgrounds,
  one frame per layout. It avoids eight duplicate labels for each reference image.
- Forage_HartleyClosureTriad: fixed geometry and a shuffled 512-sample factorial
  schedule. Defaults: two 0.75 cpd vectors, 90-degree opening, bisector 0 degrees,
  contrast 0.10 per carrier. The third vector is their exact sum.

## Verified Nov02 reference

Inspected in place on huklaban1 on December 2, 2026:
/mnt/NPX/Luke/20261102/Luke 2026-11-02/ForagePregenRepeatingNoise_Luke_021126_00.mat

Session SHA256:
b5e45d9698a718f09ee3637fcd487bb973c2d17a254a92a30c876f6bd1ce9652

All 120 noise trials shared these parameters. Remote MATLAB loaded the saved
stimuli.gabornoise object using the lab class definition. The compact source
record is stimuli.nov02GaborReference.

| Setting | Verified value |
|---|---|
| Renderer | stimuli.gabornoise, not densegabornoise |
| Slots / field | 1,800 / 40-degree square |
| Frequency | Uniform 0.5--16 cpd |
| minScale / scaleRange | 0.1 / 0.25 |
| Pixel density | 50.91435299254751 pixels/degree |
| Sigma degrees | (0.1 + 0.25*U)/2 + 1/(4*pixPerDeg) |
| Saved sampled sigmas | Approximately 0.0550--0.1798 degrees |
| Texture half-width | 32 pixels, approximately 0.6285 degrees |
| P.noiseContrast, object contrast, mypars(4,:) | All 2.0 |
| Normalization / premultiplier | Disabled / 0.5 |
| Bank / update rate | 2,500 images / 60 Hz (240 Hz display) |
| Background / gamma | 127 / 2.1896766666666667 |

2.0 is the raw shader parameter, not measured displayed image contrast. The
saved shader arguments confirm it was not overwritten in this bank. The shader
multiplies it by 0.5 before color modulation and summation. Bank generation
also applies clipping, gamma handling and uint8 conversion. Do not label the
result as a measured 200% displayed contrast.

The new balanced generator uses the verified physical width bounds, frequency
range, background contrast and support, with full-circle background phases.
It does not reproduce the historical random layouts or stored pixels. Bank A
remains the saved ..._Stim.mat (StimFramesu8, 2,500 frames). Claiming that A versus
B isolates only polarity requires historical/new-renderer pixel comparisons
and matching display transfer functions and acquisition conditions.

## Hybrid controls

noiseContrast changes only background carriers; hybridContrast changes only
replacement carriers. hybridInheritWidth=1 retains each replaced slot's exact
sigma for both carriers. Zero uses the fixed hybridSigmaDeg. Thus fixed .175
is different from inherited widths. Candidate fractions .025, .05 and .10
replace 45, 90 and 180 slots. The fixed width candidates remain .175, .25/.75
and .5/.75 degrees.

Backgrounds remain fixed across matched conditions. Each carrier has its own
support crop, so larger compounds do not enlarge background patches. There is
no per-frame normalization. Rendering reuses the PTB Gabor shader and additive
blending. Cosine phases convert to shader phases by adding 90 degrees. Stored
wavevectors use x right/y down; draw angles account for the inverted texture
y axis. The expected Nov02 WPH phase is negative Phi.

Compound coarse phases use 16 bins. Counts within one layout differ by at most
one; starting bins now cycle deterministically over all 16 bins across layouts.
The default 32-layout bank therefore has exact aggregate phase counts for all
three replacement fractions. This does NOT guarantee identical RF-weighted
fine-only responses. hybridGaborBalance saves per-layout coarse histograms,
per-condition fine histograms and phase-only cosine/sine means. These diagnostics
are not a substitute for an RF-pooled image-feature screen.

At fraction zero the matched preset has only 32 distinct backgrounds despite
256 condition IDs. Use the independent reference preset for routine-bank
spatial diversity, and enlarge the hybrid pool when planning actual mapping
comparisons. Equal duration alone does not remove repetition/diversity effects.

## Controlled closure schedule

k3=k1+k2 exactly; phi3=phi1+phi2-Phi in a cosine convention, x right/y up.
For each fixed geometry, cross eight Phi values with the 8x8 grid of phi1 and
phi2 nuisance phases, then shuffle all 512 samples. Every single-carrier and
pairwise phase marginal is identical at every Phi over a complete block. Thus
any memoryless model driven by one or two isolated carriers has identical
condition means. Tests include arbitrary phase-pair distributions and nonlinear
model examples. Clipping and temporal-history effects still require controls.

Blocks continue across trials. Geometry, contrast or cadence changes start a
new block. At 60 updates/s, a block requires about 8.53 seconds of exposure.
Use histories to identify complete and equally exposed blocks. Pool signed
responses over nuisance phases at fixed geometry BEFORE computing harmonic
amplitude. Averaging amplitudes from fixed-phase eight-arm sweeps retains the
single-carrier artifact; randomizing order does not remove it.

## Replay

Dense history v2 columns:
[flipTime frameId layoutId condition0to7 PhiRad cycle designId]

PR.HybridDesign saves effective widths, contrasts, fraction, frequency, support,
geometry and bank settings. PR.HybridReferenceProvenance and PR.HybridPhaseBalance
accompany explicit layouts in PR.hNoise. The explicit bank is stored only on the
first saved trial (HybridBankIncluded=true); later trials refer to it via
HybridBankReference and a unique HybridBankId rather than copying hundreds of MB every trial. Keep that
first trial with any extracted trial subset. Changing live settings increments
designId and starts a fresh cycle. A frame ID alone is NOT a pixel identity.
Use session identity, HybridBankId, designId, frameId, and the saved effective design/layouts.

Fraction, compound width/mode, contrasts, coarse frequency and cadence can change
between trials. Background bank settings, seed, geometry, layout count and
independent/matched schedule require restart.

Triad history v2 columns:
[flipTime K fx(1:3) fy(1:3) phaseRad(1:3) amplitude(1:3) bankIndex(1:3)
blockId condition0to7 PhiRad phi1Bin phi2Bin sampleId]

Bank indices are zero because vectors are explicit. PR.TriadManifest saves
integer vectors and phase tuples. sampleId spans 1--512 within a block; blockId
is the stimulus object's layoutId counter. Do not combine incomplete blocks
as if they had exact balance.

## Validation and remaining work

Run addpath('tests'); test_hybrid_mapping for phase laws, translated closure,
exact triad marginals, nonlinear pair nulls, reference widths, inherited widths,
independent contrasts, aggregate counts and design IDs. test_hybrid_mapping_gpu
briefly opens a window to compare shader output with CPU replay. It skips sync
tests and cannot qualify recording timing.

On December 2, 2026, the revised code passed MATLAB numerical/lifecycle tests
and RTX 3050 Ti windowed readback: isolated Gabors, fixed-width hybrids,
inherited-width hybrids and triads all agreed within one 8-bit level. The test
used the verified Nov02 background contrast, widths and support, and checked
all 512 triad tuples across a trial boundary. Windowed PTB timing warnings and
three missed deadlines were observed; these checks establish image agreement
only, not recording timing or calibrated display contrast.

Before recording: verify full-resolution cadence and calibrated luminance, then
measure RF-pooled WPH, fine-only responses, clipping, skew and band energy across
layouts and gaze offsets. Equal-time RF yield needs neural/twin inputs and a
predefined mapping outcome. Neither phase histograms nor numerical tests establish
mapping yield or higher-order selectivity of rendered/clipped stimuli.
