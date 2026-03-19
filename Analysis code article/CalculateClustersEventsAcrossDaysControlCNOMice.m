function CalculateClustersEventsAcrossDaysControlCNOMice

    close all; clc; clear;
    mainFolder = '\\192.114.20.109\e\Maisan\2ph experiments\Analysis\Clusters Events Analysis\';
    runnerDate = '2022-12-17';
    runnerNumber = 'Run2';
    controlPath = "control mice.xlsx";
    CNOPath = "CNO mice without CT67.xlsx";

    clusterBy = ["ByH" "ByP" "ByPercentageThreshold"];
    clustersCount = [4 4 5]; % byH and byP have 4 clusters, ByPerThr has 5.
    groupsLabels = ["control" "CNO"];

    % https://www.mathworks.com/matlabcentral/answers/1440139-how-to-
    % set-plot-color-for-n-curves-to-be-a-gradient-of-n-color-shades-between-light-blue-and-dark-bl
    lightORANGE = [0.9290 0.6940 0.1250];
    darkORANGE = [0.8500 0.3250 0.0980];
    lightBLUE = [0.3010 0.7450 0.9330];
    darkBLUE = [0 0.4470 0.7410];
    colorCodeGradient = [lightORANGE; darkORANGE; lightBLUE; darkBLUE];

    colorCode = ["#EDB120" "#0072BD"];

    outputpath = fullfile(mainFolder, runnerDate, runnerNumber);
    mkNewFolder(outputpath);

    import mlreportgen.ppt.*
    ppt = Presentation([outputpath '\Events Summary Presentation'], 'SummaryPresentationSlideMasterTemplate.potx');
    open(ppt);

    controlExcelPath = mainFolder + controlPath;
    CNOExcelPath = mainFolder + CNOPath;

     % getting the control experiments files and directories
    controlFilesExcel = dir(controlExcelPath);
    controlFullFileNameExcel = fullfile(controlFilesExcel(1).folder, controlFilesExcel(1).name);
    fprintf(1, 'Now reading %s\n', controlFullFileNameExcel);
    controlExperimentsExcelTable = readtable(controlFullFileNameExcel);
    % in the controlExperimentsExcel we will have the first col will be the
    % mouse's name and the rest of the cols will be the exp directories for
    % each experiment day
    controlExperimentsExcel = table2array(controlExperimentsExcelTable);
    
    % getting the CNO experiments files and directories
    CNOFilesExcel = dir(CNOExcelPath);
    CNOFullFileNameExcel = fullfile(CNOFilesExcel(1).folder, CNOFilesExcel(1).name);
    fprintf(1, 'Now reading %s\n', CNOFullFileNameExcel);
    CNOExperimentsExcelTable = readtable(CNOFullFileNameExcel);
    % in the CNOExperimentsExcel we will have the first col will be the
    % mouse's name and the rest of the cols will be the exp directories for
    % each experiment day
    CNOExperimentsExcel = table2array(CNOExperimentsExcelTable);

    writetable(controlExperimentsExcelTable,outputpath);
    writetable(CNOExperimentsExcelTable,outputpath);

    % getting the days labels from the table
    tableHeaders = controlExperimentsExcelTable.Properties.VariableNames;
    daysLabels = string(tableHeaders(2:end)); % first label is "mouse"

    experiments.directories.control = controlExperimentsExcel(1:2:end, 2:end);
    experiments.directories.CNO = CNOExperimentsExcel(1:2:end, 2:end);
    experiments.labels.control = controlExperimentsExcel(2:2:end, 2:end);
    experiments.labels.CNO = CNOExperimentsExcel(2:2:end, 2:end);

    daysCount = size(experiments.directories.control, 2);

    miceLabels.control = controlExperimentsExcel(1:2:end, 1);
    miceLabels.CNO = CNOExperimentsExcel(1:2:end, 1);

    for clusterByIndex = 1:length(clusterBy)

        currClusterBy = clusterBy(clusterByIndex);
        currClustersCount = clustersCount(clusterByIndex);

        for clusterIndex = 1:currClustersCount

            for dayIndex = 1:daysCount

                for groupIndex = 1:length(groupsLabels)

                    currGroup = groupsLabels(groupIndex);
                    groupField = char(currGroup);
                    currExpCount = size(experiments.directories.(groupField), 1);
                    
                    for mouseIndex = 1:currExpCount

                        currDirectory = experiments.directories.(groupField)(mouseIndex, dayIndex);
                        
                        AllClustersData.(char(currClusterBy)).(char("cluster" + clusterIndex)).(char(daysLabels(dayIndex))).(groupField).eventsAmount(mouseIndex) = nan;
                        AllClustersData.(char(currClusterBy)).(char("cluster" + clusterIndex)).(char(daysLabels(dayIndex))).(groupField).eventsAmountNormalizedByTC(mouseIndex) = nan;
                        AllClustersData.(char(currClusterBy)).(char("cluster" + clusterIndex)).(char(daysLabels(dayIndex))).(groupField).eventsPercentage(mouseIndex) = nan;

                        if (currDirectory~="nan")
                            clusterByEvents = GetClusterPercentageAndCountPerExperiment (currDirectory, currClusterBy, clusterIndex);
                            AllClustersData.(char(currClusterBy)).(char("cluster" + clusterIndex)).(char(daysLabels(dayIndex))).(groupField).eventsAmount(mouseIndex) = clusterByEvents.amount;
                            AllClustersData.(char(currClusterBy)).(char("cluster" + clusterIndex)).(char(daysLabels(dayIndex))).(groupField).eventsAmountNormalizedByTC(mouseIndex) = clusterByEvents.amountNormalizedByTC;
                            AllClustersData.(char(currClusterBy)).(char("cluster" + clusterIndex)).(char(daysLabels(dayIndex))).(groupField).eventsPercentage(mouseIndex) = clusterByEvents.percentage;
                        end 

                    end

                end                    

            end % done all days for this specific cluster by the specific clustering type
            % now we are ready to create the first figure, save it, and
            % fill slide with it


            % how to save current open figure to Picture
            % https://www.mathworks.com/help/rptgen/ug/mlreportgen.ppt.picture-class.html
            CreateFigureForEventsClusterAndFillSlide(ppt, outputpath, daysLabels, groupsLabels, miceLabels, colorCode, AllClustersData, currClusterBy, clusterIndex, daysCount, colorCodeGradient);

        end

    end

    for dayIndex = 1:daysCount
            for groupIndex = 1:length(groupsLabels)
                currGroup = groupsLabels(groupIndex);
                groupField = char(currGroup);
                currExpCount = size(experiments.directories.(groupField), 1);
                
                for mouseIndex = 1:currExpCount

                    currDirectory = experiments.directories.(groupField)(mouseIndex, dayIndex);

                    AllClustersData.AllEvents.(char(daysLabels(dayIndex))).(groupField).eventsAmount(mouseIndex) = nan;
                    AllClustersData.AllEvents.(char(daysLabels(dayIndex))).(groupField).eventsAmountNormalizedByTC(mouseIndex) = nan;
                  
                    if (currDirectory~="nan")
                        expEvents = GetAllEventsPerExperiment(currDirectory);
                        AllClustersData.AllEvents.(char(daysLabels(dayIndex))).(groupField).eventsAmount(mouseIndex) = expEvents.amount;
                        AllClustersData.AllEvents.(char(daysLabels(dayIndex))).(groupField).eventsAmountNormalizedByTC(mouseIndex) = expEvents.eventsAmountNormalizedByTC;
                    end 
                end
            end
    end

    CreateFigureForAllEventsAndFillSlide(ppt, outputpath, daysLabels, groupsLabels, miceLabels, AllClustersData, daysCount, colorCodeGradient)


    

    
    close(ppt);
    save([fullfile(outputpath, '\ClustersData.mat')], 'AllClustersData');
    writetable(controlExperimentsExcelTable,fullfile(outputpath,controlPath));
    writetable(CNOExperimentsExcelTable,fullfile(outputpath,CNOPath));
   

    
end