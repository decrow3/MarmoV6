function [S,P] = Forage_ColorGaborium(observer)
% Color noise pilot. Choose a known trichromat, all three, or human.
if nargin<1, observer='all'; end
assert(~strcmpi(observer,'sweep'),'Choose an LMS model for color Gaborium.');
[S,P] = Forage_FullscreenColorGratings(observer);
S.protocolTitle = ['Color Gaborium ' S.colorGratingObserver];
if S.colorGratingCalibration.IsDummyCalibration, S.protocolTitle='PROXY color Gaborium'; end
P.noisetype = 19;
P.trialdur = 10;
P.numGabors = 1800;
S.numGabors = 'Gabors per update:';
P.colorNoiseMode = 1;
S.colorNoiseMode = '1 single axis, 2 RGB Gaussian, 3 LMS signs:';
P.colorNoiseGain = .4;
S.colorNoiseGain = 'Fraction of axis excursion (RGB mode in SD):';
P.noiseFrameRate = 60;
S.noiseFrameRate = 'Independent fields per second:';
P.colorNoiseSeed = 20261212;
S.colorNoiseSeed = 'Layout seed (plus sequential field ID):';
end
