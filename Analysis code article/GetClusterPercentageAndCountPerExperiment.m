function [clusterByEvents] = GetClusterPercentageAndCountPerExperiment (expdirectory, clusterBy, clusterIndex)
    
    % Grab the data from each experiment directory.
    % The file name in each directory is 'HistogramEventsClusterSummary.csv'
    % Note that since it's a CSV file, we can't read the data with
    % load(...) but rather we use readtable(...) similarly to Excel files.
    clustersAmountEvents = readtable(fullfile(expdirectory, "HistogramEventsClusterSummary.csv"));
    clusterAmountEventsMatrix = table2array(clustersAmountEvents);

    allEvents = sum(clusterAmountEventsMatrix(:,2));
    trialsCount = Utils.CalculateTrialsPerExperiment(expdirectory);

    if clusterBy == "ByH"

        % this returns a matrix: each row is a cluster, 2nd col is ByH, 3rd
        % col is ByP
        clusterByEvents.amount = clusterAmountEventsMatrix(clusterIndex,2); 
        % same as amount but normalized by trial count
        clusterByEvents.amountNormalizedByTC = clusterByEvents.amount / trialsCount;
        % same as previous but each cell contains %events out of all events
        clusterByEvents.percentage = clusterByEvents.amount / allEvents;

    elseif clusterBy == "ByP"
        
        clusterByEvents.amount = clusterAmountEventsMatrix(clusterIndex,3); 
        % same as amount but normalized by trial count
        clusterByEvents.amountNormalizedByTC = clusterByEvents.amount / trialsCount;
        % same as previous but each cell contains %events out of all events
        clusterByEvents.percentage = clusterByEvents.amount / allEvents;

    else % clusterBy == "ByPercentageThreshold";
        
        % the following line returns an array with 5 indexes, each is the
        % events for each cluster in clustering by percentage threshold
        clusterByThrPercentageEventsAmount = GetEventsPerClusterThresholdPercentage(expdirectory);
        clusterByEvents.amount = clusterByThrPercentageEventsAmount(clusterIndex);
        clusterByEvents.amountNormalizedByTC = clusterByEvents.amount / trialsCount;
        clusterByEvents.percentage = clusterByEvents.amount / allEvents;

    end


end