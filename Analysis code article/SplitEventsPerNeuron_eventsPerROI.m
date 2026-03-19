function SplitEventsPerNeuron_eventsPerROI
    % input of function: takes SessionEventsPerROIs.mat from the whole field
    % then divides the activity for each neuron's ROIs based on the range
    % parameters. 
    % output: creates a folder for each neuron with the SessionEventsPerROIs
    % that belongs only to this neuron.
    clear; clc; close all;
    mainfolder = '\\192.114.20.62\d\Maisan (Jackie-C-Analys-D)\2ph Experiments\Analysis\';
    animalName = 'CT47';
    experimentName = '22_06_24 tuft HR control';
    subfolder = 'Analysis\EventsDetection\05.10.2023';
    NeuronsNumbers = ["N1"];
    rangeN1 = [1:6, 8:9, 11:24]; rangeN2 = [11:15, 17:22]; rangeN3 = [74:100]; rangeN4 = [29:34, 38:39, 41:44, 46:48]; rangeN5 = [84:109]; rangeN6 = [110:133];

    for neuronIndex = 1:length(NeuronsNumbers)
        neuronNumber = char(NeuronsNumbers(neuronIndex));
        foldersave = fullfile(mainfolder, animalName, experimentName, subfolder, neuronNumber); 
        mkNewFolder(foldersave);
        loadfolder = fullfile(mainfolder, animalName, experimentName, subfolder);
        load(fullfile(loadfolder, '\SessionEventsPerROIs.mat'));
        
        if neuronNumber == 'N1'
            range = rangeN1;
        elseif neuronNumber == 'N2'
            range = rangeN2;
        elseif neuronNumber == 'N3'
            range = rangeN3;
        elseif neuronNumber == 'N4'
            range = rangeN4;
        elseif neuronNumber == 'N5'
            range = rangeN5;
        else 
            range = rangeN6;
        end
        
        eventsTables = eventsTables(range);
        roiActivityNames = roiActivityNames(range);
        
        save([foldersave, '\SessionEventsPerROIs.mat'], 'eventsTables', 'roiActivityNames');

    end
end