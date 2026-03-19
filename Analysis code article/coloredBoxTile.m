function coloredBoxTile(data, colors, xLabels, titleP)
    
    hold on;
    bp = boxplot(data, 'Colors', colors, 'Widths', 0.5, 'Symbol', 'r+');
    set(bp, 'LineWidth', 1.5);
    xticks(1:length(xLabels));
    xticklabels(xLabels);
    xtickangle(45);
    title(titleP);
    ylabel(titleP);
    % Add data points to the box plot using scatter
    for col = 1:size(data, 2)
        columnData = data(:, col);
        positions = repmat(col, size(columnData));
        scatter(positions, columnData, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', colors(col, :), 'SizeData', 25);
    end
    if min(data(:))>=0
        ylim([min(data(:)*0.95) max(data(:)*1.05)]);
    else
        ylim([min(data(:)*1.05) max(data(:)*1.05)]);
    end
    
end