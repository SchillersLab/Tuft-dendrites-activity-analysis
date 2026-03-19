function CompareSuccessRatesTwoGroupsBoxPlot
    
    close all; clc; clear;

    % Read data from the Excel file
    folderpath = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\Comparisons - SR\CNO local expert 2\';
    excel_file_path = fullfile(folderpath, 'CtrlVsCNOLocalSuccessRates.xlsx');
    data = xlsread(excel_file_path);
    grp1 = 'control';
    grp2 = 'Opto';
    
    % Extract the first and second columns (excluding the first row)
    column1 = data(:, 1);
    column2 = data(:, 2);
    
    % Create a box plot to compare the two columns
    f1 = figure;
    boxplot([column1, column2], 'Labels', {grp1, grp2});
    title(['Success Rates in Expert - ' grp1 ' vs ' grp2]);
    xlabel('Groups');
    ylabel('Success Rate');
    
    f2 = figure;
    boxplot([column1, column2], 'Labels', {grp1, grp2});
    % Add individual data points as dots inside the box plot
    hold on;
    scatter(ones(size(column1)), column1, 'Marker', 'o', 'MarkerFaceColor', 'b', 'MarkerEdgeColor', 'b', 'SizeData', 20);
    scatter(2 * ones(size(column2)), column2, 'Marker', 'o', 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'r', 'SizeData', 20);
    
    % Add lines between each pair of compared dots
    for i = 1:numel(column1)
        line([1, 2], [column1(i), column2(i)], 'Color', 'k', 'LineStyle', '--');
    end
    
    hold off;
    
    % Add title and axis labels
    title(['Success Rates in Expert - ' grp1 ' vs ' grp2]);
    xlabel('Groups');
    ylabel('Success Rate');
    
    
    % Show the plot
    legend('hide');
    
    % Perform Wilcoxon rank-sum test (Mann-Whitney U test)
    [p_value, ~, stats] = ranksum(column1, column2);
    
    % Display the p-value
    fprintf('Wilcoxon rank-sum test p-value: %.4f\n', p_value);
    
    % Determine if there are significant differences between the two groups
    alpha = 0.05; % Set the significance level (commonly chosen as 0.05)
    if p_value < alpha
        disp('There is a significant difference between the two groups.');
    else
        disp('There is no significant difference between the two groups.');
    end
    
    mysave(f1, [folderpath, '/comparison_noDataLabels']);
    mysave(f2, [folderpath, '/comparison_DataLabels']);
    save([folderpath, '\pval.mat'], 'p_value');
    
    close all;
end
