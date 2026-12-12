function layout = hybridGaborLayout(stream, n, position, width, ppd, minSF, sfRange, scaleRange, widthMode, sigmaRange, phaseStart)
% Standard densegabornoise distributions, with full-circle cosine phases.
if nargin<9, widthMode='inverse_frequency'; end
if nargin<10, sigmaRange=[.05 .175]; end
if nargin<11, phaseStart=randi(stream,16)-1; end
validateattributes(n, {'numeric'}, {'scalar','integer','positive'});
validateattributes(minSF, {'numeric'}, {'scalar','positive','finite'});
r = rand(stream,6,n);
layout.x = position(1) + (r(5,:)-0.5)*width;
layout.y = position(2) + (r(6,:)-0.5)*width;
% Signed wavevector angle in screen coordinates: x right, y down.
layout.theta = 2*pi*r(1,:);
layout.alpha = 2*pi*r(2,:);
layout.frequency = minSF + r(3,:)*sfRange;
switch widthMode
    case 'inverse_frequency'
        sizeDeg = 1.5./layout.frequency + (r(4,:)-0.5)*0.25*scaleRange;
        layout.sigma = (2*sizeDeg*ppd+1)/4/ppd;
    case 'uniform_sigma'
        validateattributes(sigmaRange,{'numeric'},{'vector','numel',2,'positive','finite','nondecreasing'});
        layout.sigma = sigmaRange(1)+r(4,:)*diff(sigmaRange);
    otherwise
        error('Unknown background width mode: %s',widthMode);
end
layout.widthMode = widthMode;
assert(all(layout.sigma>0), 'Background Gaussian widths must be positive.');
layout.replacementOrder = randperm(stream,n);
% Balanced 16-phase draws in replacement order; every prefix differs by
% at most one count. Rotate the remainder across independent layouts.
j = mod((0:n-1)+phaseStart,16);
layout.phaseStart = phaseStart;
layout.compoundAlpha = zeros(1,n);
layout.compoundAlpha(layout.replacementOrder) = 2*pi*j/16;
end
