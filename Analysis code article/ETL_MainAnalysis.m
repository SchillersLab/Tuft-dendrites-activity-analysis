% Analyze ETL Data
% 
load('D:\Kurtam\Analysis code\2025 Analysis\ETL Analysis\AllEvents_ETL');

%% Pair Tuft with Apicals events


Pairs_ETL = BuildPairs_ETL(AllEvents_ETL, 5, 0);
%% 
[CountsOverall, CountsByAnimal] = PlotTuftPatterns_PairedPlusApicalOnly(AllEvents_ETL, Pairs_ETL, true);

