
clc; clear;

mainFolder = '\\192.114.20.62\d\Maisan (Jackie-C-Analys-D)\2ph Experiments\Analysis\';
animalName = '\CT118';
neuronNumber = 'N4';
runnerDate = '2023-02-02';
runnerNumber = 'Run2 - 4 stages';
excelPath = 'CT118 - N4 - Experiments To Summarize.xlsx';
maxClusters = [4, 4, 5]; %change this according to how many clusters we have in each clusterBy

outputpath = fullfile(mainFolder, animalName, 'Analysis Summary', neuronNumber, runnerDate, runnerNumber);
mkNewFolder(outputpath);

% Get a list of all files in the folder with the desired file name pattern.
filePatternExcel = fullfile(outputpath, excelPath);
% filePatternExcel = fullfile(mainFolder, animalName, 'Analysis Summary', excelPath); % Format/ pattern 
theFilesExcel = dir(filePatternExcel);  % This returns an array of all excel files in this folder.
% To get the first file, we need to do (1). Grab first excel file in the folder. E.g., "Experiments To Summarize.xlsx"
fullFileNameExcel = fullfile(theFilesExcel(1).folder, theFilesExcel(1).name);

fprintf(1, 'Now reading %s\n', fullFileNameExcel);
experimentsExcel = readtable(fullFileNameExcel); 
% writetable(experimentsExcel,fullfile(outputpath, excelPath));

experimentsDates = table2array(experimentsExcel(:,1));
experimentsLabels = table2array(experimentsExcel(:,2));
experimentsSR = table2array(experimentsExcel(:,3));
experimentsDirectories = table2array(experimentsExcel(:,4));

inBetween = {' - '};

textLabelsShort = strcat(experimentsDates, inBetween, experimentsLabels);
PlotSuccessRatesAcrossDays(experimentsDates, textLabelsShort, experimentsLabels, experimentsSR, outputpath);

import mlreportgen.ppt.*

% second slide
successRatesAcrossDaysPicture = Picture(fullfile(outputpath, "/SuccessRatesAcrossDays.tif"));
graphWithROIPicture = Picture(fullfile(experimentsDirectories(1), "GraphWithROI.tif"));
distMatrixROIPicture = Picture(fullfile(experimentsDirectories(1), "DistMatrixROIStructure.tif"));

% ppt = Presentation('Analysis Summary Presentation', 'SummaryPresentationSlideMasterTemplate.potx');
ppt = Presentation([outputpath '\Analysis Summary Presentation'], 'SummaryPresentationSlideMasterTemplate.potx');

open(ppt);

PPTFiller.FillSlide(ppt,  "ThreePictures", 3, "Neuron Morphology and Experiments Log", ...
    [graphWithROIPicture, distMatrixROIPicture, successRatesAcrossDaysPicture], []);


outputpathEvents = fullfile(outputpath, '/Events Amounts Summary');
mkNewFolder(outputpathEvents);

trialsCount = zeros(1, length(experimentsDirectories));
for i=1:length(experimentsDirectories)
    trialsCount(i) = Utils.CalculateTrialsPerExperiment(experimentsDirectories(i));
end

CalculateEventsAmountsAndPercentagesAcrossDaysPerCluster(experimentsDirectories, ...
    experimentsDates, textLabelsShort, outputpathEvents);


trialsword = {' trials'};
% textLabels = strcat(experimentsDates, inBetween, experimentsLabels, ...
%     inBetween, strtrim(cellstr(num2str(trialsCount'))), trialsword);
SR_word = {'% SR'};
textLabels = strcat(experimentsDates, inBetween, experimentsLabels, ...
    inBetween, strtrim(cellstr(num2str(trialsCount'))), trialsword, inBetween, strtrim(cellstr(num2str(experimentsSR*100))), SR_word);



FillSlidesForPearsonCorrelations(experimentsDirectories, textLabels, trialsCount, ppt, maxClusters); 

outputpathMantel = fullfile(outputpath, '/Mantel Across Days');
mkNewFolder(outputpathMantel);
FillSlidesMantel(experimentsDirectories, textLabels, textLabelsShort, outputpathMantel,  ppt, maxClusters);

outputpathRSquaredPearson = fullfile(outputpath, '/R squared pearson test across days');
mkNewFolder(outputpathRSquaredPearson);
FillSlidesRSquaredPearson(experimentsDirectories, textLabels, textLabelsShort, outputpathRSquaredPearson,  ppt, maxClusters);

outputpathGLM_ROI = fullfile(outputpath, '/GLM ROI Across Days');
mkNewFolder(outputpathGLM_ROI);
FillSlidesGLMROI(experimentsDirectories, textLabels, textLabelsShort, outputpathGLM_ROI,  ppt, maxClusters);

outputpathPermutations = fullfile(outputpath, '/Permuations test Across Days');
mkNewFolder(outputpathPermutations);
FillSlidesPermutations(experimentsDirectories, textLabels, textLabelsShort, outputpathPermutations,  ppt, maxClusters);

outputpathAmplitudes = fullfile(outputpath, '/Amplitudes Across Days');
mkNewFolder(outputpathAmplitudes);
FillSlidesEventsAmplitudes(experimentsDirectories, textLabels, outputpathAmplitudes, textLabelsShort,  ppt);

outputpathExclusivity = fullfile(outputpath, '/Exclusivity Across Days');
mkNewFolder(outputpathExclusivity);
FillSlidesExclusivity(experimentsDirectories, textLabels, outputpathExclusivity, trialsCount, ppt);

totalEventsGraph = Picture(fullfile(outputpathEvents, "TotalEventsAmountsAcrossDays.tif"));
totalEventsGraph_normalized = Picture(fullfile(outputpathEvents, "TotalEventsAmountsAcrossDaysNormalizedByTC.tif"));
PPTFiller.FillSlide(ppt,  "ThreePictures", 3, "Experiments Log and Total Events Count", ...
    [successRatesAcrossDaysPicture, totalEventsGraph, totalEventsGraph_normalized], []);
FillSlideForEventsAmountsAndPercentage(outputpathEvents, ppt, maxClusters);


% FillSlidesGeneral(experimentsDirectories, textLabels, fullfile(outputpath, templatePath), templateGraph);

close(ppt);
% rptview(ppt);  % Open (preview) PowerPoint file.