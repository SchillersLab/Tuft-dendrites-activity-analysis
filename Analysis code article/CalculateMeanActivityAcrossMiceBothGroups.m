function CalculateMeanActivityAcrossMice

%     excelPathControl = '\\192.114.20.109\e\Maisan\2ph experiments\Analysis\Average Activity Analysis\Control mice.xlsx';
%     excelPathCNO = '\\192.114.20.109\e\Maisan\2ph experiments\Analysis\Average Activity Analysis\CNO mice.xlsx';
%     theFilesExcel = dir(excelPathControl);

    excelPathControl = "\\192.114.20.109\e\Maisan\2ph experiments\Analysis\Average Activity Analysis\Control mice - with baseline.xlsx";
    excelPathCNO = "\\192.114.20.109\e\Maisan\2ph experiments\Analysis\Average Activity Analysis\CNO mice without CT47 with CT49- with baseline.xlsx";
    savepath = "\\192.114.20.109\e\Maisan\2ph experiments\Analysis\Average Activity Analysis\Run33 - day0,4,9 test";
        
        theFilesExcelControl = dir(excelPathControl);
        fullFileNameExcelControl = fullfile(theFilesExcelControl(1).folder, theFilesExcelControl(1).name);
        
        fprintf(1, 'Now reading %s\n', fullFileNameExcelControl);
        experimentsExcelControl = readtable(fullFileNameExcelControl); 
        
           
        directoriesDay1Control = string(table2array(experimentsExcelControl(:,2)));
        directoriesDay2Control = string(table2array(experimentsExcelControl(:,3)));
        directoriesDay3Control = string(table2array(experimentsExcelControl(:,4)));
        directoriesAllControl = [directoriesDay1Control directoriesDay2Control directoriesDay3Control];

        theFilesExcelCNO = dir(excelPathCNO);
        fullFileNameExcelCNO = fullfile(theFilesExcelCNO(1).folder, theFilesExcelCNO(1).name);
        
        fprintf(1, 'Now reading %s\n', fullFileNameExcelCNO);
        experimentsExcelCNO = readtable(fullFileNameExcelCNO); 
        
           
        directoriesDay1CNO = string(table2array(experimentsExcelCNO(:,2)));
        directoriesDay2CNO = string(table2array(experimentsExcelCNO(:,3)));
        directoriesDay3CNO = string(table2array(experimentsExcelCNO(:,4)));
        directoriesAllCNO = [directoriesDay1CNO directoriesDay2CNO directoriesDay3CNO];


        excelPathControlSR = "\\192.114.20.109\e\Maisan\2ph experiments\Analysis\Average Activity Analysis\Control mice SR.xlsx";
        excelPathCNOSR = "\\192.114.20.109\e\Maisan\2ph experiments\Analysis\Average Activity Analysis\CNO mice SR.xlsx";

        theFilesExcelControl = dir(excelPathControlSR);
        fullFileNameExcelControl = fullfile(theFilesExcelControl(1).folder, theFilesExcelControl(1).name);
        
        fprintf(1, 'Now reading %s\n', fullFileNameExcelControl);
        successRatesControl = readtable(fullFileNameExcelControl); 
        
           
        SRDay1Control = str2double(string(table2array(successRatesControl(:,2))));
        SRDay2Control = str2double(string(table2array(successRatesControl(:,3))));
        SRDay3Control = str2double(string(table2array(successRatesControl(:,4))));
        SRAllControl = [SRDay1Control SRDay2Control SRDay3Control];

        theFilesExcelCNO = dir(excelPathCNOSR);
        fullFileNameExcelCNO = fullfile(theFilesExcelCNO(1).folder, theFilesExcelCNO(1).name);
        
        fprintf(1, 'Now reading %s\n', fullFileNameExcelCNO);
        successRatesCNO = readtable(fullFileNameExcelCNO); 
        
           
        SRDay1CNO = str2double(string(table2array(successRatesControl(:,2))));
        SRDay2CNO = str2double(string(table2array(successRatesControl(:,3))));
        SRDay3CNO = str2double(string(table2array(successRatesControl(:,4))));
        SRAllCNO = [SRDay1CNO SRDay2CNO SRDay3CNO];

        
        daysCount = 3;
        miceCountControl = size(directoriesDay1Control, 1);
        miceCountCNO = size(directoriesDay1CNO, 1);
        imagingFrequency = 360;
        
        averageActivityForAllMiceAllDays3DMatrixControl = zeros(miceCountControl, daysCount, imagingFrequency);
        averageActivityForAllMiceAllDays3DMatrixCNO = zeros(miceCountCNO, daysCount, imagingFrequency);

        titles = ["Average activity - beginner mouse" "Average activity - middle/CNO" "Average activity advanced mouse"];
        labelsSave = ["day1" "day4" "day9"];
        
        range = (120:180);
        maxBetweenRangeControl = zeros(miceCountControl, daysCount);
        meanBetweenRangeControl = zeros(miceCountControl, daysCount);
        maxBetweenRangeControl_MinusBaseline = zeros(miceCountControl, daysCount);
        meanBetweenRangeControl_MinusBaseline = zeros(miceCountControl, daysCount);

        maxBetweenRangeCNO = zeros(miceCountCNO, daysCount);
        meanBetweenRangeCNO = zeros(miceCountCNO, daysCount);
        maxBetweenRangeCNO_MinusBaseline = zeros(miceCountCNO, daysCount);
        meanBetweenRangeCNO_MinusBaseline = zeros(miceCountCNO, daysCount);

        rangeToMinus = (1:119);

        p_max = zeros(1,daysCount);
        h_max = zeros(1,daysCount);
        p_max_MinusBaseline = zeros(1,daysCount);
        h_max_MinusBaseline = zeros(1,daysCount);
        p_max_median = zeros(1,daysCount);
        h_max_median = zeros(1,daysCount);
        p_mean = zeros(1,daysCount);
        h_mean = zeros(1,daysCount);
        p_mean_MinusBaseline = zeros(1,daysCount);
        h_mean_MinusBaseline = zeros(1,daysCount);


        all_mice_control={};
        all_mice_CNO={};

        for dayIndex=1:daysCount
            
            averageActivityForAllMiceControl = zeros(miceCountControl, imagingFrequency);
            averageActivityForAllMiceControl_MinusBaseline = zeros(miceCountControl, imagingFrequency);
          
            for mouseIndex = 1:miceCountControl
                try mouse=all_mice_control{mouseIndex};
                catch
                    sprintf('new')
                end

                folderCurr = directoriesAllControl(mouseIndex, dayIndex);
                allAveragesLoaded = load(fullfile(folderCurr, "\AveragesData.mat"));
                averageActivityForAllMiceControl(mouseIndex, :) = allAveragesLoaded.avgActivity;
                averageActivityForAllMiceAllDays3DMatrixControl(mouseIndex, dayIndex, :) = allAveragesLoaded.avgActivity;
                getRangeToCheck = averageActivityForAllMiceControl(mouseIndex,range);
                maxBetweenRangeControl(mouseIndex, dayIndex) = max(getRangeToCheck);
                meanBetweenRangeControl(mouseIndex, dayIndex) = mean(getRangeToCheck);

                baselineToMinus = mean(averageActivityForAllMiceControl(mouseIndex, rangeToMinus));
                averageActivityForAllMiceControl_MinusBaseline(mouseIndex, :) = averageActivityForAllMiceControl(mouseIndex, :)-baselineToMinus;
                getRangeToCheck_MinusBaseline = averageActivityForAllMiceControl_MinusBaseline(mouseIndex,range);
                maxBetweenRangeControl_MinusBaseline(mouseIndex, dayIndex) = max(getRangeToCheck_MinusBaseline);
                meanBetweenRangeControl_MinusBaseline(mouseIndex, dayIndex) = mean(getRangeToCheck_MinusBaseline);


                activityForAllTrials = allAveragesLoaded.meanByTrials;
                SFIndexesForAllTrials = allAveragesLoaded.SFIndexes;
                mouse.day(dayIndex).activity= activityForAllTrials;
                mouse.day(dayIndex).behav= SFIndexesForAllTrials;

                all_mice_control{mouseIndex}=mouse;
                clear mouse 

            end

            averageActivityForAllMiceCNO = zeros(miceCountCNO, imagingFrequency);
            averageActivityForAllMiceCNO_MinusBaseline = zeros(miceCountCNO, imagingFrequency);

            for mouseIndex = 1:miceCountCNO
                try mouse=all_mice_CNO{mouseIndex};
                catch
                    sprintf('new')
                end
                folderCurr = directoriesAllCNO(mouseIndex, dayIndex);
                allAveragesLoaded = load(fullfile(folderCurr, "\AveragesData.mat"));
                averageActivityForAllMiceCNO(mouseIndex, :) = allAveragesLoaded.avgActivity;
                averageActivityForAllMiceAllDays3DMatrixCNO(mouseIndex, dayIndex, :) = allAveragesLoaded.avgActivity;
                getRangeToCheck = averageActivityForAllMiceCNO(mouseIndex,range);
                maxBetweenRangeCNO(mouseIndex, dayIndex) = max(getRangeToCheck);
                meanBetweenRangeCNO(mouseIndex, dayIndex) = mean(getRangeToCheck);


                baselineToMinus = mean(averageActivityForAllMiceCNO(mouseIndex, rangeToMinus));
                averageActivityForAllMiceCNO_MinusBaseline(mouseIndex, :) = averageActivityForAllMiceCNO(mouseIndex, :)-baselineToMinus;
                getRangeToCheck_MinusBaseline = averageActivityForAllMiceCNO_MinusBaseline(mouseIndex,range);
                maxBetweenRangeCNO_MinusBaseline(mouseIndex, dayIndex) = max(getRangeToCheck_MinusBaseline);
                meanBetweenRangeCNO_MinusBaseline(mouseIndex, dayIndex) = mean(getRangeToCheck_MinusBaseline);

                activityForAllTrials = allAveragesLoaded.meanByTrials;
                SFIndexesForAllTrials = allAveragesLoaded.SFIndexes;
                mouse.day(dayIndex).activity= activityForAllTrials;
                mouse.day(dayIndex).behav= SFIndexesForAllTrials;

                

                all_mice_CNO{mouseIndex}=mouse;
                clear mouse 
            end
           
            if dayIndex==3
                    day3CNO=averageActivityForAllMiceCNO_MinusBaseline;
            end
            if dayIndex==2
                day2Control=averageActivityForAllMiceControl_MinusBaseline;
            end


            % plot activities for averages normal
            savetitle = sprintf('/AverageActivity_%s',  labelsSave(dayIndex));
            plotFigureWithShadeBothGroups(averageActivityForAllMiceControl, miceCountControl, ...
                averageActivityForAllMiceCNO, miceCountCNO, imagingFrequency, titles(dayIndex), savepath, savetitle);

            % plot activities for averages minus the baseline
            savetitle__MinusBaseline = sprintf('/AverageActivity_MinusBaseline_%s',  labelsSave(dayIndex));
            plotFigureWithShadeBothGroups(averageActivityForAllMiceControl_MinusBaseline, miceCountControl, ...
                averageActivityForAllMiceCNO_MinusBaseline, miceCountCNO, ...
                imagingFrequency, titles(dayIndex), savepath, savetitle__MinusBaseline);

            close all;


            titlePlot = sprintf('Peak Activity between 4s-6s of movement - %s',  labelsSave(dayIndex));
            titleSave = sprintf('/PeakActivityBetween4s-6sOfMovement_%s',  labelsSave(dayIndex));

            [p_max(dayIndex),h_max(dayIndex)] = ranksum(maxBetweenRangeControl(:, dayIndex),maxBetweenRangeCNO(:, dayIndex));
            [p_max_MinusBaseline(dayIndex),h_max_MinusBaseline(dayIndex)] = ranksum(maxBetweenRangeControl_MinusBaseline(:, dayIndex),maxBetweenRangeCNO_MinusBaseline(:, dayIndex));
            [p_mean(dayIndex),h_mean(dayIndex)] = ranksum(meanBetweenRangeControl(:, dayIndex),meanBetweenRangeCNO(:, dayIndex));
            [p_mean_MinusBaseline(dayIndex),h_mean_MinusBaseline(dayIndex)] = ranksum(meanBetweenRangeControl_MinusBaseline(:, dayIndex),meanBetweenRangeCNO_MinusBaseline(:, dayIndex));

            plotComparisonBetweenMax(maxBetweenRangeControl(:, dayIndex), maxBetweenRangeCNO(:, dayIndex), miceCountControl, miceCountCNO, titlePlot, savepath, titleSave);
           
            close all;

                
        end

        % figure for comparison between max peak
        f1 = figure;
        y = [mean(maxBetweenRangeControl(:,1)) mean(maxBetweenRangeCNO(:,1)); mean(maxBetweenRangeControl(:,2)) mean(maxBetweenRangeCNO(:,2)); ...
        mean(maxBetweenRangeControl(:,3)) mean(maxBetweenRangeCNO(:,3))];
        bar(y); hold on;
        for i=1:3
            stdControl(i) = std(maxBetweenRangeControl(:,i))/sqrt(miceCountControl);
            stdCNO(i) = std(maxBetweenRangeCNO(:,i))/sqrt(miceCountCNO);
        
        end
        ystd = [stdControl(1) stdCNO(1); stdControl(2) stdCNO(2); stdControl(3) stdCNO(3)];        
        ngroups = size(y, 1);
        nbars = size(y, 2);
        % Calculating the width for each bar group
        % https://www.mathworks.com/matlabcentral/answers/438514-adding-error-bars-to-a-grouped-bar-plot
        groupwidth = min(0.8, nbars/(nbars + 1.5));
        for i = 1:nbars
            x = (1:ngroups) - groupwidth/2 + (2*i-1) * groupwidth / (2*nbars);
            errorbar(x, y(:,i), ystd(:,i), '.k');
        end
        title("Comparison between df/f peak between 4s-6s across 3 time points throughout learning - groups of mice");
        legend('Control', 'CNO');
        ylabel('df/f peak between 4s-6s');
        saveTitle = savepath + "\Max-PeakActivityBetween4s-6sOfMovement_All";
        mysave(f1, [convertStringsToChars(saveTitle)]);

        % figure for comparison between max peak minus baseline
        f1_MinusBaseline = figure;
        y = [mean(maxBetweenRangeControl_MinusBaseline(:,1)) mean(maxBetweenRangeCNO_MinusBaseline(:,1)); mean(maxBetweenRangeControl_MinusBaseline(:,2)) mean(maxBetweenRangeCNO_MinusBaseline(:,2)); ...
        mean(maxBetweenRangeControl_MinusBaseline(:,3)) mean(maxBetweenRangeCNO_MinusBaseline(:,3))];
        bar(y); hold on;
        for i=1:3
            stdControl_MinusBaseline(i) = std(maxBetweenRangeControl_MinusBaseline(:,i))/sqrt(miceCountControl);
            stdCNO_MinusBaseline(i) = std(maxBetweenRangeCNO_MinusBaseline(:,i))/sqrt(miceCountCNO);
        
        end
        ystd = [stdControl_MinusBaseline(1) stdCNO_MinusBaseline(1); stdControl_MinusBaseline(2) stdCNO_MinusBaseline(2); stdControl_MinusBaseline(3) stdCNO_MinusBaseline(3)];        
        ngroups = size(y, 1);
        nbars = size(y, 2);
        % Calculating the width for each bar group
        % https://www.mathworks.com/matlabcentral/answers/438514-adding-error-bars-to-a-grouped-bar-plot
        groupwidth = min(0.8, nbars/(nbars + 1.5));
        for i = 1:nbars
            x = (1:ngroups) - groupwidth/2 + (2*i-1) * groupwidth / (2*nbars);
            errorbar(x, y(:,i), ystd(:,i), '.k');
        end
        title("Comparison between df/f peak_MinusBaseline between 4s-6s across 3 time points throughout learning - groups of mice");
        legend('Control', 'CNO');
        ylabel('df/f peak between 4s-6s');
        saveTitle = savepath + "\Max_MinusBaseline-PeakActivityBetween4s-6sOfMovement_All";
        mysave(f1_MinusBaseline, [convertStringsToChars(saveTitle)]);
    

        % figure for comparison between max peak [median]
        f2 = figure;
        y = [median(maxBetweenRangeControl(:,1)) median(maxBetweenRangeCNO(:,1)); median(maxBetweenRangeControl(:,2)) median(maxBetweenRangeCNO(:,2)); ...
        median(maxBetweenRangeControl(:,3)) median(maxBetweenRangeCNO(:,3))];
        bar(y); hold on;
        for i=1:3
            stdControl(i) = std(maxBetweenRangeControl(:,i))/sqrt(miceCountControl);
            stdCNO(i) = std(maxBetweenRangeCNO(:,i))/sqrt(miceCountCNO);
        
        end
        ystd = [stdControl(1) stdCNO(1); stdControl(2) stdCNO(2); stdControl(3) stdCNO(3)];        
        ngroups = size(y, 1);
        nbars = size(y, 2);
        % Calculating the width for each bar group
        % https://www.mathworks.com/matlabcentral/answers/438514-adding-error-bars-to-a-grouped-bar-plot
        groupwidth = min(0.8, nbars/(nbars + 1.5));
        for i = 1:nbars
            x = (1:ngroups) - groupwidth/2 + (2*i-1) * groupwidth / (2*nbars);
            errorbar(x, y(:,i), ystd(:,i), '.k');
        end

        title("Comparison between df/f peak between 4s-6s across 3 time points throughout learning - groups of mice - median");
        legend('Control', 'CNO');
        ylabel('df/f peak between 4s-6s');
        saveTitle = savepath + "\Median-PeakActivityBetween4s-6sOfMovement_All";
        mysave(f2, [convertStringsToChars(saveTitle)]);

        % figure for comparison between mean of range
        f3 = figure;
        y = [mean(meanBetweenRangeControl(:,1)) mean(meanBetweenRangeCNO(:,1)); mean(meanBetweenRangeControl(:,2)) mean(meanBetweenRangeCNO(:,2)); ...
        mean(meanBetweenRangeControl(:,3)) mean(meanBetweenRangeCNO(:,3))];
        bar(y); hold on;
        for i=1:3
            stdControl(i) = std(meanBetweenRangeControl(:,i))/sqrt(miceCountControl);
            stdCNO(i) = std(meanBetweenRangeCNO(:,i))/sqrt(miceCountCNO);
        
        end
        ystd = [stdControl(1) stdCNO(1); stdControl(2) stdCNO(2); stdControl(3) stdCNO(3)];        
        ngroups = size(y, 1);
        nbars = size(y, 2);
        % Calculating the width for each bar group
        % https://www.mathworks.com/matlabcentral/answers/438514-adding-error-bars-to-a-grouped-bar-plot
        groupwidth = min(0.8, nbars/(nbars + 1.5));
        for i = 1:nbars
            x = (1:ngroups) - groupwidth/2 + (2*i-1) * groupwidth / (2*nbars);
            errorbar(x, y(:,i), ystd(:,i), '.k');
        end
        title("Comparison between df/f mean between 4s-6s across 3 time points throughout learning - groups of mice");
        legend('Control', 'CNO');
        ylabel('df/f mean between 4s-6s');
        saveTitle = savepath + "\MeanActivityBetween4s-6sOfMovement_All";
        mysave(f3, [convertStringsToChars(saveTitle)]);

        
         % figure for comparison between mean of range _minusbaseline
        f4 = figure;
        y = [mean(meanBetweenRangeControl_MinusBaseline(:,1)) mean(meanBetweenRangeCNO_MinusBaseline(:,1)); mean(meanBetweenRangeControl_MinusBaseline(:,2)) mean(meanBetweenRangeCNO_MinusBaseline(:,2)); ...
        mean(meanBetweenRangeControl_MinusBaseline(:,3)) mean(meanBetweenRangeCNO_MinusBaseline(:,3))];
        bar(y); hold on;
        for i=1:3
            stdControl(i) = std(meanBetweenRangeControl_MinusBaseline(:,i))/sqrt(miceCountControl);
            stdCNO(i) = std(meanBetweenRangeCNO_MinusBaseline(:,i))/sqrt(miceCountCNO);
        
        end
        ystd = [stdControl(1) stdCNO(1); stdControl(2) stdCNO(2); stdControl(3) stdCNO(3)];        
        ngroups = size(y, 1);
        nbars = size(y, 2);
        % Calculating the width for each bar group
        % https://www.mathworks.com/matlabcentral/answers/438514-adding-error-bars-to-a-grouped-bar-plot
        groupwidth = min(0.8, nbars/(nbars + 1.5));
        for i = 1:nbars
            x = (1:ngroups) - groupwidth/2 + (2*i-1) * groupwidth / (2*nbars);
            errorbar(x, y(:,i), ystd(:,i), '.k');
        end
        title("Comparison between df/f mean between 4s-6s across 3 time points throughout learning - groups of mice");
        legend('Control', 'CNO');
        ylabel('df/f mean between 4s-6s');
        saveTitle = savepath + "\MeanActivityBetween4s-6sOfMovement_MinusBaseline_All";
        mysave(f4, [convertStringsToChars(saveTitle)]);





        save([fullfile(savepath, '\ComparisonsData.mat')], 'experimentsExcelControl', 'experimentsExcelCNO', 'averageActivityForAllMiceAllDays3DMatrixControl', 'averageActivityForAllMiceAllDays3DMatrixCNO', ...
            'averageActivityForAllMiceControl', 'averageActivityForAllMiceCNO', 'maxBetweenRangeControl', ...
            'maxBetweenRangeCNO', 'p_max', 'h_max','p_mean', 'h_mean', 'p_max_MinusBaseline', ...
            'h_max_MinusBaseline', 'all_mice_control', 'all_mice_CNO', 'p_mean_MinusBaseline', 'h_mean_MinusBaseline');


        close all;

    end


  





