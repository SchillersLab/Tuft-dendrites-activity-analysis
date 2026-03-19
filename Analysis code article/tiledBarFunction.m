function tiledBarFunction(dataMatrix, field1, field2, titleP, xlabelTicks)

    countIncrease = 0; countDecrease = 0;
    roisCount = size(dataMatrix, 1);
    for roiIndex = 1:roisCount
        if dataMatrix(roiIndex, field2) > dataMatrix(roiIndex, field1)
            countIncrease = countIncrease + 1;
        else
            countDecrease = countDecrease + 1;
        end
    end
    dataBar = [countIncrease/roisCount, countDecrease/roisCount];
    bar(dataBar);
    title(titleP);
    xticks(1:2);
    xticklabels(xlabelTicks);

end