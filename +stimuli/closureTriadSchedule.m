function schedule = closureTriadSchedule(stream)
% Full factorial: eight closure phases x eight phi1 x eight phi2.
% Every single-carrier and pairwise phase marginal is identical at each Phi.
[condition,a,b] = ndgrid(0:7,0:7,0:7);
schedule = [condition(:),a(:),b(:)];
schedule = schedule(randperm(stream,size(schedule,1)),:);
end
