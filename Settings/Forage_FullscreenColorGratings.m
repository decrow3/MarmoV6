function [S,P] = Forage_FullscreenColorGratings(observer)
% Pilot only. See Documentation/FULLSCREEN_COLOR_GRATINGS.md.
if nargin<1, observer='sweep'; end
[S,P] = Forage11_DriftingGratings();
S.MarmoViewVersion = '6';
S.HartleyStim = false;
names = {'numDir','GratSFmin','GratNumOct','GratSpeed','GratCtrX', ...
    'GratCtrY','GratDiameter','GratDurOn','GratDurOff','GratISIjit','GratCon','RandPhase'};
P = rmfield(P,names);
S = rmfield(S,intersect(fieldnames(S),[names {'GratCtX'}]));
root = fileparts(fileparts(mfilename('fullpath')));
assert(~isempty(strtrim(S.monitor)),'A rig monitor identifier is required.');
if strcmpi(observer,'human')
    assert(isfield(S,'humanConeCalibrationFile') && ~isempty(S.humanConeCalibrationFile), ...
        'Set S.humanConeCalibrationFile for the human observer.');
    allowProxy = isfield(S,'allowDummyHumanConeCalibration') && S.allowDummyHumanConeCalibration;
    c = marmoview.loadHumanConeCalibration(S.humanConeCalibrationFile,struct('AllowDummy',allowProxy));
    if c.IsDummyCalibration
        warning('ColorGratings:Proxy','Human proxy for preview only. Cone isolation is unverified.');
    else
        assert(isfield(c,'MonitorIdentifier') && strcmpi(strtrim(c.MonitorIdentifier),strtrim(S.monitor)), ...
            'Human calibration does not match the rig monitor.');
    end
else
    file = fullfile(root,'SupportData','ConeCalibration','MarmosetCandidateCones', ...
        'ConeMath2026_runtime.mat');
    if isfield(S,'marmosetCandidateCalibrationFile') && ~isempty(S.marmosetCandidateCalibrationFile)
        file = S.marmosetCandidateCalibrationFile;
    end
    c = marmoview.loadCandidateConeCalibration(file,struct( ...
        'ExpectedMonitorIdentifier',S.monitor,'RequireModel',true,'MaximumCalibrationAgeDays',365));
end
S.colorGratingObserver = observer;
design = stimuli.fullscreen_color_grating([],S,c);
bank = design.bank;
S.colorGratingObserver = bank.Observer;
S.protocolTitle = ['Pilot gratings ' bank.Observer];
if bank.IsProxy, S.protocolTitle = 'PROXY human gratings'; end
S.colorGratingCalibration = c;
S.gammaApplication = 'software-encoded';
S.bgColour = bank.BackgroundRGB255;
P.bkgd = round(mean(S.bgColour));
P.noisetype = 18;
P.CycleBackImage = 0;
P.probFace = 0;
P.trialdur = 3.25;
P.iti = .5;
S.finish = 3*design.conditionCount();
end
