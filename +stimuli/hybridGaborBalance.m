function audit = hybridGaborBalance(layouts,fraction)
% Realized phase counts and phase-only fine-carrier means (NOT RF-pooled).
nLayouts=numel(layouts);
audit.coarseCountsByLayout=zeros(nLayouts,16);
audit.fineCountsByCondition=zeros(8,8);
audit.finePhaseOnlyMean=zeros(8,2);
for j=1:nLayouts
    L=layouts{j}; idx=L.replacementOrder(1:round(numel(L.x)*fraction));
    bins=mod(round(L.compoundAlpha(idx)*8/pi),16);
    audit.coarseCountsByLayout(j,:)=histcounts(bins,-.5:1:15.5);
    for m=0:7
        fineBins=mod(bins-m,8);
        audit.fineCountsByCondition(m+1,:)=audit.fineCountsByCondition(m+1,:)+histcounts(fineBins,-.5:1:7.5);
    end
end
audit.coarseCounts=sum(audit.coarseCountsByLayout,1);
for m=1:8
    counts=audit.fineCountsByCondition(m,:);
    audit.finePhaseOnlyMean(m,:)=[sum(counts.*cos((0:7)*pi/4)) sum(counts.*sin((0:7)*pi/4))]/max(1,sum(counts));
end
audit.uniqueBackgroundCount=nLayouts;
audit.exactGlobalPhaseCounts=all(audit.coarseCounts==audit.coarseCounts(1));
audit.scope='Unweighted carrier phase marginals only; local RF-weighted fine responses may still differ.';
end
