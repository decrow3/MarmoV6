function ids = trialNumbers(names)
% Only D1, D2, ... are trials. Ignore metadata and sort numerically.
names = regexp(names,'^D[1-9][0-9]*$','match','once');
ids = sort(cellfun(@(s) str2double(s(2:end)),names(~cellfun('isempty',names))));
end
