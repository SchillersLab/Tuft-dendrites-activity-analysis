function [expEvents] = GetAllEventsPerExperiment (expdirectory)
    
    % Grab the data from each experiment directory.
    % The file name in each directory is 'HistogramEventsClusterSummary.csv'
    % Note that since it's a CSV file, we can't read the data with
    % load(...) but rather we use readtable(...) similarly to Excel files.
    clustersAmountEvents = readtable(fullfile(expdirectory, "HistogramEventsClusterSummary.csv"));
    clusterAmountEventsMatrix = table2array(clustersAmountEvents);

    expEvents.amount = sum(clusterAmountEventsMatrix(:,2));
    trialsCount = Utils.CalculateTrialsPerExperiment(expdirectory);
    expEvents.eventsAmountNormalizedByTC = expEvents.amount/trialsCount;
 

end