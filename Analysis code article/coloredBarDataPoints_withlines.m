function coloredBarDataPoints_withlines(data, colors, xlabels, titleP)
% data: matrix of size [nPoints x nBars]
% colors: matrix of RGB values [nBars x 3], each row corresponds to a bar
% xlabels: cell array of strings for x-axis labels
% label_y: string for y-axis label
% titleP: string for plot title

    [nPoints, nBars] = size(data);

    % calculate means for bar heights
    barHeights = mean(data, 1, 'omitnan');

    % draw bars
    for i = 1:nBars
        bar(i, barHeights(i), 0.6, ...
            'FaceColor', colors(i,:), ...
            'FaceAlpha', 0.3, ...
            'EdgeColor', 'k', ...
            'LineWidth', 1.2);
    end

    % plot dashed lines connecting matching rows
    for i = 1:nPoints
        x = 1:nBars;
        y = data(i, :);
        plot(x, y, '--k', 'LineWidth', 1); % black dashed line 
    end

    % plot individual data points
    for i = 1:nBars
        y = data(:, i);
        x = repmat(i, nPoints, 1);
        scatter(x, y, 40, ...
            'MarkerEdgeColor', 'k', ...       % black stroke
            'MarkerFaceColor', colors(i,:), ...
            'MarkerFaceAlpha', 0.9, ...
            'LineWidth', 1.2);
    end

    % axes and labels
    set(gca, 'XTick', 1:nBars, 'XTickLabel', xlabels);
    ylabel(titleP);
    title(titleP);
end
