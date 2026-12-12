function report = test_hybrid_mapping_gpu
% Brief windowed GPU/CPU readback check, without recording hardware or gamma.
% This is not a full-resolution timing qualification for the experimental rig.
InitializeMatlabOpenGL;
PsychDefaultSetup(0);
oldSkip = Screen('Preference','SkipSyncTests',1);
restoreSkip = onCleanup(@() Screen('Preference','SkipSyncTests',oldSkip));
cleanup = onCleanup(@() Screen('CloseAll'));
PsychImaging('PrepareConfiguration');
PsychImaging('AddTask','General','FloatingPoint32BitIfPossible');
win = PsychImaging('OpenWindow',0,127.5,[20 20 340 340]);
rect = [0 0 320 320];
single = stimuli.densegabor_hybrid(win,'pixPerDeg',16,'numGabors',1, ...
    'position',[160 160],'radius',640,'minSF',.5,'sfRange',4,'contrast',.5);
single.numLayouts=1; single.replacementFraction=0; single.updateTextures();
single.layouts{1}.x=160; single.layouts{1}.y=160;
single.layouts{1}.theta=.63; single.layouts{1}.frequency=2;
single.layouts{1}.sigma=.6; single.layouts{1}.alpha=.3;
single.beforeTrial(); single.afterFrame();
Screen('FillRect',win,127.5); single.beforeFrame(); Screen('Flip',win);
gpuSingle=mean(Screen('GetImage',win,rect,[],1),3);
cpuSingle=double(single.getImage(rect))/255;
report.isolatedGaborMaxError=max(abs(gpuSingle(:)-cpuSingle(:)));
single.CloseUp();
reference=stimuli.nov02GaborReference;
g = stimuli.densegabor_hybrid(win,'pixPerDeg',reference.pixPerDeg,'numGabors',1800, ...
    'position',[160 160],'radius',40*reference.pixPerDeg,'minSF',.5,'sfRange',15.5, ...
    'contrast',reference.backgroundShaderContrast,'scaleRange',.25);
g.backgroundWidthMode='uniform_sigma';
g.backgroundSigmaRange=reference.sigmaRangeDeg;
g.backgroundSupportDeg=reference.supportHalfWidthDeg;
g.backgroundLuminance=reference.backgroundLevel/255;
g.numLayouts = 1;
g.updateTextures(); g.beforeTrial();
report.gaborMaxError = zeros(1,8);
for m=1:8
    g.afterFrame();
    Screen('FillRect',win,reference.backgroundLevel);
    g.beforeFrame();
    Screen('Flip',win);
    gpu = mean(Screen('GetImage',win,rect,[],1),3);
    cpu = double(g.getImage(rect))/255;
    report.gaborMaxError(m)=max(abs(min(max(gpu(:),0),1)-cpu(:)));
end
g.compoundWidthMode='inherit'; g.beforeTrial();
report.inheritedGaborMaxError=zeros(1,8);
for m=1:8
    g.afterFrame(); Screen('FillRect',win,reference.backgroundLevel);
    g.beforeFrame(); Screen('Flip',win);
    gpu=mean(Screen('GetImage',win,rect,[],1),3);
    cpu=double(g.getImage(rect))/255;
    report.inheritedGaborMaxError(m)=max(abs(min(max(gpu(:),0),1)-cpu(:)));
end
g.CloseUp();
t = stimuli.hartley_closure_triad(win,'screenRect',rect,'pixPerDeg',16, ...
    'K',3,'contrast',.1,'maxSF',4,'ns',6);
t.beforeTrial();
tuples=zeros(512,3); vectors=zeros(512,6);
for j=1:512
    if j==257, t.beforeTrial(); end % Continue across trial boundaries.
    t.afterFrame();
    tuples(j,:)=[t.current.condition t.current.nuisanceBins];
    vectors(j,:)=[t.current.kx t.current.ky];
end
assert(size(unique(tuples,'rows'),1)==512);
assert(all(all(vectors==vectors(1,:))));
assert(t.layoutId==1,'Trial boundary interrupted the factorial block.');
report.triadMaxError = zeros(1,8);
for m=1:8
    t.phaseCursor=find(t.phaseOrder(:,1)==m-1,1)-1;
    t.afterFrame(); t.beforeFrame();
    Screen('Flip',win);
    gpu = mean(Screen('GetImage',win,rect,[],1),3);
    cpu = double(t.getImage(rect))/255;
    report.triadMaxError(m)=max(abs(gpu(:)-cpu(:)));
    assert(numel(t.currentLogRowNumeric(NaN))==23);
    assert(Screen('ColorRange',win)==255,'Triad leaked normalized color range.');
end
t.CloseUp();
disp(report);
% Readback is single precision, so allow its rounding at the 2-level bound.
tolerance=2/255+1e-6;
assert(report.isolatedGaborMaxError<=tolerance,'Isolated Gabor GPU/CPU mismatch.');
assert(max(report.gaborMaxError)<=tolerance,'Dense GPU/CPU mismatch.');
assert(max(report.inheritedGaborMaxError)<=tolerance,'Inherited-width GPU/CPU mismatch.');
assert(max(report.triadMaxError)<=tolerance,'Triad GPU/CPU mismatch.');
fprintf('Hybrid mapping GPU readback checks passed.\n');
end
