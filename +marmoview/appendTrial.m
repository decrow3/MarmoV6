function appendTrial(file,S,index,D)
% Preserve the journal format used by existing acquisition and analysis code.
record.S = S;
record.(sprintf('D%d',index)) = D;
save(file,'-struct','record','-append');
end
