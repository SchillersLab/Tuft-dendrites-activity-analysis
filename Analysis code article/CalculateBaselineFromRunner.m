function baselineToMinus = CalculateBaselineFromRunner(currentFolder)
    roiCombDirectory = fullfile(currentFolder, 'roiActivityRawData.mat');
    load(roiCombDirectory);
    meanROIActivity = mean(roiActivity, 2);
    v = prctile(meanROIActivity, [10,90]);
    baselineToMinus = v(1);
end