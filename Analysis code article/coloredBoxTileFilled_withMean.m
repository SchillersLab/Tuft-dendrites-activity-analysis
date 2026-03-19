function coloredBoxTileFilled_withMean(data, colors, labels, titleP)

    hold on;
    boxplotNumbers = size(data, 2);
    
    % Draw boxplot (no outliers or color, we will customize)
    boxplot(data, 'Colors', 'k', 'Widths', 0.5, 'Symbol', '');
    set(findobj(gca, 'Tag', 'Box'), 'LineWidth', 1.5);

    % Axis settings
    xticks(1:boxplotNumbers);
    xticklabels(labels);
    xtickangle(45);
    title(titleP);
    ylabel(titleP);

    % Fill boxes with transparent colors (facealpha=0.3)
    h = findobj(gca, 'Tag', 'Box');
    numBoxes = length(h);
    for j = 1:numBoxes
        boxIdx = numBoxes - j + 1;
        patch(get(h(j), 'XData'), get(h(j), 'YData'), colors(boxIdx, :), ...
              'FaceAlpha', 0.3, 'EdgeColor', 'k', 'LineWidth', 1.5);
    end

    % Hide default median lines
    set(findobj(gca, 'Tag', 'Median'), 'Visible', 'off');

    % Plot scatter points + calculate means
    means = nan(1, boxplotNumbers);
    for col = 1:boxplotNumbers
        columnData = data(:, col);
        positions = repmat(col, size(columnData));
        scatter(positions, columnData, 25, ...
                'MarkerFaceColor', colors(col, :), ...
                'MarkerEdgeColor', 'k', 'LineWidth', 0.5);
        means(col) = mean(columnData, 'omitnan');
    end

    % Plot means as short horizontal black lines (inside box width)
    for i = 1:boxplotNumbers
        line([i - 0.2, i + 0.2], [means(i), means(i)], ...
             'Color', 'k', 'LineWidth', 2);
    end

    % Y-axis limits
    if min(data(:)) >= 0
        ylim([min(data(:)*0.85) max(data(:)*1.05)]);
    else
        ylim([min(data(:)*1.05) max(data(:)*1.05)]);
    end

    hold off;
end
