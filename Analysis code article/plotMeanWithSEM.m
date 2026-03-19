function plotMeanWithSEM(ydata, xdata, meandata, colors, count, titleP, legendLabels)
    stdValues = std(ydata, 1, 'omitnan');
    plot(xdata, meandata, 'Color', colors, 'LineWidth', 2); hold on;
    up_std = meandata + stdValues/sqrt(count);
    down_std = meandata - stdValues/sqrt(count);
    % Create x-values for the fill polygon
    x_fill = [xdata, fliplr(xdata)]; % Ensure correct alignment for the fill
    % Create y-values for the fill polygon
    y_fill = [up_std, fliplr(down_std)]; % Ensure correct alignment for the fill
    % the handle visibility is for later to not need to label the filled area in the legend
    % credit: https://www.mathworks.com/matlabcentral/answers/406-how-do-i-skip-items-in-a-legend
    fill(x_fill, y_fill, colors, 'FaceAlpha', 0.3, 'HandleVisibility', 'off');
    ylim([0 max(ydata(:))]);
    title(titleP);
    if ~isempty(legendLabels)
        legend(legendLabels);
    end
    xticks(1:length(xdata));
end