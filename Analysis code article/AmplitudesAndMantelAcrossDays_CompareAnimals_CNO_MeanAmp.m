function AmplitudesAndMantelAcrossDays_CompareAnimals_CNO_MeanAmp
    
    % post processing after we ran the original AmplitudesAndMantelAcrossDays_CompareAnimals
    % and we have the workspace to do more analysis
    clc; clear; close all;
    mainFolder = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\Amplitudes\';
    runnerNumber = 'Run42-CNO mice, GCaMP7s expert, GCaMP8 and 6 till middle';
    excelPath = 'CNO animals comparisons.xlsx';
    excelPathSR = 'CNO animals comparisons - success rates.xlsx';
    folderPath = fullfile(mainFolder, runnerNumber);
    newFolderPath = fullfile(folderPath, 'Extra Analysis');
    mkNewFolder(newFolderPath);
    load(fullfile(folderPath, '\workspace.mat'));
    currColors = c(order, :);
    currColors_darker = [148 148 148; 191 146 23 ; 217 83 25 ; 18 141 167 ; 102 138 53]/250;

    % combine all amplitudes in the same array 
    amplitudes = [allAmplitudeValues_minusBaseline.baseline_beforeLearning_';  allAmplitudeValues_minusBaseline.x1stControl'; allAmplitudeValues_minusBaseline.CNO'; allAmplitudeValues_minusBaseline.middle'; allAmplitudeValues_minusBaseline.expert'];

    % if we don't want to use kmeans clustering and we want to divide the
    % events based on small (less than mean of all events) and big
    % (greater than the mean amplitude of all events)
    meanAmplitude = mean(amplitudes);
    small_events_meanAmp = amplitudes(amplitudes <= meanAmplitude);
    large_events_meanAmp = amplitudes(amplitudes > meanAmplitude);

    f_meanAmp = figure('Position', [100, 100, 2500, 2000]); hold on;
    figure_meanAmp_PDFs = figure('Position', [100, 100, 2500, 2000]); hold on;
    nexttile; hold on;
    histogram(small_events_meanAmp, 'BinWidth',0.03);
    histogram(large_events_meanAmp, 'BinWidth',0.03);
    legend(["small events < mean amp" "large events > mean amp"]);
    title("events based on amplitude - small or large based on mean amp - all mice all learning stages");
    xlabel("df/f"); ylabel("# events");

    % save the percentage of events that are not small in each learning
    % stage. here the percentages are for all animals together
    percentage_large_meanAmp = nan(1, learningStagesCount);

    % same as before but per animal
    percentage_large_meanAmp_perAnimal = nan(length(animalsNames), learningStagesCount);

    relevant_allAmplitudeValuesPerExp_minusBaseline = allAmplitudeValuesPerExp_minusBaseline(:, [2:4]);
    pdfValueX = 0:0.05:3;
    indxMeanAmp = meanAmplitude/0.05 + 1; % find the index of the mean amplitude in pdfValueX
    pdfValuesX_aboveMeanAmp = pdfValueX(indxMeanAmp:end);
    pdfValuesY_aboveMeanAmp = nan(expCount, learningStagesCount, length(pdfValuesX_aboveMeanAmp));
    AUC_aboveMeanAmp = nan(expCount, learningStagesCount);

    for learningStageIndex = 1:learningStagesCount
        currField = char(experimentsLabels(learningStageIndex));
        percentage_large_meanAmp(learningStageIndex) = sum(allAmplitudeValues_minusBaseline.(currField) > meanAmplitude)/length(allAmplitudeValues_minusBaseline.(currField));
        
        figure(f_meanAmp); nexttile; hold on;
        histogram(allAmplitudeValues_minusBaseline.(currField), 'Normalization','probability','BinWidth',0.03, 'FaceColor',currColors(learningStageIndex, :));
        titleT = ["all events - ", experimentsLabels(learningStageIndex)];
        title(titleT);
        xlabel('df/f'); ylabel('probability');
        xlim([0 2.5]);

        for animalIndex = 1:length(animalsNames)
            if ~isempty(char(experimentsDirectories(animalIndex, learningStageIndex)))
                currAmps = cell2mat(allAmplitudeValuesPerExp_minusBaseline(animalIndex, order(learningStageIndex)));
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
    end

    for learningStageIndex = 1:learningStagesCount
        currField = char(experimentsLabels(learningStageIndex));
        pdf_mean.(currField) = mean(squeeze(pdfValuesY(:, learningStageIndex, :)), 1, 'omitnan');
    end

    pdf_baseline_mean = mean(squeeze(pdfValuesY(:, 1, :)), 1, 'omitnan');
    pdf_beginner_mean = mean(squeeze(pdfValuesY(:, 2, :)), 1, 'omitnan');
    pdf_CNO_mean = mean(squeeze(pdfValuesY(:, 3, :)), 1, 'omitnan');
    pdf_middle_mean = mean(squeeze(pdfValuesY(:, 4, :)), 1, 'omitnan');
    pdf_expert_mean = mean(squeeze(pdfValuesY(:, 5, :)), 1, 'omitnan');

    figure(f_meanAmp);
    comparisons = [1 3; 2 3; 3 4; 3 5; 2 5];
    
    for comparisonIndex = 1:size(comparisons, 1)
        compareID1 = comparisons(comparisonIndex, 1);
        compareID2 = comparisons(comparisonIndex, 2);
        compareField1 = char(experimentsLabels(compareID1));
        compareField2 = char(experimentsLabels(compareID2));
        
        figure(f_meanAmp);
        % zoomed out
        nexttile; hold on;
        histogram(allAmplitudeValues_minusBaseline.(compareField1), 'Normalization','pdf','BinWidth',0.03, 'FaceColor',currColors(compareID1, :));
        histogram(allAmplitudeValues_minusBaseline.(compareField2), 'Normalization','pdf','BinWidth',0.03, 'FaceColor',currColors(compareID2, :));
        plot(pdfValueX, pdf_mean.(compareField1), 'LineWidth', 2, 'Color',currColors_darker(compareID1, :));
        plot(pdfValueX, pdf_mean.(compareField2), 'LineWidth', 2, 'Color',currColors_darker(compareID2, :));
        xlim([0 2.5]);
        title(sprintf('histogram and pdf of %s vs %s - all amplitudes', compareField1, compareField2));
        xlabel("df/f");
        ylabel("probability density");

        % above mean amplitude
        nexttile; hold on;
        histogram(allAmplitudeValues_minusBaseline.(compareField1), 'Normalization','pdf','BinWidth',0.03, 'FaceColor',currColors(compareID1, :));
        histogram(allAmplitudeValues_minusBaseline.(compareField2), 'Normalization','pdf','BinWidth',0.03, 'FaceColor',currColors(compareID2, :));
        plot(pdfValueX, pdf_mean.(compareField1), 'LineWidth', 2, 'Color',currColors_darker(compareID1, :));
        plot(pdfValueX, pdf_mean.(compareField2), 'LineWidth', 2, 'Color',currColors_darker(compareID2, :));
        xlim([meanAmplitude 2.5]);
        ylim([0 1.4]);
        title(sprintf('histogram and pdf of %s vs %s - amplitudes > mean', compareField1, compareField2));
        xlabel("df/f");
        ylabel("probability density");
        
        % only PDFs
        figure(figure_meanAmp_PDFs);
        nexttile; hold on;
        plot(pdfValueX, pdf_mean.(compareField1), 'LineWidth', 2, 'Color',currColors_darker(compareID1, :));
        plot(pdfValueX, pdf_mean.(compareField2), 'LineWidth', 2, 'Color',currColors_darker(compareID2, :));
        xlim([0 2.5]);
        title(sprintf('pdf of %s vs %s - all amplitudes', compareField1, compareField2));
        xlabel("df/f");
        ylabel("probability density");
        nexttile; hold on;
         plot(pdfValueX, pdf_mean.(compareField1), 'LineWidth', 2, 'Color',currColors_darker(compareID1, :));
        plot(pdfValueX, pdf_mean.(compareField2), 'LineWidth', 2, 'Color',currColors_darker(compareID2, :));
        xlim([meanAmplitude 2.5]);
        ylim([0 1.4]);
        title(sprintf('histogram and pdf of %s vs %s - amplitudes > mean', compareField1, compareField2));
        xlabel("df/f");
        ylabel("probability density");
        

    end

    % bar plot for > meanAmp
    figure(f_meanAmp); nexttile; hold on;
    titleP = "percentage of large events in all animals together";
    label_y = "% events";
    coloredBarTile(percentage_large_meanAmp, currColors, experimentsLabels, label_y, titleP);
    % box plot figure for percentages - > meanAmp
    nexttile; hold on;
    titleP = "percentage of large events in each animal";
    coloredBoxTile(percentage_large_meanAmp_perAnimal, currColors, experimentsLabels, titleP);
    % permutations tests
    titleF = "permutation test shuffling beginner vs expert"; 
    p_shuffle.meanAmp = amplitudePermTestingWithFig(percentage_large_meanAmp_perAnimal(:, [1 3]), f_meanAmp, titleF);
   
   
    mysave(f_meanAmp, [newFolderPath, '/f_PDFsAndHistograms_meanAmp']);
    mysave(figure_meanAmp_PDFs, [newFolderPath, '/f_PDFsAndHistograms_meanAmp_PDFs']);
    close all;
    save(fullfile(newFolderPath, 'workspace.mat'));

end