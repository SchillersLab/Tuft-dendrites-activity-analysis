function plotROIActivityTrends(roiMatrix)
    % Ensure input is valid
    if isempty(roiMatrix)
        error('Input matrix is empty.');
    end
    
    % Compute the difference in activity between stages
    diffMiddleToBeginner = roiMatrix(:, 2) - roiMatrix(:, 1); % Middle vs. Beginner
    diffExpertToMiddle = roiMatrix(:, 3) - roiMatrix(:, 2); % Expert vs. Middle
    diffExpertToBeginner = roiMatrix(:, 3) - roiMatrix(:, 1); % Expert vs. Beginner

    % Classify as increased (positive) or decreased (negative) for each comparison
    increasedBeginnerToMiddle = sum(diffMiddleToBeginner > 0) / length(diffMiddleToBeginner) * 100;
    decreasedBeginnerToMiddle = sum(diffMiddleToBeginner < 0) / length(diffMiddleToBeginner) * 100;
    
    increasedMiddleToExpert = sum(diffExpertToMiddle > 0) / length(diffExpertToMiddle) * 100;
    decreasedMiddleToExpert = sum(diffExpertToMiddle < 0) / length(diffExpertToMiddle) * 100;
    
    increasedBeginnerToExpert = sum(diffExpertToBeginner > 0) / length(diffExpertToBeginner) * 100;
    decreasedBeginnerToExpert = sum(diffExpertToBeginner < 0) / length(diffExpertToBeginner) * 100;

    % Display Results
    fprintf('Percentage of ROIs that increased from Beginner to Middle: %.2f%%\n', increasedBeginnerToMiddle);
    fprintf('Percentage of ROIs that decreased from Beginner to Middle: %.2f%%\n', decreasedBeginnerToMiddle);
    fprintf('Percentage of ROIs that increased from Middle to Expert: %.2f%%\n', increasedMiddleToExpert);
    fprintf('Percentage of ROIs that decreased from Middle to Expert: %.2f%%\n', decreasedMiddleToExpert);
    fprintf('Percentage of ROIs that increased from Beginner to Expert: %.2f%%\n', increasedBeginnerToExpert);
    fprintf('Percentage of ROIs that decreased from Beginner to Expert: %.2f%%\n', decreasedBeginnerToExpert);
    
    % Plotting the results

    % Create a bar plot showing percentage of increased vs decreased ROIs for each comparison
    figure;
    subplot(1, 2, 1); % First plot: Percentage increase/decrease for each comparison
    bar([increasedBeginnerToMiddle, decreasedBeginnerToMiddle; 
         increasedMiddleToExpert, decreasedMiddleToExpert; 
         increasedBeginnerToExpert, decreasedBeginnerToExpert], 'grouped');
    set(gca, 'XTickLabel', {'Beginner to Middle', 'Middle to Expert', 'Expert to Beginner'});
    xlabel('Comparison');
    ylabel('Percentage of ROIs');
    title('Percentage of Increased vs Decreased Activity');
    legend({'Increased', 'Decreased'}, 'Location', 'Best');
    grid on;
    
    % Plot individual ROI activity trends across stages
    subplot(1, 2, 2); % Second plot: ROI activity across stages
    hold on;
    for i = 1:size(roiMatrix, 1)
        plot(1:3, roiMatrix(i, :), '-k'); % Black line for each ROI's trend
    end
    xlabel('Learning Stage');
    ylabel('Amplitude');
    title('ROI Activity Trends Across Learning Stages');
    set(gca, 'XTick', 1:3, 'XTickLabel', {'Beginner', 'Middle', 'Expert'});
    hold off;
    grid on;
end
