function [S,P] = Forage_BalancedGaboriumReference
% Independent backgrounds for mapping diversity, not an eight-label control.
[S,P] = Forage_HybridGaborium;
S.protocolTitle = 'Forage balanced reference';
P.hybridFraction = 0;
P.hybridMatchedConditions = 0;
P.hybridLayouts = 2500;
end
