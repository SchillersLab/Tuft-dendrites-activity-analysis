function baselineToMinus = CalculateBaselineFromRunner(roiActivity)
    meanROIActivity = mean(roiActivity, 2);
    v = prctile(meanROIActivity, [10,90]);
    baselineToMinus = v(1);
end