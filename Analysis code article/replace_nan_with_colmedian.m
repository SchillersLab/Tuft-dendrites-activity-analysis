function B = replace_nan_with_colmedian(A)
    % Copy the input matrix
    B = A;
    % Get column medians, ignoring NaNs
    col_median = median(A, 'omitnan');
    % Find all NaN indices
    [row, col] = find(isnan(A));
    % Replace NaN with the column median
    for k = 1:length(row)
        B(row(k), col(k)) = col_median(col(k));
    end
end
