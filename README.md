# MarmoView

MarmoView runs visual and behavioral experiments in MATLAB with Psychtoolbox.
The [Marmolab](https://marmolab.bcs.rochester.edu/people.html) team at the
University of Rochester developed the system. The Huk lab and Jake Yates
have extended it for additional protocols and rigs.

## Start a session

1. Install Psychtoolbox for MATLAB and open MATLAB in the repository root.
2. Check the active rig in [MarmoViewRigSettings.m](RigSettings/MarmoViewRigSettings.m).
   The `laptop` profile uses a mouse for gaze, dummy feedback and a windowed
   display. Confirm the profile before starting the app, which creates its
   device objects at startup.
3. Run the following in MATLAB.

   ```matlab
   addpath(genpath(pwd))
   which MarmoV6
   which MarmoViewRigSettings
   MarmoV6
   ```

4. Enter a subject name, press Enter, then browse for a settings function
   such as [Forage11_DriftingGratings](Settings/Forage11_DriftingGratings.m).
   Click **Initialize**, review the parameters and output filename, then
   run a short trial. **Pause** takes effect between trials.
5. Use **Clear Settings** to finish the recording or **Close GUI** to exit.
   Keep the raw MAT file until you have checked the condensed export.

## Where to make a change

| Change | Start here |
|---|---|
| Monitor, viewing geometry, tracker, reward or synchronization hardware | [RigSettings](RigSettings/) and the matching device class in [+marmoview](+marmoview/) |
| Trial defaults and parameter labels | [Settings](Settings/) |
| Task states, reward decisions and protocol-specific history | [+protocols](+protocols/) |
| Draw or replay a stimulus | [+stimuli](+stimuli/) |
| Eye samples, frame flips and timestamps | [FrameControl](+marmoview/FrameControl.m) |
| Session controls and trial orchestration | [MarmoV6.m](MarmoV6.m) |
| Offline analysis | [Analysis](Analysis/) |

The [session guide](Documentation/SESSION_GUIDE.md) covers the trial loop,
file format, recovery and regression tests. For specific experiments see
[hybrid Gabor and closure triads](Documentation/HYBRID_MAPPING.md),
[fullscreen color gratings](Documentation/FULLSCREEN_COLOR_GRATINGS.md)
and [color Gaborium](Documentation/COLOR_GABORIUM.md).

## Acknowledgements

MarmoView builds on the synchronization design of
[PLDAPS](https://www.frontiersin.org/articles/10.3389/fninf.2012.00001/full).
Contributors include Jacob Yates, Sean Cloherty, Sam Nummela and Jude Mitchell.
