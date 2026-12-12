function [S,P] = Forage_HartleyClosureTriad
% Separate closure experiment; 90-degree opening is an exploratory default.
[S,P] = Forage_Hartleyplaid_Dense();
P.noisetype = 17;
S.protocolTitle = 'Forage Hartley closure triad';
S.bgColour = 127.5; % Ordinary PTB units outside the raw OpenGL renderer.
S.HartleyStim = false;
P.bkgd = 127.5;
P.hp_K = 3;
P.noiseContrast = 0.10;
S.noiseContrast = 'Michelson contrast per carrier (0-1):';
P.noiseFrameRate = 60;
P.triadCoarseSF = 0.75;
S.triadCoarseSF = 'First two carriers nominal frequency (cpd):';
P.triadOpeningDeg = 90;
S.triadOpeningDeg = 'Angle between first two wavevectors (deg):';
P.triadOrientationDeg = 0;
S.triadOrientationDeg = 'Fixed triad bisector orientation (deg):';
end
