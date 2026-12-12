function [S,P] = loadSettings(folder,file,varargin)
% Some presets resolve relative paths from their own directory.
[~,name,ext] = fileparts(file);
if ~strcmpi(ext,'.m') || ~isvarname(name) || ~isfile(fullfile(folder,file))
    error('MarmoV6:InvalidSettings','Select a MATLAB settings function in %s.',folder);
end
original = pwd;
restore = onCleanup(@() cd(original));
cd(folder);
[S,P] = feval(name,varargin{:});
if ~isstruct(S) || ~isscalar(S) || ~isstruct(P) || ~isscalar(P)
    error('MarmoV6:InvalidSettings','%s must return settings S and parameters P.',name);
end
for field = {'protocol','protocolTitle','finish','frameRate','centerPix','pixPerDeg'}
    if ~isfield(S,field{1})
        error('MarmoV6:MissingSetting','%s is missing S.%s.',name,field{1});
    end
end
if ~isfield(S,'protocol_class') || isempty(S.protocol_class)
    S.protocol_class = ['protocols.PR_' char(S.protocol)];
end
if isempty(which(char(S.protocol_class)))
    error('MarmoV6:ProtocolUnavailable','%s requires %s, which MATLAB cannot find.',name,S.protocol_class);
end
end
