function coloredBarDataPoints(data, colors, xlabels, titleP)
% data: matrix of size [nPoints x nBars]
% colors: matrix of RGB values [nBars x 3], each row corresponds to a bar
% xlabels: cell array of strings for x-axis labels
% label_y: string for y-axis label
% titleP: string for plot title

    % number of bars
    nBars = size(data, 2);

    % calculate means for bar heights
    barHeights = mean(data, 1, 'omitnan');

    % draw bars
    for i = 1:nBars
        % draw semi-transparent bar using patch instead of bar()
        % to control face alpha
        hBar = bar(i, barHeights(i), 0.6, 'FaceColor', colors(i,:), ...
            'EdgeColor', 'k', 'FaceAlpha', 0.7);
    end

    % plot individual data points
    for i = 1:nBars
        y = data(:, i);
        x = repmat(i, size(y));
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
