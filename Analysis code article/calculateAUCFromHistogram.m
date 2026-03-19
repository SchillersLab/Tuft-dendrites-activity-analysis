function auc = calculateAUCFromHistogram(currAmplitudeValues, ampThr, currColor)

    binWidth = 0.05;
    
    % Create histogram with normalization 'probability' and bin width of 0.05
    histData = histogram(currAmplitudeValues, 'Normalization', 'probability', 'FaceColor', currColor(:), 'BinWidth', binWidth);
    xlim([0 3]);
    ylim([0 1]);
    % Calculate starting bin index
    startingBinIndex = floor(ampThr / binWidth) + 1;

    % Get histogram values and bin edges
    binValues = histData.Values;
    binCenters = histData.BinEdges(1:end-1) + binWidth/2;

    % Initialize the sum
    auc = 0;

    % Loop through bins and calculate the sum
    for i = startingBinIndex:numel(binValues)
        binValue = binValues(i);
        binCenterValue = binCenters(i);
        weightedBinValue = binValue * binCenterValue;
        auc = auc + weightedBinValue;
    end

end