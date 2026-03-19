function plotMantelForAllMice
   

    mainFolder = '\\192.114.20.109\e\Maisan\2ph experiments\Analysis\2ph experiments summaries\Mantel Across Mice';
    groupName = '\CNO';
    runnerNumber = 'Run1';
    excelPath = 'All_CNO.xlsx';
    excelPath_SR = 'All_CNO-SR.xlsx';
    clusterLabel = "ByH";
    
    inputpath = fullfile(mainFolder, groupName, runnerNumber);
    outputpath = fullfile(mainFolder, groupName, runnerNumber, "Mantel Summary");
    mkNewFolder(outputpath);

    % Get a list of all files in the folder with the desired file name pattern.
    filePatternExcel = fullfile(inputpath, excelPath);
    % filePatternExcel = fullfile(mainFolder, animalName, 'Analysis Summary', excelPath); % Format/ pattern 
    theFilesExcel = dir(filePatternExcel);  % This returns an array of all excel files in this folder.
    % To get the first file, we need to do (1). Grab first excel file in the folder. E.g., "Experiments To Summarize.xlsx"
    fullFileNameExcel = fullfile(theFilesExcel(1).folder, theFilesExcel(1).name);
    
    fprintf(1, 'Now reading %s\n', fullFileNameExcel);
    experimentsExcel = readtable(fullFileNameExcel); 
    experimentDirectories = table2array(experimentsExcel(2:end, 2:end));
    daysLabels = table2array(experimentsExcel(2:end, 1));
    templateMantel = "/Mantel/Reg";
    animalCount = size(experimentDirectories,2);
    maxExpCount = size(experimentDirectories, 1);
    clustersForAll = table2array(experimentsExcel(1, 2:end));
    mantelForAll = zeros(maxExpCount, animalCount);
    maxMantelForAllAnimals = zeros(animalCount);

        for animalIndex = 1:animalCount
            currAnimalCluster = str2double(clustersForAll(animalIndex));
                for expIndex = 1:maxExpCount
                    if (experimentDirectories(expIndex, animalIndex) ~= "nan")
                        outputCurrTable = sprintf("/PerClusterMantelTable_%s.csv",clusterLabel);
                        getMantelTableDirectory = fullfile(experimentDirectories(expIndex, animalIndex), templateMantel, outputCurrTable);
                        mantelTableCurr = readtable(getMantelTableDirectory);
                        relevantMantelVal = table2array(mantelTableCurr(currAnimalCluster+1, 2));
                        mantelForAll(expIndex, animalIndex) = relevantMantelVal;                    
                    end
                end

                maxMantelForAllAnimals(animalIndex) = max(mantelForAll(:, animalIndex));
        end

        mantelForAll(mantelForAll == 0) = NaN;

        for animalIndex = 1:animalCount
            mantelForAll_Normalized(:, animalIndex) = mantelForAll(:, animalIndex) ./ maxMantelForAllAnimals(animalIndex);
        end

        Utils.plotFigureWithShade (mantelForAll, 'Mantel for all CNO mice across days', 'MantelForCNOMiceAcrossDays', ...
            daysLabels, "Days", "Mantel", outputpath);
        Utils.plotFigureWithShade (mantelForAll_Normalized, 'Mantel for all CNO mice across days - Normalized', ...
            'NormalizedMantelForCNOMiceAcrossDays', daysLabels, "Days", "Mantel Normalized", outputpath);
        

        % Get a list of all files in the folder with the desired file name pattern.
        filePatternExcel_SR = fullfile(inputpath, excelPath_SR);
        % filePatternExcel = fullfile(mainFolder, animalName, 'Analysis Summary', excelPath); % Format/ pattern 
        theFilesExcel_SR = dir(filePatternExcel_SR);  % This returns an array of all excel files in this folder.
        % To get the first file, we need to do (1). Grab first excel file in the folder. E.g., "Experiments To Summarize.xlsx"
        fullFileNameExcel_SR = fullfile(theFilesExcel_SR(1).folder, theFilesExcel_SR(1).name);

        fprintf(1, 'Now reading %s\n', fullFileNameExcel_SR);
        experimentsExcel_SR = readtable(fullFileNameExcel_SR); 
        experimentsSR = table2array(experimentsExcel_SR(2:end, 2:end));

        Utils.plotFigureWithShade (experimentsSR, 'Success rates for all CNO mice across days', 'SuccessRatesAcrossDays', ...
            daysLabels, "Days", "SR %", inputpath);

end