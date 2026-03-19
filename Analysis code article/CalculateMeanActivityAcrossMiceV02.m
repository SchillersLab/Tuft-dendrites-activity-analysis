function CalculateMeanActivityAcrossMice

%     excelPathControl = '\\192.114.20.109\e\Maisan\2ph experiments\Analysis\Average Activity Analysis\Control mice.xlsx';
%     excelPathCNO = '\\192.114.20.109\e\Maisan\2ph experiments\Analysis\Average Activity Analysis\CNO mice.xlsx';
%     theFilesExcel = dir(excelPathControl);

    excelPathControl = "\\192.114.20.109\e\Maisan\2ph experiments\Analysis\Average Activity Analysis\Control mice.xlsx";
    excelPathCNO = "\\192.114.20.109\e\Maisan\2ph experiments\Analysis\Average Activity Analysis\CNO mice.xlsx";

        
        theFilesExcelControl = dir(excelPathControl);
        fullFileNameExcelControl = fullfile(theFilesExcelControl(1).folder, theFilesExcelControl(1).name);
        
        fprintf(1, 'Now reading %s\n', fullFileNameExcelControl);
        experimentsExcelControl = readtable(fullFileNameExcelControl); 
        
           
        directoriesDay1Control = string(table2array(experimentsExcelControl(:,2)));
        directoriesDay2Control = string(table2array(experimentsExcelControl(:,3)));
        directoriesDay3Control = string(table2array(experimentsExcelControl(:,4)));
        directoriesAllControl = [directoriesDay1Control directoriesDay2Control directoriesDay3Control];

        theFilesExcelCNO = dir(excelPathControl);
        fullFileNameExcelCNO = fullfile(theFilesExcelCNO(1).folder, theFilesExcelCNO(1).name);
        
        fprintf(1, 'Now reading %s\n', fullFileNameExcelCNO);
        experimentsExcelCNO = readtable(fullFileNameExcelCNO); 
        
           
        directoriesDay1CNO = string(table2array(experimentsExcelCNO(:,2)));
        directoriesDay2CNO = string(table2array(experimentsExcelCNO(:,3)));
        directoriesDay3CNO = string(table2array(experimentsExcelCNO(:,4)));
        directoriesAllCNO = [directoriesDay1CNO directoriesDay2CNO directoriesDay3CNO];


        
        daysCount = 3;
        miceCountControl = size(directoriesDay1Control, 1);
        miceCountCNO = size(directoriesDay1CNO, 1);
        imagingFrequency = 360;
        
        averageActivityForAllMiceAllDays3DMatrix = zeros(miceCount, daysCount, imagingFrequency);
        
        for dayIndex=1:daysCount
            
            averageActivityForAllMice = zeros(miceCount, imagingFrequency);
        
            for mouseIndex = 1:miceCountControl
                folderCurr = directoriesAllControl(mouseIndex, dayIndex);
                allAveragesLoaded = load(fullfile(folderCurr, "\AveragesData.mat"));
                averageActivityForAllMiceControl(mouseIndex, :) = allAveragesLoaded.avgActivity;
                averageActivityForAllMiceAllDays3DMatrixControl(mouseIndex, dayIndex, :) = allAveragesLoaded.avgActivity;
            end

            for mouseIndex = 1:miceCountCNO
                folderCurr = directoriesAllCNO(mouseIndex, dayIndex);
                allAveragesLoaded = load(fullfile(folderCurr, "\AveragesData.mat"));
                averageActivityForAllMiceCNO(mouseIndex, :) = allAveragesLoaded.avgActivity;
                averageActivityForAllMiceAllDays3DMatrixCNO(mouseIndex, dayIndex, :) = allAveragesLoaded.avgActivity;
            end
            
            plotFigureWithShadeBothGroups(averageActivityForAllMice, miceCountControl, averageActivityForAllMiceCNO, miceCountCNO, imagingFrequency);
           
                
        end
    end


  





