function [values,file] = loadEyeCalibration(folder,tracker,subject)
% Prefer the subject calibration, then the tracker default. Empty values
% tell the caller to use the tracker's own initialization routine.
values = [];
file = '';
names = {[tracker '_' subject '_Calib.mat'],[tracker '_Calib.mat']};
for i=1:numel(names)
    path = fullfile(folder,names{i});
    if ~isfile(path), continue; end
    values = load(path,'c','dx','dy');
    if ~all(isfield(values,{'c','dx','dy'}))
        error('MarmoV6:InvalidCalibration','Missing c, dx or dy in %s.',path);
    end
    file = names{i};
    return
end
end
