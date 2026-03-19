function CalculateMeanActivityAcrossControlAndCNOMice

    clear; close all;

    %% TO RUN ANALYSIS YOU ONLY NEED TO EDIT THIS PART
    % specificy the excel files from where we get the exp directories for
    % each group of mice
    controlPath = "Control mice - day1, 4, 9 without CT61.xlsx";
    CNOPath = "CNO mice - day1, 4, 9.xlsx";
    
    % extra comparisons file
    % it's a table with 
    % first col: group 1, "control" or "CNO"
    % second col: which day to compare from this group. if we are loading
    % days 1,4,9 for example, and we want to compare day 4, then we write 2
    % in this cell
    % 3rd col: which behavioral event to compare? from the behavioral
    % categories
    % 4th-6th cols: same but for the other group
    % 7th col: compare by, would be one of the following
    % "max" "mean" "AUC" "max_MinusBaseline" "mean_MinusBaseline" "AUC_MinusBaseline"
    extraComparisonsPath = "extra_comparisons.xlsx";

    % specificy the folder where the data will be saved in the main folder
    % "Average Activity Analysis"
    runnerName = "Run56 - testing new code";
    imagingFrequency = 360;
    imagingHz = 30;
    % the range to compare between the two groups, in frames
    % 120-180 is 4th-6th second
    comparisonRange = (120:180);
    rangeToMinus = (1:119);
    groupsCount = 2; % control and CNO
    behavioralCategories = ["allBehavioralEvents" "success" "failureTried" "failureNoMovement" "failureAll"];
   
    %% end

    excelPathTemp = "\\192.114.20.109\e\Maisan\2ph experiments\Analysis\Average Activity Analysis\";

    controlExcelPath = excelPathTemp + controlPath;
    CNOExcelPath = excelPathTemp + CNOPath;
    extraComparisonsPath  = excelPathTemp + extraComparisonsPath;
    savepath = excelPathTemp + runnerName;
    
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

    % getting the extra comparisons excel
    extraFilesExcel = dir(extraComparisonsPath);
    extraFullFileNameExcel = fullfile(extraFilesExcel(1).folder, extraFilesExcel(1).name);
    fprintf(1, 'Now reading %s\n', extraFullFileNameExcel);
    extraExperimentsExcelTable = readtable(extraFullFileNameExcel);

    allExperimentsDirectories.control = controlExperimentsExcel(:, 2:end);
    allExperimentsDirectories.CNO = CNOExperimentsExcel(:, 2:end);

    % same experiments count for control and CNO because we are comparing
    % between them
    experimentsDaysCount = size(controlExperimentsExcel, 2)-1;
    % getting the days labels from the table
    tableHeaders = controlExperimentsExcelTable.Properties.VariableNames;
    daysLabels = string(tableHeaders(2:end)); % first label is "mouse"

    titles = strings(1, experimentsDaysCount);
    for i = 1:experimentsDaysCount
        titles(i) = "Average activity - " + daysLabels(i);
    end
    
    miceCount.control = size(controlExperimentsExcel, 1);
    miceCount.CNO = size(CNOExperimentsExcel, 1);
 

    % creating a structure for control data and CNO data
    [rangeComparisons] = defineRangeComparisons(behavioralCategories, miceCount, experimentsDaysCount);

    % defining the pval and h of the comparisons for future use
    [p, h] = definePAndH(behavioralCategories, experimentsDaysCount);


     all_mice_control = {};
     all_mice_CNO = {};

     all_mice.control = {};
     all_mice.CNO = {};
    
     % defining the averageActivityForAllMice struct
     % for each group we will have the regular data and the minus_baseline
     % data
     % for each data we have a 3D matrix
     % 1- experiments
     % 2- mice
     % 3- imaging frequency
     averageActivityForAllMice = defineAverageActivityForAll(behavioralCategories, experimentsDaysCount, ...
         miceCount.control, miceCount.CNO, imagingFrequency);
     labelsGroups = ["control" "CNO"];
    
     for dayIndex = 1:experimentsDaysCount

        for groupIndex = 1:groupsCount

                currGroup = labelsGroups(groupIndex);
                currGroupCount = getfield(miceCount, currGroup);

                groupField = char(currGroup);
                groupField_MinusBaseline = char(currGroup + "_MinusBaseline");

                % getting all the directories for the current group
                getGroupDirectories = getfield(allExperimentsDirectories, currGroup);

                for mouseIndex = 1:currGroupCount
                    
                    % getting the specific directory for the specific mouse
                    % for the specific experiment day
                    folderCurr = string(getGroupDirectories(mouseIndex, dayIndex));

                    % fillAverageActivityForAllMice function
                    % for each mouse in each group in each experiment day
                    % it fills the following details
                    % **allAveragesLoaded** 
                    % has a lot of details two of which are:
                    % - meanByTrials which has a matrix with #trialsX#360
                    % frames (activity of all trials in each frame)
                    % - SFIndexesForAllTrials: #1X#trialCount
                    % 0 = failure, 1 = success, -1 = no move
                    % **averageActivityForAllMice**
                    % has 4 different fields: 
                    % control, control_MinusBaseline, CNO, CNO_MinusBaseline
                    % in each field: we have a 3D matrix with
                    % 1st: # experiments
                    % 2nd: # mice
                    % 3rd: # imaging frequency (360 frames)
                    % so basically the activity of all mice for all
                    % experiments in each imaging frame
                    % **rangeComparisons**
                    % has two fields: control and CNO
                    % for each field we have the different labels: max,
                    % mean, AUC, max_MinusBaseline, mean_MinusBaseline, AUC_MinusBaseline
                    % in each one we have a matrix: 
                    % rows: mice
                    % cols: experiment days
                    % in each cell we have the specific value based on the
                    % field from all mice, for example the max value of the
                    % first control mouse in the first experiment minus
                    % baseline will be in
                    % rangeComparisons.control.max_MinusBaseline(1, 1)
                    behaveField = behavioralCategories(1);
                    allAveragesLoaded = load(fullfile(folderCurr, "\AveragesData.mat"));
                    currentAverageActivity = allAveragesLoaded.avgActivity;
                    [averageActivityForAllMice, rangeComparisons] = fillAverageActivityForAllMice(currentAverageActivity, behaveField, averageActivityForAllMice, ...
                        groupField, groupField_MinusBaseline, rangeComparisons, rangeToMinus, ...
                        comparisonRange, mouseIndex, dayIndex);
                    
                     activityForAllTrials = allAveragesLoaded.meanByTrials;
                     SFIndexesForAllTrials = allAveragesLoaded.SFIndexes;

                    try mouse = all_mice.(groupField){mouseIndex};
                    catch
                            sprintf('new')
                    end

                    mouse.day(dayIndex).activity= activityForAllTrials;
                    mouse.day(dayIndex).behav= SFIndexesForAllTrials;
                    all_mice.(groupField){mouseIndex} = mouse;

                    if length(mouse.day(dayIndex).behav) ~= size(mouse.day(dayIndex).activity, 1)
                        errormsg = "mouse " + mouseIndex + " from " + labelsGroups(groupIndex) ...
                        + " group - experiment " + daysLabels(dayIndex) + " : behavioral events and activity don't match";
                        error(errormsg);
                    end
                    
                    % behave = 1: success
                    % behave = 0: failure (tried)
                    % behave = -1: failure (didn't try)
                    behaveOptions = [1, 0, -1];

                    for behaveIndex = 1:length(behaveOptions)
                        behaveEvents = mouse.day(dayIndex).behav;
                        relevantIndexes = find(behaveEvents == behaveOptions(behaveIndex));
                        averagesLoadedAllTrials = mouse.day(dayIndex).activity(relevantIndexes, :);
                        % the mean(.., 1, ...) to average each column
                        averagesLoadedMean = mean(averagesLoadedAllTrials, 1, 'omitnan');
                        behaveField = behavioralCategories(behaveIndex+1); % because the first one is for all events
                        [averageActivityForAllMice, rangeComparisons] = fillAverageActivityForAllMice(averagesLoadedMean, ...
                            behaveField, averageActivityForAllMice, groupField, groupField_MinusBaseline, rangeComparisons, ...
                            rangeToMinus, comparisonRange, mouseIndex, dayIndex);
                    end

                    % for failure tried and failure no movement
                    behaveEvents = mouse.day(dayIndex).behav;
                    relevantIndexes = find(behaveEvents <= 0); % 0: failure tried, -1: no move
                    averagesLoadedAllTrials = mouse.day(dayIndex).activity(relevantIndexes, :);
                    averagesLoadedMean = mean(averagesLoadedAllTrials, 'omitnan');
                    behaveField = "failureAll";
                    [averageActivityForAllMice, rangeComparisons] = fillAverageActivityForAllMice(averagesLoadedMean, ...
                        behaveField, averageActivityForAllMice, groupField, groupField_MinusBaseline, rangeComparisons, ...
                        rangeToMinus, comparisonRange, mouseIndex, dayIndex);

                clear mouse
                
                end % end of for for mice within group
                
        end % end of for for groups within experiment

        % plot activities for averages normal
        savetitle = sprintf('/AverageActivity_%s',  daysLabels(dayIndex));
        plotFigureWithShadeBothGroups(squeeze(averageActivityForAllMice.allBehavioralEvents.control(dayIndex,:,:)), miceCount.control, ...
                squeeze(averageActivityForAllMice.allBehavioralEvents.CNO(dayIndex,:,:)), miceCount.CNO, imagingFrequency, titles(dayIndex), savepath, savetitle);

        % plot activities for averages normal minus the baseline
        savetitle = sprintf('/AverageActivity_MinusBaseline_%s',  daysLabels(dayIndex));
        plotFigureWithShadeBothGroups(squeeze(averageActivityForAllMice.allBehavioralEvents.control_MinusBaseline(dayIndex,:,:)), miceCount.control, ...
                squeeze(averageActivityForAllMice.allBehavioralEvents.CNO_MinusBaseline(dayIndex,:,:)), miceCount.CNO, imagingFrequency, titles(dayIndex), savepath, savetitle);

        close all;

        % to get the p.max/mean/AUC/minusBaseline for all days
        [p, h] = calculatePAndHWilcoxon(p, h, dayIndex, rangeComparisons, behavioralCategories, miceCount);

        titlePlot = sprintf('Peak Activity between 4s-6s of movement - %s',  titles(dayIndex));
        titleSave = sprintf('/PeakActivityBetween4s-6sOfMovement_%s',  titles(dayIndex));
        plotComparisonBetweenMax(rangeComparisons.allBehavioralEvents.control.max(:, dayIndex), rangeComparisons.allBehavioralEvents.CNO.max(:, dayIndex), miceCount.control, miceCount.CNO, titlePlot, savepath, titleSave);
           
        close all;

     end % end of for for all experiments for both groups for all mice

     minComparisonRangeInSeconds = min(comparisonRange)/imagingHz;
     maxComparisonRangeInSeconds = max(comparisonRange)/imagingHz;
     rangeTextForSave = ["Between" + minComparisonRangeInSeconds + "s-" + maxComparisonRangeInSeconds + "sOfMovement_All"];
     rangeTextForTitle = ["between " + minComparisonRangeInSeconds + "s-" + maxComparisonRangeInSeconds + "s of movement for different days"];
     
     % figures for comparison between all the different comparison methods
     % seen in comparisonsFieldsAll parameter
     comparisonsFieldsAll = ["max" "mean" "AUC" "max_MinusBaseline" "mean_MinusBaseline" "AUC_MinusBaseline"];

     for behavioralIndex = 1:length(behavioralCategories)

         behavioralField = behavioralCategories(behavioralIndex);

         for comparisonFieldIndex = 1:length(comparisonsFieldsAll)
             comparisonField = comparisonsFieldsAll(comparisonFieldIndex);
             saveTitle = savepath + "\" + comparisonField + "-PeakActivity" + rangeTextForSave + "_" + behavioralField;
             plotTitle = "Comparison between df/f " + comparisonField + " " + rangeTextForTitle + " - " + behavioralField;
             ylabelPlot = "df/f " + comparisonField + " " + rangeTextForTitle;
             plotComparisonBarsForMultipleDays (rangeComparisons, experimentsDaysCount, ...
                saveTitle, plotTitle, ylabelPlot, behavioralField, comparisonField, labelsGroups, miceCount, daysLabels);
    
         end

         close all;
     end

    close all;

    % extra comparisons function if we want to compare between specific
    % days and not just across the same day between both groups. 
    % data will be loaded from an excel with the details mentioned above 
    % the extraExperimentsExcelTable
    extraComparisonsData = compareExtraDataAndPlotFigures(extraExperimentsExcelTable, averageActivityForAllMice, ...
        rangeComparisons, miceCount, imagingFrequency, daysLabels, savepath);
    
    close all; clear; clc;

    save([fullfile(savepath, '\ComparisonsData.mat')], 'CNOExperimentsExcelTable', 'controlExperimentsExcelTable', ...
        'allExperimentsDirectories', 'all_mice', 'all_mice_control', 'all_mice_CNO', 'averageActivityForAllMice', ...
        'comparisonRange', 'comparisonsFieldsAll', 'rangeComparisons', 'p', 'h', 'extraComparisonsData');
    writetable(controlExperimentsExcelTable,fullfile(savepath,controlPath));
    writetable(CNOExperimentsExcelTable,fullfile(savepath,CNOPath));
    writetable(extraExperimentsExcelTable,fullfile(savepath,extraComparisonsPath));
    


    

  
end




  





