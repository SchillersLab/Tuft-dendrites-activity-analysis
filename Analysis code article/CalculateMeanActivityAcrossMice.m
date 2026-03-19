function CalculateMeanActivityAcrossMice

    excelPathControl = '\\192.114.20.109\e\Maisan\2ph experiments\Analysis\Average Activity Analysis\Control mice.xlsx';
%     excelPathCNO = '\\192.114.20.109\e\Maisan\2ph experiments\Analysis\Average Activity Analysis\CNO mice.xlsx';
    theFilesExcel = dir(excelPathControl);

    

  

        fullFileNameExcel = fullfile(theFilesExcel(1).folder, theFilesExcel(1).name);
        
        fprintf(1, 'Now reading %s\n', fullFileNameExcel);
        experimentsExcel = readtable(fullFileNameExcel); 
        
           
        directoriesDay1 = string(table2array(experimentsExcel(:,2)));
        directoriesDay2 = string(table2array(experimentsExcel(:,3)));
        directoriesDay3 = string(table2array(experimentsExcel(:,4)));
        directoriesAll = [directoriesDay1 directoriesDay2 directoriesDay3];
        
        daysCount = 3;
        miceCount = size(directoriesDay1, 1);
        imagingFrequency = 360;
        
        averageActivityForAllMiceAllDays3DMatrix = zeros(miceCount, daysCount, imagingFrequency);
        
        for dayIndex=1:daysCount
            
            averageActivityForAllMice = zeros(miceCount, imagingFrequency);
        
            for mouseIndex = 1:miceCount
        
                folderCurr = directoriesAll(mouseIndex, dayIndex);
                allAveragesLoaded = load(fullfile(folderCurr, "\AveragesData.mat"));
                averageActivityForAllMice(mouseIndex, :) = allAveragesLoaded.avgActivity;
                averageActivityForAllMiceAllDays3DMatrix(mouseIndex, dayIndex, :) = allAveragesLoaded.avgActivity;
            end
                
            plotFigureWithShade(averageActivityForAllMice, miceCount, imagingFrequency);
                
        end
    end

