function c = closureTriadParameters(Wdeg,Hdeg,frequency,openingDeg,orientation,phases,phi,contrast)
% Snap the first two vectors, then add exactly (never independently snap k3).
validateattributes(openingDeg,{'numeric'},{'scalar','>',0,'<',180});
validateattributes(frequency,{'numeric'},{'scalar','positive','finite'});
validateattributes(contrast,{'numeric'},{'scalar','>=',0,'<=',1,'finite'});
validateattributes(phases,{'numeric'},{'vector','numel',2,'finite'});
angles = orientation+deg2rad([-openingDeg/2 openingDeg/2]);
kx = round(frequency*cos(angles)*Wdeg);
ky = round(frequency*sin(angles)*Hdeg);
kx(3) = sum(kx); ky(3) = sum(ky);
assert(all(hypot(kx,ky)>0) && kx(1)*ky(2)~=kx(2)*ky(1), ...
    'Triad collapsed on this lattice; increase frequency or field size.');
c.kx = kx; c.ky = ky;
c.fx = kx/Wdeg; c.fy = ky/Hdeg;
c.sf = hypot(c.fx,c.fy);
c.ori = rad2deg(atan2(c.fy,c.fx));
c.phase = mod([phases(:).' sum(phases)-phi],2*pi);
c.amp = ones(1,3)*contrast/2; % Michelson carrier contrast on gray 0.5
c.idx = zeros(1,3); % Explicit vectors, not indices into the parent bank.
end
