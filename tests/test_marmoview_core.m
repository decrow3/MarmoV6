function test_marmoview_core
% Isolated MAT files, no display or hardware.
folder = tempname;
mkdir(folder);
cleanup = onCleanup(@() rmdir(folder,'s'));
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root);
assert(~isempty(meta.class.fromName('MarmoV6')));
[file,suffix] = marmoview.nextRecordingName(folder,'Example','mouse','010101');
assert(strcmp(file,'Example_mouse_010101_00.mat') && strcmp(suffix,'00'));
file = fullfile(folder,file);
S = struct('subject','mouse');
expectError(@() marmoview.prepareRecording(file,S,2),'MarmoV6:RecordingMissing');
marmoview.prepareRecording(file,S,1);
for k=[1 2 10]
    marmoview.prepareRecording(file,S,k);
    marmoview.appendTrial(file,S,k,struct('trial',k));
end
expectError(@() marmoview.prepareRecording(file,S,2),'MarmoV6:RecordingConflict');
metadata = 123;
save(file,'metadata','-append');
raw = load(file);
assert(raw.D1.trial==1 && raw.D2.trial==2 && raw.D10.trial==10);
source = which('protocols.PR_BackImage');
out = marmoview.condenseRecording(file,source);
z = load(out);
assert(isequal(z.S,S) && isequal(size(z.D),[10 1]) && isempty(z.D{3}));
assert(z.D{10}.trial==10 && isequal(z.D{1},raw.D1));
assert(isa(z.PR_mfile,'double') && ~isempty(z.PR_mfile));
assert(isequal(load(file),raw));
marmoview.appendTrial(file,S,11,struct('trial',11));
z = load(marmoview.condenseRecording(file,source));
assert(z.D{11}.trial==11);
[~,suffix] = marmoview.nextRecordingName(folder,'Example','mouse','010101');
assert(strcmp(suffix,'01'));

% Test directory restoration both when a preset loads and when it fails.
original = pwd;
writeFixture(folder,'CorePreset', ...
    ['S=struct(''protocol'',''BackImage'',''protocolTitle'',''test'',''finish'',1,' ...
     '''centerPix'',[0 0],''pixPerDeg'',30,''frameRate'',60); P.level=arg;']);
writeFixture(folder,'BadPreset','error(''Test:BadPreset'',''expected failure'');');
[settings,P] = marmoview.loadSettings(folder,'CorePreset.m',42);
assert(P.level==42 && strcmp(original,pwd));
assert(isa(feval(settings.protocol_class,[]),'protocols.PR_BackImage'));
expectError(@() marmoview.loadSettings(folder,'BadPreset.m',1),'Test:BadPreset');
assert(strcmp(original,pwd));

c = [10 20]; dx = 2; dy = -2;
assert(isempty(marmoview.loadEyeCalibration(folder,'tracker','mouse')));
save(fullfile(folder,'tracker_Calib.mat'),'c','dx','dy');
default = marmoview.loadEyeCalibration(folder,'tracker','mouse');
assert(default.dx==2);
dx = 3;
save(fullfile(folder,'tracker_mouse_Calib.mat'),'c','dx','dy');
subject = marmoview.loadEyeCalibration(folder,'tracker','mouse');
assert(subject.dx==3);
fc = marmoview.FrameControl();
fc.initialize([],P,subject,settings);
fc.update_args_from_Pstruct(struct('Bkgd',[1 2 253],'eyeIntensity',10));
assert(isequal(fc.eyeColor,uint8([11 0 255])));
fc.update_args_from_Pstruct(struct('Bkgd',127));
assert(isequal(fc.eyeColor,uint8([137 117 137])));
settings.maxTrialFrames = 5;
fc.initialize([],P,subject,settings);
for k=1:12
    fc.grabeye_run_trial(2,[k k+1],5);
end
eye = fc.upload_eyeData();
assert(isequal(size(eye),[12 10]) && isequal(eye(:,2),(1:12)'));
assert(all(isnan(eye(:,6:10)),'all'));
for text={'','abc','NaN','1+2i','1e999'}
    [~,ok] = marmoview.parseParameter(text{1});
    assert(~ok);
end
for text={'0','-2','Inf','1e-4'}
    [v,ok] = marmoview.parseParameter(text{1});
    assert(ok && v==str2double(text{1}));
end
fprintf('MarmoView core checks passed.\n');
end

function writeFixture(folder,name,body)
fid = fopen(fullfile(folder,[name '.m']),'w');
cleanup = onCleanup(@() fclose(fid));
fprintf(fid,'function [S,P] = %s(arg)\n%s\nend\n',name,body);
end

function expectError(action,id)
try
    action();
catch err
    assert(strcmp(err.identifier,id),err.message);
    return
end
error('Expected %s.',id);
end
