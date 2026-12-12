function prepareRecording(file,S,nextTrial)
% Called once per Run or Resume, before unpausing any inputs.
validateattributes(nextTrial,{'numeric'},{'scalar','positive','integer','finite'});
if ~isfile(file)
    if nextTrial>1
        error('MarmoV6:RecordingMissing','Cannot resume. Restore the missing recording %s.',file);
    end
    save(file,'S');
    return
end
names = who('-file',file);
ids = marmoview.trialNumbers(names);
if ~ismember('S',names) || ismember('D',names) || any(ids>=nextTrial)
    error('MarmoV6:RecordingConflict', ...
        'Cannot append trial %d to %s. Select an unused output suffix.',nextTrial,file);
end
end
