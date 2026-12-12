function frame = hybridGaborParameters(layout, fraction, sigma, frequency, contrast, phi, ppd, compoundContrast, widthMode)
% Expand patch slots into one/two carriers for the existing PTB Gabor shader.
if nargin<8, compoundContrast=contrast; end
if nargin<9, widthMode='fixed'; end
validateattributes(fraction, {'numeric'}, {'scalar','>=',0,'<=',1,'finite'});
validateattributes(sigma, {'numeric'}, {'scalar','positive','finite'});
validateattributes(frequency, {'numeric'}, {'scalar','positive','finite'});
% The historical Nov02 shader parameter was 2.0; clipping is a measured
% property of the summed image, not a reason to silently cap this setting.
validateattributes(contrast, {'numeric'}, {'scalar','>=',0,'finite'});
validateattributes(compoundContrast, {'numeric'}, {'scalar','>=',0,'finite'});
n = numel(layout.x);
selected = layout.replacementOrder(1:round(n*fraction));
frame.x = [layout.x layout.x(selected)];
frame.y = [layout.y layout.y(selected)];
frame.theta = [layout.theta layout.theta(selected)];
f = layout.frequency; f(selected) = frequency;
s = layout.sigma;
switch widthMode
    case 'fixed'
        s(selected) = sigma;
    case 'inherit'
        % Both carriers retain the replaced slot's exact Gaussian width.
    otherwise
        error('Unknown compound width mode: %s',widthMode);
end
a = layout.alpha; a(selected) = layout.compoundAlpha(selected);
frame.frequency = [f 2*f(selected)];
frame.sigma = [s s(selected)];
frame.phase = mod([a 2*a(selected)-phi],2*pi);
frame.patchId = [1:n selected];
frame.compoundSlots = selected;
frame.contrast = contrast*ones(size(frame.x));
frame.contrast([selected n+(1:numel(selected))]) = compoundContrast;
frame.mypars = zeros(8,numel(frame.x));
% PTB uses sin(k.x + shaderPhase): cos reference requires +90 degrees.
frame.mypars(1,:) = rad2deg(frame.phase)+90;
frame.mypars(2,:) = frame.frequency/ppd;
frame.mypars(3,:) = frame.sigma*ppd;
frame.mypars(4,:) = frame.contrast;
frame.mypars(5,:) = 1;
end
