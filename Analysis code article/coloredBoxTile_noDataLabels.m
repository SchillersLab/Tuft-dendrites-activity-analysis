function coloredBoxTile_noDataLabels(data, colors, xLabels, titleP)
    
    hold on;
    bp = boxplot(data, 'Colors', colors, 'Widths', 0.5, 'Symbol', 'r+');
    set(bp, 'LineWidth', 1.5);
    xticks(1:length(xLabels));
    xticklabels(xLabels);
    xtickangle(45);
    title(titleP);
    ylabel(titleP);
    ylim([min(data(:)*0.95) max(data(:)*1.05)]);

end