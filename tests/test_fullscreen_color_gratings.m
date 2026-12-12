function test_fullscreen_color_gratings
raw = make_synthetic_marmoset_calibration(8);
c = marmoview.loadCandidateConeCalibration(raw,struct('AllowDummy',true,'RequireModel',true));
S = struct('frameRate',120,'pixPerDeg',40,'screenRect',[0 0 801 600]);
o = stimuli.fullscreen_color_grating([],S,c);
b = o.bank;
for k=1:3
    a = find(b.RedFraction==b.PredictedNullFractions(k),1);
    assert(abs(b.TargetContrast(a,k))<1e-12);
    assert(abs(b.RealizedF1(a,k))<.005);
end
assert(abs(b.TargetContrast(b.RedFraction==.5 & strcmp(b.Labels,'R-G'),6))<1e-12);
assert(all(b.Delta(end-1,1:2)>0) && all(b.Delta(1:end-2,2)<0));
assert(max(abs(b.TargetContrast(end,1:4)-b.TargetContrast(end,6)))<1e-10);
assert(max(abs(b.RealizedF1(:)-b.TargetContrast(:)))<.005);
assert(max(abs(b.MeanShift(:)))<.005);
for block=1:2
    ids = zeros(1,o.conditionCount());
    for i=1:numel(ids)
        o.beforeTrial();
        ids(i) = o.index;
        o.afterFrame();
        row = o.currentLogRowNumeric(5);
        assert(row(1)==5 && row(2)==block && row(7)==0);
        for j=1:o.cycle, o.afterFrame(); end
        assert(isequal(row,o.currentLogRowNumeric(5)));
    end
    assert(isequal(sort(ids),1:numel(ids)));
end
im = o.atlas(c,o.conditionCount());
assert(isa(im,'uint8') && isequal(size(im),[30 801 3]));
assert(isequal(im(1,401,:),im(16,421,:)));
assert(im(1,401,1)>im(1,421,1));
assert(im(2,402,1)>im(2,396,1));
assert(isequal(im(:,401,:),im(:,441,:)));
copyObj = copy(o);
assert(isequaln(copyObj.bank,b)); % Achromatic red fraction is undefined.
for hz=[60 120 240]
    S.frameRate = hz;
    replay = stimuli.fullscreen_color_grating([],S,c);
    assert(replay.cycle==hz/4);
    for j=1:replay.conditionCount()
        atlas = replay.atlas(c,j);
        assert(isequal(size(atlas),[hz/4 801 3]));
    end
end
o.CloseUp();
human = make_synthetic_human_isoluminant_calibration();
human.BitDepth = 8;
h = marmoview.loadHumanConeCalibration(human,struct('AllowDummy',true));
targets = [eye(3); 1 1 0; 1 -1 0; -1 -1 1; 1 1 1];
names = {'T_556_563','T_543_556','T_543_563','human'};
peaks = [563 556 423; 556 543 423; 563 543 423; 558 530 420];
combined = marmoview.colorGratingBank(c,'all');
assert(numel(combined.Labels)==21);
for k=1:4
    S.colorGratingObserver = names{k};
    cal = c;
    if k==4, cal=h; end
    obj = stimuli.fullscreen_color_grating([],S,cal);
    assert(obj.conditionCount()==21);
    bank = obj.bank;
    cols = bank.LMSRows(1,:);
    assert(isequal(bank.PeaksNm(cols),peaks(k,:)));
    actual = bank.TargetContrast(:,cols);
    assert(max(abs(actual./max(abs(actual),[],2)-targets),[],'all')<1e-10);
    assert(max(abs(actual-bank.RealizedF1(:,cols)),[],'all')<.005);
    assert(all(abs(bank.Delta)<=min(bank.Background,1-bank.Background),'all'));
    assert(isa(obj.atlas(cal,1),'uint8'));
    if k<4
        idx = strcmp(combined.Model,names{k});
        assert(isequal(combined.Delta(idx,:),bank.Delta));
    end
end
S.colorGratingObserver = 'all';
obj = stimuli.fullscreen_color_grating([],S,c);
assert(obj.conditionCount()==63);
fprintf('Single, combined and human LMS grating tests passed.\n');
fprintf('Fullscreen color gratings passed (%d conditions).\n',o.conditionCount());
end
