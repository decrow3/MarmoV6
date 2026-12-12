function [im,limited,linear] = colorGaborReplay(f,c,rect)
% PTB rectangle, zero-based pixel coordinates. Accumulate before gamma.
w = rect(3)-rect(1); h = rect(4)-rect(2);
field = zeros(h,w,3);
for j=1:size(f.xy,2)
    p = f.pars(:,j);
    x = f.xy(1,j)-rect(1); y = f.xy(2,j)-rect(2);
    ix = max(0,x-p(8)):min(w-1,x+p(8)-1);
    iy = max(0,y-p(8)):min(h-1,y+p(8)-1);
    if isempty(ix) || isempty(iy), continue; end
    dx = ix-x; dy = iy'-y;
    v = exp(p(4)*(dx.^2+dy.^2)).*cos(p(1)*dx+p(2)*dy+p(3));
    field(iy+1,ix+1,:) = field(iy+1,ix+1,:)+v.*reshape(p(5:7),1,1,3);
end
v = reshape(field,[],3);
b = c.BackgroundLinearRGB(:)';
ratio = max(max(v./(1-b),-v./b),[],2);
limited = reshape(ratio>1,h,w);
linear = min(1,max(0,b+v./max(1,ratio)));
im = reshape(marmoview.colorGratingCodes(c,linear),h,w,3);
linear = reshape(linear,h,w,3);
end
