# MarmoView session guide

## What happens when you run an experiment

1. **Start.** `MarmoV6.m` reads `RigSettings/MarmoViewRigSettings.m`, creates
   the input, output and feedback objects and identifies one active eye
   tracker. Entering a subject loads `<tracker>_<subject>_Calib.mat` from
   `SupportData/Calibrations`, then falls back to `<tracker>_Calib.mat` and
   finally the tracker's own `calibinit` routine.
2. **Initialize.** A settings function returns two structures. `S` contains
   session settings, including the protocol class, and `P` supplies trial
   parameters. A parameter called `P.holdDur` gets its GUI description from
   `S.holdDur`. The app resolves the selected settings and the background
   image preset before opening the display. It creates protocol objects,
   calls `generate_trialsList` and `initFunc`, then initializes FrameControl.
3. **Run.** The app checks the recording path before unpausing inputs.
   `next_trial` prepares parameters. `prep_run_trial` supplies plot information
   and time-sensitive states. During each frame the app samples inputs,
   calls `state_and_screen_update`, handles reward requests, flips the
   display and passes the flip timestamp to `continue_run_trial`.
4. **Finish a trial.** The app sends device end events, runs `end_run_trial`,
   plots the eye trace, and collects protocol-specific data from `end_plots`.
   It appends the trial before advancing the counter. Pause takes effect
   between trials. The input pause callback also runs if the loop errors.
5. **Finish a session.** Clear Settings, Close GUI and Reset GUI condense
   the active recording. Close and Reset also release devices. Check any
   cleanup warnings before starting another session.

## Recording format and recovery

The initial name is `Output/<protocol>_<subject>_<ddMMyy>_<suffix>.mat`.
The suffix starts at 00 and skips names with either a raw or condensed
file. The raw file contains `S` and individual variables `D1`, `D2`, etc.
The companion file ending in `z.mat` contains `S`, a column cell array
`D`, and the protocol source bytes in `PR_mfile`. In an interrupted or
partial file, gaps in the trial numbers remain empty cells. Unrelated
metadata stays in the raw file.

Each trial stores parameters in `D{k}.P`, protocol history in `D{k}.PR`
and the eye trace in `D{k}.eyeData`. FrameControl records the following
columns. Older data may lack the tenth column.

| Columns | Contents |
|---|---|
| 1–4 | Sample time, raw x and y, pupil |
| 5 | State when eye position was sampled |
| 6–9 | VBL time, stimulus onset, flip timestamp, missed deadline |
| 10 | State after the protocol updated the display |

If export fails, keep the raw file. Inspect it with `whos('-file',raw)`.
To rebuild the export from MATLAB, use the matching protocol source from
the recording revision. The example below assumes a forage session.

```matlab
raw = fullfile(pwd,'Output','ForageProceduralNoise_subject_010126_00.mat');
source = which('protocols.PR_ForageProceduralNoise');
out = marmoview.condenseRecording(raw,source);
whos('-file',out)
```

This replaces the corresponding condensed export after the temporary save
finishes. It leaves the raw recording unchanged. Condensation loads the
trials into memory. Allow enough memory and disk space for the export.
If the app reports a recording conflict, check the original session first.
Clear and initialize again for a fresh automatically numbered recording.

## Checks before rig use

From the project root, run these checks in MATLAB with Psychtoolbox on
the path. They do not open a stimulus window.

```matlab
addpath('tests','tests/color','tests/hyperplaid','Settings','RigSettings','SupportFunctions','Analysis')
test_marmoview_core
test_eyeData_column_compatibility
test_canonicalizeFourierComponent
test_hybrid_mapping
test_color_gaborium
test_fullscreen_color_gratings
```

On the intended rig, run a short test session. Pause, resume, clear, and
compare trial numbers in the two MAT files. Confirm eye calibration,
device event timing, reward operation and display cadence before recording.
If the display stays open after an error, use `sca` in MATLAB to close
Psychtoolbox windows.
