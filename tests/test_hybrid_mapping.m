function test_hybrid_mapping
% Pure numerical tests: no display, PTB, eye tracker or Arduino required.
stream = RandStream('mt19937ar','Seed',20261202);
L = stimuli.hybridGaborLayout(stream,1800,[800 600],1600,40,.5,15.5,.25);
L2 = stimuli.hybridGaborLayout(RandStream('mt19937ar','Seed',20261202), ...
    1800,[800 600],1600,40,.5,15.5,.25);
assert(isequal(L,L2),'Layout is not reproducible.');
for fraction=[0 .025 .05 .1]
    previous = [];
    for m=0:7
        c = stimuli.hybridGaborParameters(L,fraction,2/3,.75,.1,m*pi/4,40);
        idx = c.compoundSlots;
        assert(numel(idx)==round(1800*fraction));
        assert(numel(c.x)==1800+numel(idx));
        assert(all(c.frequency(1801:end)==2*c.frequency(idx)));
        residual = angle(exp(1i*(c.phase(1801:end)-2*c.phase(idx)+m*pi/4)));
        assert(all(abs(residual)<1e-12),'Wrong octave phase relation.');
        % Verify the actual installed PTB sine-phase conversion algebra.
        u = .137;
        shader = sin(2*pi*c.frequency*u+deg2rad(c.mypars(1,:)));
        reference = cos(2*pi*c.frequency*u+c.phase);
        assert(max(abs(shader-reference))<1e-12);
        if ~isempty(previous)
            assert(isequal(previous.mypars(:,1:1800),c.mypars(:,1:1800)));
        end
        previous = c;
        counts = histcounts(mod(round(L.compoundAlpha(idx)*8/pi),16),-.5:1:15.5);
        assert(max(counts)-min(counts)<=1);
    end
end
% Non-compound slots must exactly match the balanced reference.
b = stimuli.hybridGaborParameters(L,0,2/3,.75,.1,0,40);
h = stimuli.hybridGaborParameters(L,.1,2/3,.75,.1,0,40);
unchanged = setdiff(1:1800,h.compoundSlots);
assert(isequal(b.mypars(:,unchanged),h.mypars(:,unchanged)));
for ori=linspace(0,2*pi,37)
    for m=0:7
        phi=m*pi/4;
        c=stimuli.closureTriadParameters(40,22.5,.75,90,ori,[.2 1.7],phi,.1);
        assert(c.kx(3)==sum(c.kx(1:2)) && c.ky(3)==sum(c.ky(1:2)));
        translated=c.phase+2*pi*(c.fx*.163+c.fy*(-.089));
        assert(abs(angle(exp(1i*(translated(1)+translated(2)-translated(3)-phi))))<1e-12);
        assert(all(c.amp==.05));
    end
end
fprintf('Hybrid mapping numerical tests passed (1800 slots, all eight phases, triad closure).\n');
% Exercise acquisition cadence and bank identity without opening a display.
o = stimuli.densegabor_hybrid([], 'pixPerDeg',40,'numGabors',1800, ...
    'minSF',.5,'contrast',.1,'updateEveryNFrames',3);
o.layouts={L}; o.numLayouts=1; o.presentationOrder=[4 1 8 2 6 3 7 5];
o.cycle=1; o.texWidth=121; % beforeTrial needs no texture resize
o.beforeTrial();
ids=zeros(1,24);
for j=1:24
    o.afterFrame();
    row=o.currentLogRowNumeric(j);
    assert(numel(row)==7);
    ids(j)=row(2);
end
assert(isequal(ids,repelem(o.presentationOrder,3)),'Wrong hold cadence.');
o.beforeTrial(); o.afterFrame();
assert(o.cycle==2,'Bank cycle did not advance across trial boundary.');
assert(isequal(size(o.getImage([790 590 810 610],2)),[10 10]));
fprintf('Hybrid stimulus lifecycle and CPU replay tests passed.\n');
% Controlled triad: every possible pair of carrier phases has exactly the
% same distribution at every closure condition, even for nonlinear models.
schedule=stimuli.closureTriadSchedule(RandStream('mt19937ar','Seed',13));
assert(size(unique(schedule,'rows'),1)==512);
phaseBins=[schedule(:,2:3) mod(schedule(:,2)+schedule(:,3)-schedule(:,1),8)];
pairs=nchoosek(1:3,2);
for k=1:3
    reference=sortrows(phaseBins(schedule(:,1)==0,pairs(k,:)));
    for m=1:7
        assert(isequal(reference,sortrows(phaseBins(schedule(:,1)==m,pairs(k,:)))));
    end
end
means=zeros(8,4);
for m=0:7
    p=phaseBins(schedule(:,1)==m,:)*pi/4;
    means(m+1,:)=[mean(cos(p(:,3))) mean(max(0,cos(p(:,1))+.37*sin(p(:,3))).^2) ...
        mean(exp(.4*cos(p(:,1))-.7*sin(p(:,2)))) mean((cos(p(:,2))-.3*cos(p(:,3))).^4)];
end
assert(max(max(abs(means-means(1,:))))<1e-12);
fprintf('Triad 512-sample single/pairwise marginal and nonlinear null tests passed.\n');
% Reference widths, inherited widths, contrast independence and finite counts.
reference=stimuli.nov02GaborReference;
layouts=cell(1,32);
for j=1:32
    layouts{j}=stimuli.hybridGaborLayout(stream,1800,[800 600],1600,40,.5,15.5,.25, ...
        'uniform_sigma',reference.sigmaRangeDeg,mod(j-1,16));
end
assert(all(layouts{1}.sigma>=reference.sigmaRangeDeg(1) & layouts{1}.sigma<=reference.sigmaRangeDeg(2)));
for fraction=[.025 .05 .1]
    audit=stimuli.hybridGaborBalance(layouts,fraction);
    assert(audit.exactGlobalPhaseCounts);
    assert(max(abs(audit.finePhaseOnlyMean(:)))<1e-12);
end
a=stimuli.hybridGaborParameters(layouts{1},.05,2/3,.75,2,0,40,.1,'inherit');
b=stimuli.hybridGaborParameters(layouts{1},.05,2/3,.75,2,0,40,.2,'inherit');
idx=a.compoundSlots; bg=setdiff(1:1800,idx);
assert(isequal(a.sigma(idx),layouts{1}.sigma(idx)));
assert(isequal(a.sigma(1801:end),a.sigma(idx)));
assert(isequal(a.mypars(:,bg),b.mypars(:,bg)));
assert(all(a.contrast(bg)==2) && all(a.contrast([idx 1801:end])==.1));
previousDesign=o.designId; o.compoundContrast=.2; o.beforeTrial();
assert(o.designId==previousDesign+1 && o.cursor==0);
o.matchedConditions=false; o.replacementFraction=0; o.beforeTrial();
o.afterFrame(); assert(o.current.condition==0 && numel(o.presentationOrder)==1);
fprintf('Reference width, independent contrast, bank balance and design-ID tests passed.\n');
end
