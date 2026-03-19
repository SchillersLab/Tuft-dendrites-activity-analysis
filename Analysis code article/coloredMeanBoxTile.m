function coloredMeanBoxTile(data, colors, xLabels, titleP)
    hold on;
    
    numGroups = size(data, 2);
    
    % Compute mean, quartiles, and whiskers
    means = mean(data, 1);
    Q1 = prctile(data, 25, 1);
    Q3 = prctile(data, 75, 1);
    IQR = Q3 - Q1;
    lowerWhisker = max(min(data, [], 1), Q1 - 1.5 * IQR);
    upperWhisker = min(max(data, [], 1), Q3 + 1.5 * IQR);

    % Plot boxes with black edges
    for col = 1:numGroups
        % Box patch with black stroke
        fill([col-0.3, col+0.3, col+0.3, col-0.3], ...
             [Q1(col), Q1(col), Q3(col), Q3(col)], ...
             colors(col, :), 'FaceAlpha', 0.4, 'EdgeColor', 'k', 'LineWidth', 1.5);

        % Whiskers
        plot([col, col], [lowerWhisker(col), Q1(col)], 'k', 'LineWidth', 1.5);
        plot([col, col], [Q3(col), upperWhisker(col)], 'k', 'LineWidth', 1.5);
        
        % Whisker caps
        plot([col-0.2, col+0.2], [lowerWhisker(col), lowerWhisker(col)], 'k', 'LineWidth', 1.5);
        plot([col-0.2, col+0.2], [upperWhisker(col), upperWhisker(col)], 'k', 'LineWidth', 1.5);

        % Mean line (bold)
        plot([col-0.3, col+0.3], [means(col), means(col)], 'k-', 'LineWidth', 2);
    end

    % Scatter plot of individual data points
    for col = 1:numGroups
        scatter(repmat(col, size(data, 1), 1), data(:, col), 25, colors(col, :), 'filled', 'MarkerEdgeColor', 'k', 'MarkerFaceAlpha', 0.6);
    end

    % Formatting
    xticks(1:numGroups);
    xticklabels(xLabels);
    xtickangle(45);
    title(titleP);
    ylabel(titleP);
    
    % Adjust Y-limits dynamically
    if min(data(:)) >= 0
        ylim([min(data(:)) * 0.95, max(data(:)) * 1.05]);
    else
        ylim([min(data(:)) * 1.05, max(data(:)) * 1.05]);
    end

    hold off;
end
