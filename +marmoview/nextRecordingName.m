function [file,suffix] = nextRecordingName(folder,protocol,subject,date)
% Reserve neither file here. Recheck the target when Run is pressed.
if ~isfolder(folder), mkdir(folder); end
prefix = strcat(protocol,'_',subject,'_',date,'_');
index = 0;
while true
    suffix = sprintf('%02d',index);
    stem = [prefix suffix];
    file = [stem '.mat'];
    if ~isfile(fullfile(folder,file)) && ~isfile(fullfile(folder,[stem 'z.mat']))
        return
    end
    index = index+1;
end
end
