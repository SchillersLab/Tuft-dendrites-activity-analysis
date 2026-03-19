function plotAverageActivityForTuftAndApicals

    clear; close all; clc;
    AnimalName = 'CT107';
    expDate = '23_08_08 HR tuft control';
    getDirectory = 'E:\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\';
    outputpath = fullfile(getDirectory, AnimalName, expDate, 'Average Activities');
    mkNewFolder(outputpath);
    TPADataMatrix_directory = fullfile(getDirectory, AnimalName, expDate, 'TPADataMatrix');
    load(TPADataMatrix_directory);
    
    baselineRange = [1:21]; %first two seconds
    
    % Extract the last character from each row in the first column
    lastChars = cellfun(@(x) x(end), roisNamesCells(:,1));
    % Create a new array with the same length as roisNamesCells
    roisDepths = zeros(size(roisNamesCells,1), 1);

    % Set the values in roisDepths based on the last character of each row
    roisDepths(lastChars=='1') = 1;
    roisDepths(lastChars=='2') = 2;
    
    tuftIdx = find(roisDepths == 1);
    apicalIdx = find(roisDepths == 2);

    % Extract the data for the tuft and apical ROIs
    dataMatrixTuft = dataMatrix(tuftIdx,:,:);
    dataMatrixApicals = dataMatrix(apicalIdx,:,:);
    
    expDateTitle = replace(expDate, '_', '/');
    
    if contains(expDate, "CNO")
        tuftColor = [0.8500 0.3250 0.0980];
        apicalsColor = [0.6350 0.0780 0.1840];
    elseif contains(expDate, "saline") || contains(expDate, "ringer") 
        tuftColor = [144/255 238/255 144/255];
        apicalsColor = [0 128/255 0];
    else 
        tuftColor = [0.3010 0.7450 0.9330];
        apicalsColor = [0 0.4470 0.7410];
        
    end
    
    tuft_allROIS = mean(dataMatrixTuft, 3);
    tuft_mean = mean(tuft_allROIS, 1);
    apicals_allROIS = mean(dataMatrixApicals, 3);
    apicals_mean = mean(apicals_allROIS, 1);
    
    % figure for tuft
    f1 = figure;
    plot(tuft_mean, 'LineWidth', 2, 'color', tuftColor);
    xlabel('Time (s)');
    ylabel('Mean Activity');
    title(sprintf('Tuft Mean Activity - %s', expDateTitle));
    legend('Tuft Mean');
    xlim([0 125]);
    xticks([1, 49, 125]);
    xticklabels({'0', '4', '12'});
    mysave(f1, [outputpath, '/TuftMeanActivity']);

    % figure for apicals
    f2 = figure;
    plot(apicals_mean, 'LineWidth', 2, 'color', apicalsColor);
    xlabel('Time (s)');
    ylabel('Mean Activity Apicals');
    title(sprintf('Apicals Mean Activity - %s', expDateTitle));
    legend('Apicals Mean');
    xlim([0 125]);
    xticks([1, 49, 125]);
    xticklabels({'0', '4', '12'});
    mysave(f2, [outputpath, '/ApicalsMeanActivity']);
    
    f3 = figure;
    hold on;
    plot(tuft_mean, 'LineWidth', 2, 'color', tuftColor);
    plot(apicals_mean, 'LineWidth', 2, 'color', apicalsColor);
    xlabel('Time (s)');
    ylabel('Mean Activity');
    title(sprintf('Tuft vs Apicals Mean Activity - %s', expDateTitle));
    legend({'Tuft Mean', 'Apicals Mean'});
    xlim([0 125]);
    xticks([1, 49, 125]);
    xticklabels({'0', '4', '12'});
    mysave(f3, [outputpath, '/TuftAndMainApicalsMeanActivity']);
    
    
    % minus baseline range
    baselineToMinus_tuft = mean(tuft_mean(baselineRange));
    baselineToMinus_apicals = mean(apicals_mean(baselineRange));
    tuft_mean_MinusBaseline = tuft_mean - baselineToMinus_tuft;
    apicals_mean_MinusBaseline = apicals_mean - baselineToMinus_apicals;
    
    f4 = figure;
    plot(tuft_mean_MinusBaseline, 'LineWidth', 2, 'color', tuftColor);
    xlabel('Time (s)');
    ylabel('Mean Activity Minus Baseline');
    title(sprintf('Tuft Mean Activity - Minus Baseline\n%s', expDateTitle));
    legend('Tuft Mean - MinusBaseline');
    xlim([0 125]);
    xticks([1, 49, 125]);
    xticklabels({'0', '4', '12'});
    mysave(f4, [outputpath, '/TuftMeanActivity_MinusBaseline']);

    % figure for apicals
    f5 = figure;
    plot(apicals_mean_MinusBaseline, 'LineWidth', 2, 'color', apicalsColor);
    xlabel('Time (s)');
    ylabel('Mean Activity');
    title(sprintf('Apicals Mean Activity - Minus Baseline\n%s', expDateTitle));
    legend('Apicals Mean - MinusBaseline');
    xlim([0 125]);
    xticks([1, 49, 125]);
    xticklabels({'0', '4', '12'});
    mysave(f5, [outputpath, '/ApicalsMeanActivity_MinusBaseline']);
    
    f6 = figure;
    hold on;
    plot(tuft_mean_MinusBaseline, 'LineWidth', 2, 'color', tuftColor);
    plot(apicals_mean_MinusBaseline, 'LineWidth', 2, 'color', apicalsColor);
    xlabel('Time (s)');
    ylabel('Mean Activity - minus baseline');
    title(sprintf('Tuft Mean Activity - Minus Baseline\n%s', expDateTitle));
    legend({'Tuft Mean - MinusBaseline', 'Apicals Mean - MinusBaseline'});
    xlim([0 125]);
    xticks([1, 49, 125]);
    xticklabels({'0', '4', '12'});
    mysave(f6, [outputpath, '/TuftAndMainApicalsMeanActivity_MinusBaseline']);
    
    
    save([outputpath, '\TuftApicalsActivities.mat'], 'roisDepths', 'tuft_allROIS', ...
    'tuft_mean', 'apicals_allROIS', 'apicals_mean', 'tuft_mean_MinusBaseline', 'apicals_mean_MinusBaseline');
    
    close all;
    
end