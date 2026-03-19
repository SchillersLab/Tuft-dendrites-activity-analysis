function plotMeanSEM(dataMatrix, xTickLabels, plotTitle)
    % Ensure input is valid
    if isempty(dataMatrix)
        error('Input matrix is empty.');
    end

    % Compute mean and SEM (ignoring NaNs)
    meanVals = nanmean(dataMatrix, 1);
    semVals = nanstd(dataMatrix, 0, 1) ./ sqrt(sum(~isnan(dataMatrix), 1));

    % Define X-axis positions
    xVals = 1:size(dataMatrix, 2);
  
    % Plot shaded SEM region
    fill([xVals, fliplr(xVals)], [meanVals - semVals, fliplr(meanVals + semVals)], ...
         [0.7, 0.7, 0.7], 'FaceAlpha', 0.3, 'EdgeColor', 'none');

    % Plot mean line
    plot(xVals, meanVals, '-o', 'LineWidth', 2, 'MarkerSize', 6, 'Color', 'k', 'MarkerFaceColor', 'k');

    % Plot the mean data points only (black filled circles)
    scatter(xVals, meanVals, 100, 'k', 'filled', 'MarkerFaceAlpha', 1);

    % Formatting
    xticks(xVals);
    if nargin > 1 && ~isempty(xTickLabels)
        xticklabels(xTickLabels); % Set custom x-tick labels
    end
    xlabel('Learning Stages');
    ylabel(plotTitle); % Set ylabel to the same as the title input
    title(plotTitle); % Set plot title
    set(gca, 'FontSize', 12);

    hold off;
end
