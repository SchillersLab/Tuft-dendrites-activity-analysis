function AmplitudesPerClusterPerMouse

    clc; clear; close all;
    mainFolder = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\Control mice, for reclustering\Amplitudes Per Cluster\';
    runnerNumber = 'Run1\';
    outputpath = fullfile(mainFolder, runnerNumber);
    excelname = 'control mice reclustered data.xlsx';
    excelPath = fullfile(mainFolder, runnerNumber, excelname);
    dataTable = readtable(excelPath);
    miceNames = dataTable.mouse(:);
    miceCount = length(miceNames); 
    learningStages = ["beginner" "middle" "expert"];
    learningStageCount = length(learningStages);
    clustersCount = 4;
    clusterNames = cell(1, clustersCount); 
    for clusterIndex = 1:clustersCount
        clusterNames{clusterIndex} = ['cluster' num2str(clusterIndex)];
    end

    for mouseIndex = 1:miceCount
        maxEventsCount = 0; maxAmp = 0;
        f1 = figure('Position', [100, 100, 1500, 1000]); hold on;
        for learningStageIndex = 1:learningStageCount
            nexttile; hold on;
            currField = char(learningStages(learningStageIndex));
            currDirectory = dataTable.(currField)(mouseIndex);
            datatabledirectory = fullfile(currDirectory, 'allEventsTable.mat');
            load(string(datatabledirectory));
            for clusterIndex = 1:clustersCount
                events_amp = allEventsTable.H(allEventsTable.clusterByH == clusterIndex);
                h = histogram(events_amp, BinWidth=0.1);
                if max(h.Values) > maxEventsCount
                    maxEventsCount =  max(h.Values);
                end
                trialCount = max(allEventsTable.tr_index);
                title(["# events per cluster - " + learningStages(learningStageIndex) + " - " + trialCount + " trials"]);
            end
            if max(allEventsTable.H)>maxAmp
                maxAmp = max(allEventsTable.H);
            end
            legend(clusterNames);
            clear 'allEventsTable';
        end
        for learningStageIndex = 1:learningStageCount
            nexttile(learningStageIndex);
            xlim([0 maxAmp*1.05]);
            ylim([0 maxEventsCount*1.05])
        end
        titleSave = ["eventsAmpPerCluster_" + miceNames(mouseIndex)];
        mysave(f1, [outputpath, char(titleSave)]);
        close all;
    end

end