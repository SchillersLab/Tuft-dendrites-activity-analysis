function  coloredBarTile(data, colors, xlabels, label_y, titleP)
    
    hold on;
    
    for i=1:length(data)
        bar(i, data(i), 'FaceColor', colors(i, :), 'EdgeColor', 'none');
    end
    title(titleP);
    xticks(1:length(xlabels));
    xticklabels(xlabels);
    ylabel(label_y);


end
