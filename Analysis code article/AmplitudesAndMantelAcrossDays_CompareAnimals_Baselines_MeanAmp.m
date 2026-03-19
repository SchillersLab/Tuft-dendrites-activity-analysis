function AmplitudesAndMantelAcrossDays_CompareAnimals_Baselines_MeanAmp
    
    % post processing after we ran the original AmplitudesAndMantelAcrossDays_CompareAnimals
    % and we have the workspace to do more analysis
    clc; clear; close all;
    mainFolder = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\Amplitudes\';
    runnerNumber = 'Run31B - baseline before and after';
    excelPath = 'control animals comparisons.xlsx';
    folderPath = fullfile(mainFolder, runnerNumber);
    newFolderPath = fullfile(folderPath, 'Extra Analysis');
    mkNewFolder(newFolderPath);
    load(fullfile(folderPath, '\workspace.mat'));
    order = [1 6]; % if we are loading the original data where we have baseline before and after in the control group data
    currColors = [184 184 184 ; 126 47 142]/250;
    currColors_darker = [177 177 177 ; 75 28 85]/250;

    close all;
    labels = ["baseline_beforeLearning_" "baseline_afterLearning_"];
    currLearningStagesCount = length(labels);

    % combine all amplitudes in the same array 
    amplitudes = [allAmplitudeValues_minusBaseline.baseline_beforeLearning_'; allAmplitudeValues_minusBaseline.baseline_afterLearning_'];

    % if we don't want to use kmeans clustering and we want to divide the
    % events based on small (less than mean of all events) and big
    % (greater than the mean amplitude of all events)
    meanAmplitude = mean(amplitudes);
    small_events_meanAmp = amplitudes(amplitudes <= meanAmplitude);
    large_events_meanAmp = amplitudes(amplitudes > meanAmplitude);

    f_meanAmp = figure('Position', [100, 100, 2500, 2000]); hold on;
    nexttile; hold on;
    histogram(small_events_meanAmp, 'BinWidth', 0.03);
    histogram(large_events_meanAmp, 'BinWidth', 0.03);
    legend(["small events < mean amp" "large events > mean amp"]);
    title("events based on amplitude - small or large based on mean amp - all mice all learning stages");
    xlabel("df/f"); ylabel("# events");

    % save the percentage of events that are not small in each learning
    % stage. here the percentages are for all animals together
    percentage_large_meanAmp = nan(1, currLearningStagesCount);

    % same as before but per animal
    percentage_large_meanAmp_perAnimal = nan(length(animalsNames), currLearningStagesCount);

%     relevant_allAmplitudeValuesPerExp_minusBaseline = allAmplitudeValuesPerExp_minusBaseline(:, [2:4]);
    pdfValueX = 0:0.05:3;
    indxMeanAmp = meanAmplitude/0.05 + 1; % find the index of the mean amplitude in pdfValueX
    pdfValuesX_aboveMeanAmp = pdfValueX(indxMeanAmp:end);
    pdfValuesY_aboveMeanAmp = nan(expCount, currLearningStagesCount, length(pdfValuesX_aboveMeanAmp));
    AUC_aboveMeanAmp = nan(expCount, currLearningStagesCount);

    for learningStageIndex = 1:currLearningStagesCount
        currField = char(labels(learningStageIndex));
        percentage_large_meanAmp(learningStageIndex) = sum(allAmplitudeValues_minusBaseline.(currField) > meanAmplitude)/length(allAmplitudeValues_minusBaseline.(currField));
        
        figure(f_meanAmp); nexttile; hold on;
        histogram(allAmplitudeValues_minusBaseline.(currField), 'Normalization','probability', 'BinWidth', 0.03, 'FaceColor', currColors(learningStageIndex, :));
        titleCurr = ["all events - ", labels(learningStageIndex)];
        title(titleCurr);
        xlabel('df/f'); ylabel('probability');
        xlim([0 2.5]);

        for animalIndex = 1:length(animalsNames)
            currAmps = cell2mat(allAmplitudeValuesPerExp_minusBaseline(animalIndex, learningStageIndex));
            currMedLargeCount_meanAmp = sum(currAmps>meanAmplitude);
            currMedLargePercentage_meanAmp = currMedLargeCount_meanAmp/length(currAmps);
            percentage_large_meanAmp_perAnimal(animalIndex, learningStageIndex) = currMedLargePercentage_meanAmp;
        
            % calculate the pdf for this experiment and save the values
            % in y1
            pd1 = fitdist(currAmps,'Kernel','Width', 0.05);
            y1 = pdf(pd1,pdfValueX);
            % save y1 in a 3D array to later have all the data for all
            % mice
            pdfValuesY(animalIndex, learningStageIndex, :) = y1;

            curr_pdfValuesY_aboveMeanAmp = y1(indxMeanAmp:end);
            pdfValuesY_aboveMeanAmp(animalIndex, learningStageIndex, :) = curr_pdfValuesY_aboveMeanAmp;
            AUC_aboveMeanAmp(animalIndex, learningStageIndex) = trapz(pdfValuesX_aboveMeanAmp, curr_pdfValuesY_aboveMeanAmp);
              
        end
    end

    pdf_baselineBefore_mean = mean(squeeze(pdfValuesY(:, 1, :)), 1);
    pdf_baselineBefore_mean_aboveMeanAmp = mean(squeeze(pdfValuesY_aboveMeanAmp(:, 1, :)), 1);
    pdf_baselineAfter_mean = mean(squeeze(pdfValuesY(:, 2, :)), 1);
    pdf_baselineAfter_mean_aboveMeanAmp = mean(squeeze(pdfValuesY_aboveMeanAmp(:, 2, :)), 1);
   
    figure(f_meanAmp);
    % baseline before vs after
    nexttile; hold on;
    histogram(allAmplitudeValues_minusBaseline.baseline_beforeLearning_, 'Normalization','pdf', 'BinWidth', 0.03, 'FaceColor', currColors(1, :));
    histogram(allAmplitudeValues_minusBaseline.baseline_afterLearning_, 'Normalization','pdf', 'BinWidth', 0.03, 'FaceColor', currColors(2, :));
    plot(pdfValueX, pdf_baselineBefore_mean, 'LineWidth', 2, 'Color',currColors_darker(1, :));
    plot(pdfValueX, pdf_baselineAfter_mean, 'LineWidth', 2, 'Color',currColors_darker(2, :));
    xlim([0 2.5]);
    title("histogram and pdf of baseline before vs baseline after - all amplitudes");
    xlabel("df/f");
    ylabel("probability density");
    % beginner vs middle zoom in
    nexttile; hold on;
    histogram(allAmplitudeValues_minusBaseline.baseline_beforeLearning_, 'Normalization','pdf', 'BinWidth', 0.03, 'FaceColor', currColors(1, :));
    histogram(allAmplitudeValues_minusBaseline.baseline_afterLearning_, 'Normalization','pdf','BinWidth', 0.03, 'FaceColor', currColors(2, :));
    plot(pdfValueX, pdf_baselineBefore_mean, 'LineWidth', 2, 'Color',currColors_darker(1, :));
    plot(pdfValueX, pdf_baselineAfter_mean, 'LineWidth', 2, 'Color',currColors_darker(2, :));
    xlim([meanAmplitude 2.5]);
    ylim([0 1]);
    title("histogram and pdf of baseline before vs baseline after - amplitudes > mean amplitude");
    xlabel("df/f");
    ylabel("probability density");
    
    nexttile; hold on;
    plot(pdfValueX, pdf_baselineBefore_mean, 'LineWidth', 2, 'Color',currColors_darker(1, :));
    plot(pdfValueX, pdf_baselineAfter_mean, 'LineWidth', 2, 'Color',currColors_darker(2, :));
    xlim([0 2.5]);
    title("PDFs of baseline before vs baseline after - all amplitudes");
    xlabel("df/f");
    ylabel("probability density");
    nexttile; hold on;
    plot(pdfValueX, pdf_baselineBefore_mean, 'LineWidth', 2, 'Color',currColors_darker(1, :));
    plot(pdfValueX, pdf_baselineAfter_mean, 'LineWidth', 2, 'Color',currColors_darker(2, :));
    xlim([meanAmplitude 2.5]);
    title("PDFs of baseline before vs baseline after > mean amplitude");
    xlabel("df/f");
    ylabel("probability density");
    

    % bar plot for > meanAmp
    figure(f_meanAmp); nexttile; hold on;
    titleP = "percentage of large events in all animals together";
    label_y = "% events";
    coloredBarTile(percentage_large_meanAmp, currColors, labels, label_y, titleP);
    % box plot figure for percentages - > meanAmp
    nexttile; hold on;
    titleP = "percentage of large events in each animal";
    coloredBoxTile(percentage_large_meanAmp_perAnimal, currColors, labels, titleP);
    % permutations tests
    titleF = "permutation test shuffling beginner vs expert"; 
    p_shuffle.meanAmp = amplitudePermTestingWithFig(percentage_large_meanAmp_perAnimal(:, [1 2]), f_meanAmp, titleF);
   
   
    mysave(f_meanAmp, [newFolderPath, '/f_PDFsAndHistograms_meanAmp']);
    close all;
    save(fullfile(newFolderPath, 'workspace.mat'));

end