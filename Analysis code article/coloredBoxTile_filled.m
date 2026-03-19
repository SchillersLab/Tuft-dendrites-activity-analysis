function coloredBoxTile_filled(data, colors, xLabels, titleP)

    hold on;

    % Create boxplot with default color (we'll patch them manually)
    boxplot(data, 'Colors', 'k', 'Widths', 0.5, 'Symbol', '');

    % Set x-ticks and labels
    xticks(1:length(xLabels));
    xticklabels(xLabels);
%     xtickangle(45);
    title(titleP);
    ylabel(titleP);

    % Color each box with patch (FaceAlpha = 0.3)
    % Boxes are found in *reverse* order: box #1 is last in h array
    h = findobj(gca, 'Tag', 'Box');
    numBoxes = length(h);
    for j = 1:numBoxes
        boxIdx = numBoxes - j + 1; % correct index so color 1 → box 1, etc.
        patch(get(h(j), 'XData'), get(h(j), 'YData'), colors(boxIdx, :), ...
              'FaceAlpha', 0.7, 'EdgeColor', 'k', 'LineWidth', 1.5);
    end

   
    % Plot scatter points with full color and black border
    for col = 1:size(data, 2)
        columnData = data(:, col);
        positions = repmat(col, size(columnData));
        scatter(positions, columnData, 25, ...
                'MarkerFaceColor', colors(col, :), ...
                'MarkerEdgeColor', 'k', ...
                'LineWidth', 0.5);
    end

    % Adjust ylim
    if min(data(:)) >= 0
        ylim([min(data(:)*0.95) max(data(:)*1.05)]);
    else
        ylim([min(data(:)*1.05) max(data(:)*1.05)]);
    end
end
