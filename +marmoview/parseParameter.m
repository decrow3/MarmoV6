function [value,ok] = parseParameter(text)
% Some protocols use explicit infinity for full-screen apertures.
value = str2double(text);
ok = isscalar(value) && isreal(value) && ~isnan(value) && ...
    (isfinite(value) || any(strcmpi(strtrim(text),{'inf','+inf','-inf'})));
end
