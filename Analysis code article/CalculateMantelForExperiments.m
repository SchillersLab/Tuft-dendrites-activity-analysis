function CalculateMantelForExperiments

    mainFolder = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis';
    animalName = '\CT93';
    neuronNumber = 'N1';
    runnerDate = '2023-02-02';
    runnerNumber = 'Run4';
    excelPath = 'CT93 - N1 - Experiments To Summarize.xlsx';

    outputpath = fullfile(mainFolder, animalName, 'Analysis Summary', neuronNumber, runnerDate, runnerNumber);
    mkNewFolder(outputpath);
    
    % Get a list of all files in the folder with the desired file name pattern.
    filePatternExcel = fullfile(outputpath, excelPath);
    % filePatternExcel = fullfile(mainFolder, animalName, 'Analysis Summary', excelPath); % Format/ pattern 
    theFilesExcel = dir(filePatternExcel);  % This returns an array of all excel files in this folder.
    % To get the first file, we need to do (1). Grab first excel file in the folder. E.g., "Experiments To Summarize.xlsx"
    fullFileNameExcel = fullfile(theFilesExcel(1).folder, theFilesExcel(1).name);
    
    fprintf(1, 'Now reading %s\n', fullFileNameExcel);
    experimentsExcel = readtable(fullFileNameExcel); 
    % writetable(experimentsExcel,fullfile(outputpath, excelPath));
    
    experimentsDates = table2array(experimentsExcel(:,1));
    experimentsLabels = table2array(experimentsExcel(:,2));
    experimentsSR = table2array(experimentsExcel(:,3));
    experimentsDirectories = table2array(experimentsExcel(:,4));
    
    inBetween = {' - '};
    
    textLabelsShort = strcat(experimentsDates, inBetween, experimentsLabels);
    
    outputpathMantel = fullfile(outputpath, '/Mantel Across Days');
    mkNewFolder(outputpathMantel);

    clusterTypes = 3;
    clusterLabels = ["ByH", "ByP", "ByPrecentageThreshold"];
    templateMantel = "/Mantel/Reg";
    maxClusters = 5;
    clusersInEach = [4 4 5];
    allMantelData3DMatrix = zeros(3,length(experimentsDirectories),maxClusters+1);


    % for mantel plots across days for each cluster
    for clusterIndex=1:clusterTypes
        for expIndex = 1:length(experimentsDirectories)
            outputCurrPlot = sprintf("/PerClusterMantelPlot_%s.tif",clusterLabels(clusterIndex));
            getMantelPlotDirectory = fullfile(experimentsDirectories(expIndex), templateMantel, outputCurrPlot);
            outputCurrTable = sprintf("/PerClusterMantelTable_%s.csv",clusterLabels(clusterIndex));
            getMantelTableDirectory = fullfile(experimentsDirectories(expIndex), templateMantel, outputCurrTable);
            tablesMatrix{expIndex, clusterIndex} = readtable(getMantelTableDirectory);

            allExpDataMantelAllClustersByClusterType = tablesMatrix{expIndex, clusterIndex};
            mantelResultsAllClustersByClusterType = table2array(allExpDataMantelAllClustersByClusterType(:,2));
            pValMantelResultsAllClustersByClusterType = table2array(allExpDataMantelAllClustersByClusterType(:,1));
    
            %clusterbyP and byH have 5 clusters (including all) while
            %cluster by percentage thr has 6 clusters, so we add to them
            % an additional 0 to match dimentsions
            if (clusterIndex < 3) 
                mantelResultsAllClustersByClusterType(end+1) = 0;
                pValMantelResultsAllClustersByClusterType(end+1) = 0;
            end

            % this matrix has 3 dimensions:
            %   1. x3: clusters types
            %   2. x exp count
            %   3. x6: max clusters + 1[for all]
            allMantelData3DMatrix(clusterIndex, expIndex, :) = mantelResultsAllClustersByClusterType;
            allPValMantelData3DMatrix(clusterIndex, expIndex, :) = pValMantelResultsAllClustersByClusterType;

        end

                              
    end
    

    save([sprintf(outputpathMantel, '/MantelData3DMatrix.mat')], 'allMantelData3DMatrix', 'pValMantelResultsAllClustersByClusterType');

    % plot and save mantel values across days for all events
    mantelAll = allMantelData3DMatrix(1, :, 1);
    pValAll = allPValMantelData3DMatrix (1, :, 1);
    pValTrueFalse = pValAll<0.05;
    ylim_mantel = [0 1];
    Utils.PlotFigureWithDates(textLabelsShort, mantelAll, ylim_mantel, 'Mantel For All Events Across Days' ...
        , '/MantelForAllEvents', outputpathMantel);

  
    clusters = ["cluster 1" "cluster 2" "cluster 3" "cluster 4" "cluster 5"];

     % plot and save mantel values across days for each cluster in each
     % clustering type
    for clusterByIndex = 1:clusterTypes
        for currClusterIndex = 1:clusersInEach(clusterByIndex)
            mantelCurr = allMantelData3DMatrix(clusterByIndex, :, currClusterIndex+1);
            titleS = sprintf('/MantelCluster%d_clustering_%s',  currClusterIndex, clusterLabels(clusterByIndex));
            Utils.PlotFigureWithDates (textLabelsShort, mantelCurr, ...
            ylim_mantel, sprintf('Mantel For Cluster %d - Clustering %s', currClusterIndex, clusterLabels(clusterByIndex)), ...
            titleS , outputpathMantel);
        end
        
    end
     
end

