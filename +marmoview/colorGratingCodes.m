function [codes,realized] = colorGratingCodes(c,rgb)
% Invert measured transfer curves at each pixel before 8-bit quantization.
assert(all(isfinite(rgb(:)) & rgb(:)>=0 & rgb(:)<=1),'Out of gamut.');
codes = zeros(size(rgb),'uint8');
realized = zeros(size(rgb));
for k=1:3
    x = c.GammaDeviceInput{k};
    y = c.GammaLinearOutput{k};
    [levels,j] = unique(y);
    drive = interp1(levels,x(j),rgb(:,k),'linear','extrap');
    codes(:,k) = uint8(255*drive);
    if nargout>1
        realized(:,k) = interp1(x,y,double(codes(:,k))/255,'linear','extrap');
    end
end
end
