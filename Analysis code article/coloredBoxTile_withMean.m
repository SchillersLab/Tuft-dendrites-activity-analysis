function coloredBoxTile_withMean(data, colors, labels, titleP)
    hold on;
    boxplotNumbers = size(data, 2);
    bp = boxplot(data, 'Colors', colors, 'Widths', 0.5, 'Symbol', 'r+');
    set(bp, 'LineWidth', 1.5);
    xticks(1:length(labels));
    xticklabels(labels);
    xtickangle(45);
    title(titleP);
    ylabel(titleP);
    % Add data points to the box plot using scatter
    for col = 1:size(data, 2)
        columnData = data(:, col);
        positions = repmat(col, size(columnData));
        scatter(positions, columnData, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', colors(col, :), 'SizeData', 25);
        means(col) = mean(data(:, col), 'omitnan');
    end
    ylim([min(data(:)*0.85) max(data(:)*1.05)]);

     % Find handle for median line and set visibility off
    h = findobj(gca,'Tag','Median');
    set(h,'Visible','off');
    x_positions = 1:boxplotNumbers;
    positions = x_positions;
    % Plot means as black horizontal lines within each box   
    for i = 1:boxplotNumbers
        boxLower = quantile(data(:, i), 0.25);
        boxUpper = quantile(data(:, i), 0.75);
        line([x_positions(i) - 0.2, x_positions(i) + 0.2], [means(i), means(i)], 'Color', 'k', 'LineWidth', 2);
%         line([x_positions(i), x_positions(i)], [boxLower, boxUpper], 'Color', colors(i, :), 'LineWidth', 2);
    end
    hold off;
    set(gca, 'XTick', positions);
    set(gca, 'XTickLabel', labels);


end