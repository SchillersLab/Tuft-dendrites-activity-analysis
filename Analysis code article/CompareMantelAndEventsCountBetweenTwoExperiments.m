function CompareMantelAndEventsCountBetweenTwoExperiments
    
    directory_main = 'E:\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\CT94\'
    directory_control = '23_05_01 HR tuft 1. control - right field\Analysis\N1\Structural_VS_Functional\03.10.2022\Run3';
    directory_CNO = '23_05_01 HR tuft 2. CNO - right field\Analysis\N1\Structural_VS_Functional\03.10.2022\Run3';
    
    directory_control = fullfile(directory_main, directory_control);
    directory_CNO = fullfile(directory_main, directory_CNO);
    eventsExcel = 'HistogramEventsClusterSummary.csv';

    % Load the CSV files
    control_data = readtable(fullfile(directory_control, 'HistogramEventsClusterSummary.csv'));
    CNO_data = readtable(fullfile(directory_CNO, 'HistogramEventsClusterSummary.csv'));

    % Load the CSV files
    control_data = readtable(fullfile(directory_control, eventsExcel));
    CNO_data = readtable(fullfile(directory_CNO, eventsExcel));

    % Extract the eventsByH data
    control_events = control_data{:, 'ByHValue'};
    CNO_events = CNO_data{:, 'ByHValue'};
    
    % Add the sum of the rows to the events arrays
    control_events = [control_events; sum(control_events)];
    CNO_events = [CNO_events; sum(CNO_events)];

    figure;
    hold on;

    % Loop over the rows of the data
  colors = [0.6350 0.0780 0.1840; 0.4660 0.6740 0.1880; 0.4940 0.1840 0.5560; 0.9290 0.6940 0.1250; 0 0.4470 0.7410];

     for row = 1:5
          plot([1, 2], [control_events(row), CNO_events(row)], 'Color', colors(row, :), 'LineWidth', 1);
     end
     legend({'Cluster 1', 'Cluster 2', 'Cluster 3', 'Cluster 4', 'All'}, 'Location', 'Northwest');
     
     
    for row = 1:5
    % Plot the control data
    plot(1, control_events(row), 'o', 'LineWidth', 1, 'MarkerSize', 6, 'MarkerFaceColor', colors(row, :));

    % Plot the CNO data
    plot(2, CNO_events(row), 'o', 'LineWidth', 1, 'MarkerSize', 6, 'MarkerFaceColor', colors(row, :));

    end

    hold off;

    % Set the title and axis labels
    title('Events comparison between control and CNO');
    xlabel('Group');
    ylabel('Events by H');

    % Set the x-axis tick labels
    set(gca, 'XTick', [1, 2], 'XTickLabel', {'Control', 'CNO'});
end