function f = colorGaborField(cfg,bank,id,axisIndex)
% One independent layout per update. The tuple (cfg,bank,id,axisIndex)
% suffices for random-access replay, including an interrupted trial.
stream = RandStream('mt19937ar','Seed',mod(cfg.seed+id-1,2^32));
n = cfg.count;
ppd = cfg.ppd;
r = rand(stream,6,n);
xy = round(cfg.center(:)+(r(1:2,:)-.5)*cfg.widthDeg*ppd);
theta = 2*pi*r(3,:);
freq = cfg.minSF+r(4,:)*(cfg.maxSF-cfg.minSF);
sigma = (cfg.sigmaDeg(1)+diff(cfg.sigmaDeg)*r(5,:))*ppd;
phase = 2*pi*r(6,:);
switch cfg.mode
    case 1 % Same cone direction across a trial, independent binary signs.
        signs = 2*(rand(stream,1,n)>.5)-1;
        delta = bank.Delta(axisIndex,:)'*signs;
    case 2 % Independent draws in linear primary space.
        b = bank.Background(:);
        delta = min(b,1-b).*randn(stream,3,n);
    case 3 % Independent signed L, M, S drives within a model.
        D = bank.Delta(axisIndex+(0:2),:);
        b = bank.Background;
        scale = max(sum(abs(D),1)./min(b,1-b));
        delta = D'*(2*(rand(stream,3,n)>.5)-1)/scale;
    otherwise
        error('Unknown color noise mode.');
end
f.xy = xy;
f.pars = [2*pi/ppd*freq.*cos(theta); 2*pi/ppd*freq.*sin(theta); ...
    phase; -.5./sigma.^2; cfg.gain*delta; repmat(cfg.half,1,n)];
end
