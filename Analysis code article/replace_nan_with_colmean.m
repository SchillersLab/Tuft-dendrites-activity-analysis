function B = replace_nan_with_colmean(A)
    % Copy the input matrix
    B = A;
    % Get column means, ignoring NaNs
    col_mean = mean(A, 'omitnan');
    % Find all NaN indices
    [row, col] = find(isnan(A));
    % Replace NaN with the column mean
    for k = 1:length(row)
        B(row(k), col(k)) = col_mean(col(k));
    end
end
