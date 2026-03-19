function SuccessRatesAcrossDays_CompareAnimals
    
    clc; clear; close all;
    mainFolder = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\Comparisons - SR\';
    runnerNumber = 'Control vs CNO in ctrl animal - learning - N = 12 vs. N = 7 new';
    excelPath_control = 'control group success rates.xlsx';
    excelPath_CNO = 'SHAM mice SR.xlsx';
    titleP = "success rates between control and CNO injections";
    isCNO = true;

    if isCNO
        color_CNO = [0.8500 0.3250 0.0980];
    else
        color_CNO = [90 130 126]/250;
    end

    color_control = [0.3010 0.7450 0.9330];
    
    colors = [color_control ; color_CNO];

    folderPath = fullfile(mainFolder, runnerNumber);
    excelPath_control = fullfile(folderPath, excelPath_control);
    excelPath_CNO = fullfile(folderPath, excelPath_CNO);

    SR_table_control = readtable(excelPath_control);
    SR_table_CNO = readtable(excelPath_CNO);

    SR_matrix_control = table2array(SR_table_control(:, 2:end)); 
    SR_table_CNO.day8 = str2double(strtrim(string(SR_table_CNO.day8)));
    SR_matrix_CNO = table2array(SR_table_CNO(:, 2:end)); 

    x_data = [1:size(SR_matrix_control, 2)];
    miceCount = size(SR_matrix_control, 1);
    f = figure; hold on; nexttile;
    mean_control = mean(SR_matrix_control, 1, 'omitnan');
    plotMeanWithSEM(SR_matrix_control, x_data, mean_control, color_control, ...
            miceCount, titleP, []);
    mean_CNO = mean(SR_matrix_CNO, 1, 'omitnan');
    plotMeanWithSEM(SR_matrix_CNO, x_data, mean_CNO, color_CNO, ...
            miceCount, titleP, []);
    
    % Overlay mean markers
    msz = 40; % marker size, adjust as desired
    h_sc1 = scatter(x_data, mean_control, msz, 'filled', ...
        'MarkerFaceColor', color_control, 'MarkerEdgeColor', 'k', 'MarkerFaceAlpha', 0.9); 
    h_sc2 = scatter(x_data, mean_CNO, msz, 'filled', ...
        'MarkerFaceColor', color_CNO, 'MarkerEdgeColor', 'k', 'MarkerFaceAlpha', 0.9);
    
    % Ensure lines are visible behind and points on top (optional)
    uistack(h_sc1,'top'); 
    uistack(h_sc2,'top');


    xlabel("Training day"); ylabel("Success rate %");
    legend("Control mice", "CNO mice", 'Location', 'northwest');
    mysave(f, [folderPath, '/SR_control_CNO']);
    
    ttest_matrix_pvals = nan(1, size(SR_matrix_CNO, 2));
    for dayIndex = 1:size(SR_matrix_CNO, 2)
        x = SR_matrix_control(:, dayIndex); 
        y = SR_matrix_CNO(:,dayIndex);
        [h, p] = ttest2(x, y);
        ttest_matrix_pvals(dayIndex) = p;
    end

    std_control = std(SR_matrix_control, 1, 'omitnan');
    std_CNO = std(SR_matrix_CNO, 1, 'omitnan');

    %% do ANOVA because it is more accurate
    % --- data setup -----------------------------------------------------------
    % SR_matrix_control : nCtrl x 9   (rows = animals, cols = days)
    % SR_matrix_CNO     : nCNO  x 9
    allData = [SR_matrix_control ; SR_matrix_CNO];           % (nTotal x 9)
    group   = [repmat({'Control'},size(SR_matrix_control,1),1) ; ...
               repmat({'CNO'},    size(SR_matrix_CNO,1),1)];

    numDays = size(SR_matrix_control, 2);
    formulaStr = sprintf('Day1-Day%d ~ Group', numDays);

    T = array2table(allData, 'VariableNames', strcat('Day',string(1:numDays)));
    T.Group = categorical(group);              % between‑subjects factor
    T.Mouse = (1:height(T))';                  % ID column (required by fitrm)
    
    % --- repeated‑measures model ---------------------------------------------
    within = table((1:numDays)','VariableNames',{'Day'});           % within‑subjects
    rm = fitrm(T, formulaStr, 'WithinDesign', within);
    
    % ranova gives main effects + interaction + sphericity corrections
    tbl = ranova(rm,'WithinModel','Day');
    disp(tbl);
    
    % Post‑hoc: simple‑effects (e.g., group diff on each day)
    % (creates Adjusted p‑values w/ Tukey–Kramer)
    posthoc = multcompare(rm,'Group','By','Day');
    disp(posthoc);

    save(fullfile(folderPath, 'workspace.mat'));
    save([folderPath, '\allData.mat'], 'mean_control', 'mean_CNO', 'std_control', 'std_CNO', 'ttest_matrix_pvals');


end