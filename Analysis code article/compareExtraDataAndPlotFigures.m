function extraComparisonsData = compareExtraDataAndPlotFigures(extraExperimentsExcelTable, averageActivityForAllMice, rangeComparisons, miceCount, imagingFrequency, daysLabels, savepath)
    
    extraExperimentsExcel = table2cell(extraExperimentsExcelTable);
    comparisonsCount = size(extraExperimentsExcel, 1);

    % in this variable we will put the comparison data
    % first row will be headers
    % 1st col: which experiments did we compare?
    % 2nd col: compare by?
    % 3rd col: p value
    % 4th col: h
    extraComparisonsData = cell(comparisonsCount+1, 4);
    extraComparisonsData(1, 1) = {'Compared experiments'};
    extraComparisonsData(1, 2) = {'Compared by'};
    extraComparisonsData(1, 3) = {'p value'};
    extraComparisonsData(1, 4) = {'h'};

    for comparisonsIndex = 1:comparisonsCount
        fieldGroup1 = cell2mat(extraExperimentsExcel(comparisonsIndex, 1));
        dayGroup1 = cell2mat(extraExperimentsExcel(comparisonsIndex, 2));
        behaveGroup1 = cell2mat(extraExperimentsExcel(comparisonsIndex, 3));
        avg3DActivityGroup1 = averageActivityForAllMice.(behaveGroup1).(fieldGroup1)(dayGroup1, :, :);
        avgActivityGroup1 = squeeze(avg3DActivityGroup1(1, :, :));

        fieldGroup2 = cell2mat(extraExperimentsExcel(comparisonsIndex, 4));
        dayGroup2 = cell2mat(extraExperimentsExcel(comparisonsIndex, 5));
        behaveGroup2 = cell2mat(extraExperimentsExcel(comparisonsIndex, 6));
        avg3DActivityGroup2 = averageActivityForAllMice.(behaveGroup1).(fieldGroup2)(dayGroup2, :, :);
        avgActivityGroup2 = squeeze(avg3DActivityGroup2(1, :, :));

        % getting the actual group name to get the mice count from it
        if contains(fieldGroup1, '_MinusBaseline')
            group1Field = extractBefore(fieldGroup1 , '_MinusBaseline');
        else
            group1Field = fieldGroup1;
        end
    
        if contains(fieldGroup2, '_MinusBaseline')
            group2Field = extractBefore(fieldGroup2 , '_MinusBaseline');
        else
            group2Field = fieldGroup2;
        end

        group1Title = fieldGroup1 + " " + daysLabels(dayGroup1) + " - " + behaveGroup1;
        group2Title = fieldGroup2 + " " + daysLabels(dayGroup2) + " - " + behaveGroup2;
        titlePlot = "Average activity comparison between " + group1Title + " and " + group2Title;

        group1Save = fieldGroup1 + "_" + daysLabels(dayGroup1) + "_" + behaveGroup1;
        group2Save = fieldGroup2 + "_" + daysLabels(dayGroup2) + "_" + behaveGroup1;
        savetitle = "/AverageActivityComparisonBetween_" + group1Save + "_and_" + group2Save;

        plotFigureWithShadeBothGroups(avgActivityGroup1, miceCount.(group1Field), ...
            avgActivityGroup2, miceCount.(group2Field), imagingFrequency, titlePlot, savepath, savetitle);
        
        compareBy = cell2mat(extraExperimentsExcel(comparisonsIndex, 7));
        [p ,h] = ranksum(rangeComparisons.(behaveGroup1).(group1Field).(compareBy)(:, dayGroup1), rangeComparisons.(behaveGroup2).(group2Field).(compareBy)(:, dayGroup2));
        extraComparisonsData(comparisonsIndex+1, 1) = {savetitle};
        extraComparisonsData(comparisonsIndex+1, 2) = {compareBy};
        extraComparisonsData(comparisonsIndex+1, 3) = num2cell(p);
        extraComparisonsData(comparisonsIndex+1, 4) = num2cell(h);


    end
    
    
end