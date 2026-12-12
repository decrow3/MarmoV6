function destination = condenseRecording(file,protocolFile)
% Build the analysis file beside the raw recording. Leave the raw file intact.
[folder,name] = fileparts(file);
destination = fullfile(folder,[name 'z.mat']);
raw = load(file,'-regexp','^S$','^D[1-9][0-9]*$');
S = raw.S;
ids = marmoview.trialNumbers(fieldnames(raw));
% Keep original indices even when a session starts partway through a run.
D = cell(max([1; ids(:)]),1);
for k = ids(:)'
    D{k} = raw.(sprintf('D%d',k));
end
clear raw
PR_mfile = readSource(protocolFile);
% Do not replace a previous good export until the new save has completed.
tmp = [tempname(folder) '.mat'];
cleanup = onCleanup(@() removePartial(tmp));
info = whos('D');
if info.bytes>1024^3
    save(tmp,'S','D','PR_mfile','-v7.3');
else
    save(tmp,'S','D','PR_mfile');
end
movefile(tmp,destination);
end

function bytes = readSource(file)
fid = fopen(file,'rb');
if fid<0
    warning('MarmoV6:ProtocolSourceUnavailable','Could not embed protocol source "%s".',file);
    bytes = uint8([]);
    return
end
cleanup = onCleanup(@() fclose(fid));
bytes = fread(fid); % Retain the historical double vector.
end

function removePartial(file)
if isfile(file), delete(file); end
end
