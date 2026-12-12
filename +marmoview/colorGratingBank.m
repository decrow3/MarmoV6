function bank = colorGratingBank(c,observer)
% Red fraction is the fraction of absolute R+G luminance modulation.
% Use a loaded candidate calibration or a human calibration for 'human'.
if nargin<2, observer='sweep'; end
observer = validatestringExact(observer);
assert(c.BitDepth==8 && strcmpi(c.GammaApplication,'software-encoded'), ...
    'Color gratings require an 8-bit software-encoded calibration.');
b = c.BackgroundLinearRGB(:)';
if ~strcmp(observer,'sweep')
    [bank,A] = coneAxes(c,b,observer);
else
y = c.PhotopicLuminanceCdM2PerLinearRGB;
assert(all(isfinite(y) & y>0),'Absolute primary luminances are required.');
M = c.CandidateRGBToCones;
s = M(1:3,1:2)./y(1:2);
nulls = s(:,2)./sum(s,2);
assert(all(nulls>0 & nulls<1),'Invalid pigment balance.');
f = unique([.25 .35 .45 .50 .55 .65 .75 nulls']);
% Keep the total absolute photopic excursion fixed across the sweep.
directions = [f' f'-1 zeros(numel(f),1); .5 .5 0]./y;
directions(end+1,:) = b/(b*y');
amplitude = .8*min(min(b,1-b)./max(abs(directions),[],1));
delta = amplitude*directions;
bank.Labels = [repmat({'R-G'},1,numel(f)) {'R+G','achromatic'}];
bank.RedFraction = [f .5 NaN];
bank.PredictedNullFractions = nulls';
bank.PeaksNm = c.CandidateConePeaksNm;
bank.Delta = delta;
bank.BackgroundCdM2 = b*y';
bank.Checksum = c.CalibrationChecksum;
A = [M; c.RodRGBToExcitation(:)'; y];
end
bank.Observer = observer;
bank.Background = b;
bank.Monitor = c.MonitorIdentifier;
bank.IsProxy = c.IsDummyCalibration;
delta = bank.Delta;
% Signed contrasts at cosine maximum, including quantization leakage.
bank.TargetContrast = (delta*A')./(b*A');
t = (0:1023)'*(2*pi/1024);
for i=1:size(delta,1)
    [~,linear] = marmoview.colorGratingCodes(c,b+cos(t)*delta(i,:));
    excitation = linear*A';
    bank.RealizedF1(i,:) = (2/numel(t)*cos(t)'*excitation)./mean(excitation,1);
    bank.MeanShift(i,:) = mean(excitation,1)./(b*A')-1;
end
bank.BackgroundRGB255 = double(marmoview.colorGratingCodes(c,b));
end

function name = validatestringExact(value)
names = {'sweep','all','T_556_563','T_543_556','T_543_563','human'};
assert(ischar(value) || (isstring(value) && isscalar(value)),'Expected one observer name.');
match = strcmpi(value,names);
assert(nnz(match)==1,'Unknown observer. Use sweep, all, T_556_563, T_543_556, T_543_563 or human.');
name = names{match};
end

function [bank,A] = coneAxes(c,b,observer)
% Each row defines a direction in relative [L M S] cone contrast.
axes = [eye(3); 1 1 0; 1 -1 0; -1 -1 1; 1 1 1];
labels = {'L','M','S','L+M','L-M','S-(L+M)','achromatic'};
if strcmp(observer,'human')
    models = {'human'};
    rows = [1 2 3];
    M = c.RGBToCones;
    A = [M; c.PhotopicLuminanceRGB(:)'];
    bank.PeaksNm = c.ConePeaks(:)';
    bank.Checksum = '';
    if isfield(c,'CalibrationChecksumSHA256'), bank.Checksum=c.CalibrationChecksumSHA256; end
    bank.Source = c.Source;
else
    models = {'T_556_563','T_543_556','T_543_563'};
    rows = [1 2 4; 2 3 4; 1 3 4]; % candidate order 563,556,543,423
    if ~strcmp(observer,'all')
        keep = strcmp(models,observer);
        rows = rows(keep,:);
        models = models(keep);
    end
    M = c.CandidateRGBToCones;
    y = c.PhotopicLuminanceCdM2PerLinearRGB;
    assert(all(isfinite(y) & y>0),'Absolute primary luminances are required.');
    A = [M; c.RodRGBToExcitation(:)'; y];
    bank.PeaksNm = c.CandidateConePeaksNm(:)';
    bank.Checksum = c.CalibrationChecksum;
    bank.BackgroundCdM2 = b*y';
end
n = size(axes,1);
bank.Labels = repmat(labels,1,numel(models));
bank.Model = repelem(models,n);
bank.LMSRows = repelem(rows,n,1);
bank.Delta = zeros(numel(bank.Labels),3);
for j=1:numel(models)
    T = M(rows(j,:),:);
    assert(rcond(T)>1e-10 && all(T*b'>0),'Invalid LMS calibration.');
    D = (T\((T*b').*axes'))';
    % Scale each axis independently to 80 percent of its symmetric gamut.
    scale = .8./max(abs(D)./min(b,1-b),[],2);
    bank.Delta((j-1)*n+(1:n),:) = D.*scale;
end
end
