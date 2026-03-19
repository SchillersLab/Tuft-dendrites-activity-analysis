function ANOVA_statisticsRUN


    % can be used to do ANOVA on matrices where each col is a learning
    % stage and each row is a mouse
    % here the data is for the same mouse (each row)
    % to compare *trends*
    % inpu: just load the workspace and then decide which matrix we want to
    % check ANOVA for


    % Assume AvgPerMousePerDay_matrix is an NxM matrix (N mice, M stages)
    % Assume experimentsLabels is a 1xM cell array with stage names
    
    numStages = size(feature_AvgAllGrabsCount_AfterTone_PerTrialPerExpMatrix, 2);
    T = array2table(feature_AvgAllGrabsCount_AfterTone_PerTrialPerExpMatrix, 'VariableNames', experimentsLabels);
    
    % Define within-subject factors (learning stages)
    Meas = table(experimentsLabels', 'VariableNames', {'Stage'});
    
    % Fit repeated-measures model
    rm = fitrm(T, sprintf('%s-%s~1', experimentsLabels{1}, experimentsLabels{end}), 'WithinDesign', Meas);
    
    % Run repeated-measures ANOVA
    ranovatbl = ranova(rm);
    disp(ranovatbl)
    
    %% new with Tukey post-hoc test
    % Extract F-value and report
    Fval = ranovatbl.F(1);
    df1 = ranovatbl.DF(1);
    df2 = ranovatbl.DF(2);
    pval = ranovatbl.pValue(1);
    fprintf('ANOVA: F(%d, %d) = %.3f, p = %.4f\n', df1, df2, Fval, pval);

    % If ANOVA is significant, perform Tukey post-hoc comparisons
    if pval < 0.05
%         disp('Post-hoc Tukey tests:')
        results = multcompare(rm, 'Stage', 'ComparisonType', 'tukey-kramer');
        disp(results)
    end

    % Print ALL Tukey results once (no filtering, no duplicates)
    uniqueComparisons = {};
    for i = 1:height(results)
        % Create a key ignoring order (so beginner vs expert = expert vs beginner)
        key = sort({results.Stage_1{i}, results.Stage_2{i}});
        keyStr = strjoin(key, '-');
        
        if ~ismember(keyStr, uniqueComparisons)
            uniqueComparisons{end+1} = keyStr;
            fprintf('%s vs %s: Difference = %.3f, p = %.4g\n', ...
                results.Stage_1{i}, results.Stage_2{i}, ...
                results.Difference(i), results.pValue(i));
        end
    end

    % if we want the F
    % Make a single publication-ready sentence
    fprintf('One-way repeated-measures ANOVA, F(%d,%d) = %.2f, p = %.4g; Tukey post-hoc comparisons reported for all stage pairs.\n', ...
        df1, df2, Fval, pval);

% 
%     % Summarize Tukey results
%     sigResults = results(results.pValue < 0.05, :); % only significant
%     for i = 1:height(sigResults)
%         fprintf('%s vs %s: Difference = %.3f, p = %.4g\n', ...
%             sigResults.Stage_1{i}, sigResults.Stage_2{i}, ...
%             sigResults.Difference(i), sigResults.pValue(i));
%     end


    %% old
%     % If ANOVA is significant, perform pairwise comparisons
%     if ranovatbl.pValue(1) < 0.05
%         disp('Post-hoc paired t-tests:')
%         comparisonMatrix = nan(numStages, numStages); % Store p-values
%     
%         for i = 1:numStages-1
%             for j = i+1:numStages
%                 [~, p] = ttest(T{:, i}, T{:, j});
%                 comparisonMatrix(i, j) = p;
%                 fprintf('%s vs %s: p = %.4f\n', experimentsLabels{i}, experimentsLabels{j}, p);
%             end
%         end
%         % Bonferroni correction
%         numComparisons = nchoosek(numStages, 2);
%         alpha_corrected = 0.05 / numComparisons;
%         fprintf('Bonferroni-corrected alpha: %.4f\n', alpha_corrected);
%     end

end