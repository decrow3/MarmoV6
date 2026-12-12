function test_color_gaborium(gpu)
if nargin<1, gpu=false; end
c = marmoview.loadCandidateConeCalibration(make_synthetic_marmoset_calibration(8), ...
    struct('AllowDummy',true,'RequireModel',true));
S = struct('colorGratingObserver','all','colorGratingCalibration',c, ...
    'pixPerDeg',16,'centerPix',[160 160],'frameRate',120,'screenRect',[0 0 320 320]);
P = struct('numGabors',1800,'colorNoiseMode',1,'colorNoiseGain',.4, ...
    'noiseFrameRate',60,'colorNoiseSeed',20261212);
o = stimuli.densegabor_color([],S);
for mode=1:3
    P.colorNoiseMode = mode;
    n = [21 1 3];
    ids = zeros(1,n(mode));
    for i=1:n(mode)
        o.beforeTrial(P); o.afterFrame();
        ids(i) = o.axisIndex;
        f = o.current;
        row = o.currentLogRowNumeric(0);
        assert(isequal(f,stimuli.colorGaborField(o.cfg,o.bank,row(2),row(5))));
        assert(row(6)==0);
        o.afterFrame(); assert(isequal(f,o.current));
        o.afterFrame(); assert(~isequal(f,o.current));
        if mode==1
            d = o.bank.Delta(ids(i),:)';
            assert(max(abs(abs(f.pars(5:7,:))-.4*abs(d)),[],'all')<1e-12);
        end
    end
    assert(numel(unique(ids))==n(mode));
    [im,limited] = stimuli.colorGaborReplay(o.current,c,S.screenRect);
    assert(isa(im,'uint8') && std(double(im(:)))>1);
    fprintf('Mode %d, limited pixels %.4f percent\n',mode,100*mean(limited(:)));
end
assert(o.cfg.maxSF<o.cfg.ppd/2);
if ~gpu, return; end
InitializeMatlabOpenGL;
PsychDefaultSetup(0);
old = Screen('Preference','SkipSyncTests',1);
restore = onCleanup(@() Screen('Preference','SkipSyncTests',old));
PsychImaging('PrepareConfiguration');
PsychImaging('AddTask','General','FloatingPoint32BitIfPossible');
win = PsychImaging('OpenWindow',0,127,[20 20 340 340]);
closeWin = onCleanup(@() closeIfOpen(win));
S.frameRate = 1/Screen('GetFlipInterval',win);
P.noiseFrameRate = S.frameRate;
o = stimuli.densegabor_color(win,S);
errors = [];
for mode=[1 2 3 1]
    P.colorNoiseMode = mode;
    o.beforeTrial(P); o.afterFrame(); o.beforeFrame();
    draw = Screen('GetImage',win,[],'drawBuffer',1,3);
    Screen('Flip',win);
    observed = Screen('GetImage',win,S.screenRect,[],1,3);
    expected = stimuli.colorGaborReplay(o.current,c,S.screenRect);
    err = max(abs(round(255*double(draw))-double(expected)),[],'all');
    frontErr = max(abs(round(255*double(observed))-double(expected)),[],'all');
    fprintf('Mode %d GPU error %g codes, front %g, range %.4f %.4f, mean %.4f, std %.4f\n', ...
        mode,err,frontErr,min(draw(:)),max(draw(:)),mean(draw(:)),std(draw(:)));
    errors(end+1) = max(err,frontErr);
end
o.CloseUp();
assert(max(errors)<=1);
end

function closeIfOpen(win)
if ismember(win,Screen('Windows')), Screen('Close',win); end
end
