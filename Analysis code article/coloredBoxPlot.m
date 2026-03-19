function coloredBoxPlot(f, data, colors, xLabels, titleP, titleS, outputpath)
    
    figure(f);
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
        columnData_TC = data(:, col);
        positions_TC = repmat(col, size(columnData_TC));
        scatter(positions_TC, columnData_TC, 'Marker', 'o', 'MarkerEdgeColor', 'none', 'MarkerFaceColor', colors(col, :), 'SizeData', 25);
    end
    mysave(f, [outputpath, titleS]);

end