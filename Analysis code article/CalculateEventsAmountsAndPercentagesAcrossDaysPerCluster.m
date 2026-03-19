% experimentDirectories has a directory name for each experiment.
function CalculateEventsAmountsAndPercentagesAcrossDaysPerCluster(experimentsDirectories, experimentsDates, experimentsLabels, outputpath)
    % Grab the data from each experiment directory.
    % The file name in each directory is 'HistogramEventsClusterSummary.csv'
    % Note that since it's a CSV file, we can't read the data with
    % load(...) but rather we use readtable(...) similarly to Excel files.
    for i = 1:size(experimentsDirectories, 1)
        clustersAmountEvents = readtable(fullfile(experimentsDirectories(i), "HistogramEventsClusterSummary.csv"));
        clusterAmountEventsMatrix = table2array(clustersAmountEvents);

        allEventsArray(i) = sum(clusterAmountEventsMatrix(:,2));
        trialsCount(i) = Utils.CalculateTrialsPerExperiment(experimentsDirectories(i));
        allEventsArrayNormalizedByTrialCount(i) = allEventsArray(i)/Utils.CalculateTrialsPerExperiment(experimentsDirectories(i));

        % for clustering by H, we have a matrix: cols are clusters, rows
        % are experiments days, in each cell we have the #events
        clusterByHEventsAmountMatrix(i, :) = clusterAmountEventsMatrix(:,2); 
        % same as amount but normalized by trial count
        clusterByHEventsAmountNormalizedByTCMatrix(i, :) = clusterByHEventsAmountMatrix(i, :) / trialsCount(i); 
        % same as previous but each cell contains %events out of all events
        clusterByHEventsPercentageMatrix(i, :) = clusterByHEventsAmountMatrix (i, :) / allEventsArray(i);
        
        % same but for clustering by P
        clusterByPEventsAmountMatrix(i, :) = clusterAmountEventsMatrix(:,3); 
        clusterByPEventsAmountNormalizedByTCMatrix(i, :) = clusterByPEventsAmountMatrix(i, :) / trialsCount(i); 
        clusterByPEventsPercentageMatrix(i, :) = clusterByPEventsAmountMatrix (i, :) / allEventsArray(i);

        % same but for clustering by threshold percentage
        clusterByThrPercentageEventsAmountMatrix (i, :) = GetEventsPerClusterThresholdPercentage(experimentsDirectories(i));
        clusterByThrPercentageEventsAmountNormalizedByTCMatrix(i, :) = clusterByThrPercentageEventsAmountMatrix(i, :) / trialsCount(i); 
        clusterByThrPercentageEventsPercentageMatrix (i, :) = clusterByThrPercentageEventsAmountMatrix (i, :) / allEventsArray(i);

        
    end

    save([sprintf(outputpath, '/eventsAmountsAndPercentagesClusters.mat')], 'clustersAmountEvents', 'clusterAmountEventsMatrix', ...
        'clusterByHEventsAmountMatrix', 'clusterByHEventsPercentageMatrix', 'clusterByPEventsAmountMatrix', ...
        'clusterByPEventsPercentageMatrix', 'clusterByThrPercentageEventsAmountMatrix', 'clusterByThrPercentageEventsPercentageMatrix', ...
        'allEventsArray', 'allEventsArrayNormalizedByTrialCount');

    % figures
    
    % events total across days
    f1 = figure; hold on;
    plot (allEventsArray);
    xticks(1:length(experimentsDates));
    xticklabels(experimentsDates);
    title('Total Events Amounts Across Days');
    ylabel('Total Events');
    ylim([0 max(allEventsArray)+10]);
    mysave(f1, [outputpath, '/TotalEventsAmountsAcrossDays']);
    hold off

    % events total across days normalized by trial count
    f2 = figure; hold on;
    plot (allEventsArrayNormalizedByTrialCount);
    xticks(1:length(experimentsDates));
    xticklabels(experimentsDates);
    title('Total Events Amounts Across Days normalized by trial count');
    ylabel('Events Per Trial');
    mysave(f2, [outputpath, '/TotalEventsAmountsAcrossDaysNormalizedByTC']);
    
    % events by clusters for byH and byP (4 clusters)
    for i=1:size(clusterByHEventsAmountMatrix, 2)

        outputpathH = fullfile(outputpath, '/ByH');
        outputpathP = fullfile(outputpath, '/ByP');

        ylimUpH = max(clusterByHEventsAmountMatrix(:))*1.1;
        ylimDownH = min(clusterByHEventsAmountMatrix(:))*0.9;
        ylimH = [ylimDownH ylimUpH];

        % y-axis limit suitable to the normalized by trial count figures
        ylimUpH_NorTC = max(clusterByHEventsAmountNormalizedByTCMatrix(:))*1.1;
        ylimDownH_NorTC = min(clusterByHEventsAmountNormalizedByTCMatrix(:))*0.9;
        ylimH_NorTC = [ylimDownH_NorTC ylimUpH_NorTC];

        ylimUpP = max(clusterByPEventsAmountMatrix(:))*1.1;
        ylimDownP = min(clusterByPEventsAmountMatrix(:))*0.9;
        ylimP = [ylimDownP ylimUpP];

        ylimUpP_NorTC = max(clusterByPEventsAmountNormalizedByTCMatrix(:))*1.1;
        ylimDownP_NorTC = min(clusterByPEventsAmountNormalizedByTCMatrix(:))*0.9;
        ylimP_NorTC = [ylimDownP_NorTC ylimUpP_NorTC];

        
        titleS = ['/TotalEventsCluster', num2str(i) , '_ByH'];
        Utils.PlotFigureWithDates (experimentsDates, clusterByHEventsAmountMatrix(:,i), ...
            ylimH, sprintf('Total Events For Cluster %d - Clustering by H', i), titleS , outputpathH);

        titleS = ['/TotalEventsNormalizedByTCCluster', num2str(i) , '_ByH'];
        Utils.PlotFigureWithDates (experimentsDates, clusterByHEventsAmountNormalizedByTCMatrix(:,i), ...
            ylimH_NorTC, sprintf('Total Events For Cluster %d Normalized by TC - Clustering by H', i), titleS , outputpathH);

        titleS = ['/PercentageEventsCluster', num2str(i) , '_ByH'];
        Utils.PlotFigureWithDates (experimentsDates, clusterByHEventsPercentageMatrix(:,i), ...
            nan, sprintf('Percentage of Events For Cluster %d - Clustering by H', i), titleS , outputpathH);

        titleS = ['/TotalEventsCluster', num2str(i) , '_ByP'];
        Utils.PlotFigureWithDates (experimentsDates, clusterByPEventsAmountMatrix(:,i), ...
            ylimP, sprintf('Total Events For Cluster %d - Clustering by P', i), titleS , outputpathP);

        titleS = ['/TotalEventsNormalizedByTCCluster', num2str(i) , '_ByP'];
        Utils.PlotFigureWithDates (experimentsDates, clusterByPEventsAmountNormalizedByTCMatrix(:,i), ...
            ylimP_NorTC, sprintf('Total Events For Cluster %d Normalized by TC - Clustering by P', i), titleS , outputpathP);

        titleS = ['/PercentageEventsCluster', num2str(i) , '_ByP'];
        Utils.PlotFigureWithDates (experimentsDates, clusterByPEventsPercentageMatrix(:,i), ...
            nan, sprintf('Percentage of Events For Cluster %d - Clustering by P', i), titleS , outputpathP);

        outputpathH_noYlim = fullfile(outputpath, '/ByH/No ylimit');
        outputpathP_noYlim = fullfile(outputpath, '/ByP/No ylimit');

        ylimUpH_noYlim = max(clusterByHEventsAmountMatrix(:,i))*1.1;
        ylimDownH_noYlim = min(clusterByHEventsAmountMatrix(:,i))*0.9;
        ylimH_noYlim = [ylimDownH_noYlim ylimUpH_noYlim];

        ylimUpP_noYlim = max(clusterByPEventsAmountMatrix(:,i))*1.1;
        ylimDownP_noYlim = min(clusterByPEventsAmountMatrix(:,i))*0.9;
        ylimP_noYlim = [ylimDownP_noYlim ylimUpP_noYlim];

        ylimUpThrP_noYlim = max(clusterByPEventsAmountMatrix(:,i))*1.1;
        ylimDownThrP_noYlim = min(clusterByPEventsAmountMatrix(:,i))*0.9;
        ylimThrP_noYlim = [ylimDownThrP_noYlim ylimUpThrP_noYlim];

        titleS = ['/TotalEventsCluster', num2str(i) , '_ByH'];
        Utils.PlotFigureWithDates (experimentsDates, clusterByHEventsAmountMatrix(:,i), ...
            ylimH_noYlim, sprintf('Total Events For Cluster %d - Clustering by H', i), titleS , outputpathH_noYlim);
        
        ylimit = [min(clusterByHEventsPercentageMatrix(:,i))*0.9 max(clusterByHEventsPercentageMatrix(:,i))*1.1];
        titleS = ['/PercentageEventsCluster', num2str(i) , '_ByH'];
        Utils.PlotFigureWithDates (experimentsDates, clusterByHEventsPercentageMatrix(:,i), ...
            ylimit, sprintf('Percentage of Events For Cluster %d - Clustering by H', i), titleS , outputpathH_noYlim);

        titleS = ['/TotalEventsCluster', num2str(i) , '_ByP'];
        Utils.PlotFigureWithDates (experimentsDates, clusterByPEventsAmountMatrix(:,i), ...
            ylimP_noYlim, sprintf('Total Events For Cluster %d - Clustering by P', i), titleS , outputpathP_noYlim);

        ylimit = [min(clusterByPEventsPercentageMatrix(:,i))*0.9 max(clusterByPEventsPercentageMatrix(:,i))*1.1];
        titleS = ['/PercentageEventsCluster', num2str(i) , '_ByP'];
        Utils.PlotFigureWithDates (experimentsDates, clusterByPEventsPercentageMatrix(:,i), ...
            ylimit, sprintf('Percentage of Events For Cluster %d - Clustering by P', i), titleS , outputpathP_noYlim);

        
    end

    % events by clusters for byThresholdPercentage (5 clusters)

    for i=1:size(clusterByThrPercentageEventsAmountMatrix, 2)
        outputpathThrP = fullfile(outputpath, '/ByPrecentageThreshold'); 

        ylimUpThrP = max(clusterByThrPercentageEventsAmountMatrix(:))*1.1;
        ylimDownThrP = min(clusterByThrPercentageEventsAmountMatrix(:))*0.9;
        ylimThrP = [ylimDownThrP ylimUpThrP];

        ylimUpThrP_NorTC = max(clusterByThrPercentageEventsAmountNormalizedByTCMatrix(:))*1.1;
        ylimDownThrP_NorTC = min(clusterByThrPercentageEventsAmountNormalizedByTCMatrix(:))*0.9;
        ylimThrP_NorTC = [ylimDownThrP_NorTC ylimUpThrP_NorTC];

        titleS = ['/TotalEventsCluster', num2str(i) , '_ByThrP'];
        Utils.PlotFigureWithDates (experimentsDates, clusterByThrPercentageEventsAmountMatrix(:,i), ...
            ylimThrP, sprintf('Total Events For Cluster %d - Clustering by Threshold Percentage', i), titleS , outputpathThrP);

        titleS = ['/TotalEventsNormalizedByTCCluster', num2str(i) , '_ByThrP'];
        Utils.PlotFigureWithDates (experimentsDates, clusterByThrPercentageEventsAmountNormalizedByTCMatrix(:,i), ...
            ylimThrP_NorTC, sprintf('Total Events For Cluster %d Normalized by TC - Clustering by Threshold Percentage', i), titleS , outputpathThrP);

        titleS = ['/PercentageEventsCluster', num2str(i) , '_ByThrP'];
        Utils.PlotFigureWithDates (experimentsDates, clusterByThrPercentageEventsPercentageMatrix(:,i), ...
            nan, sprintf('Percentage of Events For Cluster %d - Clustering by Threshold Percentage', i), titleS , outputpathThrP);

        outputpathThrP_noYlim = fullfile(outputpath, '/ByPrecentageThreshold/No ylimit');

       titleS = ['/TotalEventsCluster', num2str(i) , '_ByThrP'];
        Utils.PlotFigureWithDates (experimentsDates, clusterByThrPercentageEventsAmountMatrix(:,i), ...
            ylimThrP_noYlim, sprintf('Total Events For Cluster %d - Clustering by Threshold Percentage', i), titleS , outputpathThrP_noYlim);

        ylimit = [min(clusterByThrPercentageEventsPercentageMatrix(:,i))*0.9 max(clusterByThrPercentageEventsPercentageMatrix(:,i))*1.1];
        titleS = ['/PercentageEventsCluster', num2str(i) , '_ByThrP'];
        Utils.PlotFigureWithDates (experimentsDates, clusterByThrPercentageEventsPercentageMatrix(:,i), ...
            ylimit, sprintf('Percentage of Events For Cluster %d - Clustering by Threshold Percentage', i), titleS , outputpathThrP_noYlim);

    end

    close all;

end
