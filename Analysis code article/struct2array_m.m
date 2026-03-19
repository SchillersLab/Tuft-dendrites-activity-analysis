function values = struct2array_m(s)
%STRUCT2ARRAY_M Extracts numeric scalar values from a flat struct into an array
%   Skips fields with empty values.

    fn = fieldnames(s);
    values = [];  % Start with empty array

    for i = 1:numel(fn)
        val = s.(fn{i});
        if isempty(val)
            continue;  % Skip empty fields
        end
        if ~isscalar(val) || ~isnumeric(val)
            error('All non-empty fields must contain numeric scalar values.');
        end
        values(end+1) = val; %#ok<AGROW> % Append to array
    end
end
