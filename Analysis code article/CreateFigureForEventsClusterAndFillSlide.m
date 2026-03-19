function CreateFigureForEventsClusterAndFillSlide(ppt, outputpath, daysLabels, groupsLabels, miceLabels, colorCode, AllClustersData, currClusterBy, clusterIndex, daysCount, colorCodeGradient)
    
    import mlreportgen.ppt.*

    close all;

    f1 = figure; hold on;
    titlePlot1 = "Clustering " + currClusterBy + " - cluster " + clusterIndex;
    titlePlot2 = "events amounts across days";
    title({titlePlot1, titlePlot2}); % breaking title to multiple lines
    
    f2 = figure; hold on;
    titlePlot1 = "Clustering " + currClusterBy + " - cluster " + clusterIndex;
    titlePlot2 = "events amounts across days - normalized by trial count";
    title({titlePlot1, titlePlot2}); % breaking title to multiple lines

    f3 = figure; hold on;
    titlePlot1 = "Clustering " + currClusterBy + " - cluster " + clusterIndex;
    titlePlot2 = "events *percentage* across days";
    title({titlePlot1, titlePlot2}); % breaking title to multiple lines

    legendsAll = [string(miceLabels.control) ; string(miceLabels.CNO)];

    xAxisPlot = 1:daysCount;
    for groupIndex = 1:length(groupsLabels)

        colorPlot = char(colorCode(groupIndex));
        currGroupMouseCount = length(AllClustersData.(char(currClusterBy)).(char("cluster" + clusterIndex)).(char(daysLabels(1))).(char(groupsLabels(groupIndex))).eventsAmount);
        
        % https://www.mathworks.com/matlabcentral/answers/1440139-how-to-set-plot-color-for
        % -n-curves-to-be-a-gradient-of-n-color-shades-between-light-blue-and-dark-bl
        lightCOLOR = colorCodeGradient(groupIndex*2-1, :);
        darkCOLOR = colorCodeGradient(groupIndex*2, :);
        GRADIENTflexible = @(i,currGroupMouseCount) lightCOLOR + (darkCOLOR-lightCOLOR)*((i-1)/(currGroupMouseCount-1));


        eventsCurrMouse.eventsAmount = zeros(1, daysCount);
        eventsCurrMouse.eventsAmountNormalizedByTC = zeros(1, daysCount);
        eventsCurrMouse.eventsPercentage = zeros(1, daysCount);

        allMiceEvents.(char(groupsLabels(groupIndex))).eventsAmount = zeros(currGroupMouseCount, daysCount);
        allMiceEvents.(char(groupsLabels(groupIndex))).eventsAmountNormalizedByTC = zeros(currGroupMouseCount, daysCount);
        allMiceEvents.(char(groupsLabels(groupIndex))).eventsPercentage = zeros(currGroupMouseCount, daysCount);

        for mouseIndex = 1:currGroupMouseCount

            for dayIndex = 1:daysCount

                getCurrEvents = AllClustersData.(char(currClusterBy)).(char("cluster" + clusterIndex)).(char(daysLabels(dayIndex))).(char(groupsLabels(groupIndex)));
                allMiceEvents.(char(groupsLabels(groupIndex))).eventsAmount(mouseIndex, dayIndex) = getCurrEvents.eventsAmount(mouseIndex);
                allMiceEvents.(char(groupsLabels(groupIndex))).eventsAmountNormalizedByTC(mouseIndex, dayIndex) = getCurrEvents.eventsAmountNormalizedByTC(mouseIndex);
                allMiceEvents.(char(groupsLabels(groupIndex))).eventsPercentage(mouseIndex, dayIndex) = getCurrEvents.eventsPercentage(mouseIndex);

            end % done all days for this specific mouse
            
            set(0, 'CurrentFigure', f1)
            plot(allMiceEvents.(char(groupsLabels(groupIndex))).eventsAmount(mouseIndex, :), '-o', 'Color', GRADIENTflexible(mouseIndex, currGroupMouseCount));
            set(0, 'CurrentFigure', f2)
            plot(xAxisPlot, allMiceEvents.(char(groupsLabels(groupIndex))).eventsAmountNormalizedByTC(mouseIndex, :), '-o', 'Color', GRADIENTflexible(mouseIndex, currGroupMouseCount));
            set(0, 'CurrentFigure', f3)
            plot(xAxisPlot, allMiceEvents.(char(groupsLabels(groupIndex))).eventsPercentage(mouseIndex, :), '-o', 'Color', GRADIENTflexible(mouseIndex, currGroupMouseCount));
           
        end


    end

    set(0, 'CurrentFigure', f1);
    legend(legendsAll);
    xticklabels(daysLabels);
    savetitle = sprintf('/Clustering_%s_Cluster_%d_AcrossDays_eventsAmounts',  currClusterBy, clusterIndex);
    mysave(f1, [outputpath, savetitle]);
    set(0, 'CurrentFigure', f2);
    legend(legendsAll);
    xticklabels(daysLabels);
    savetitle = sprintf('/Clustering_%s_Cluster_%d_AcrossDays_eventsAmountsNormalizedByTC',  currClusterBy, clusterIndex);
    mysave(f2, [outputpath, savetitle]);
    set(0, 'CurrentFigure', f3);
    legend(legendsAll);
    xticklabels(daysLabels);
    savetitle = sprintf('/Clustering_%s_Cluster_%d_AcrossDays_eventsPercentage',  currClusterBy, clusterIndex);
    mysave(f3, [outputpath, savetitle]);


    f4 = figure; hold on;
    f5 = figure; hold on;
    f6 = figure; hold on;
    allfigures = [f4, f5, f6];
    [allfigures] = plotFiguresEventsAllMiceWithShade (allfigures, daysCount, allMiceEvents, miceLabels, daysLabels, currClusterBy, clusterIndex, outputpath);

    % https://www.mathworks.com/help/rptgen/ug/mlreportgen.ppt.picture-class.html
    % IMPORTANT: the same "...png" cannot be used twice, because it will
    % replace even the previous slides' content with the most recent
    % picture.
    % therefore we need to have a different name for each one of them
    % throughout the loops, this is done by using the indexing of
    % clusterinbg by and the indexing of the current cluster
    % also, it is mentioned in the link above we need to delete the png but
    % only after we close the ppt, this can't be done here because if we
    % close and reopen the same ppt it doesn't work and we get stuck with
    % one slide only (the first slide from the very first loop).
    set(0, 'CurrentFigure', f1);
    figSnapshotImage1 = "loop" +currClusterBy+ "-Cluster"+num2str(clusterIndex)+"_1.png";
    print(f1,"-dpng",figSnapshotImage1);
    picturesAll(1) = Picture(figSnapshotImage1);
    set(0, 'CurrentFigure', f2);
    figSnapshotImage2 = "loop" +currClusterBy+ "-Cluster"+num2str(clusterIndex)+"_2.png";
    print(f2,"-dpng",figSnapshotImage2);
    picturesAll(2) = Picture(figSnapshotImage2);
    set(0, 'CurrentFigure', f3);
    figSnapshotImage3 = "loop" +currClusterBy+ "-Cluster"+num2str(clusterIndex)+"_3.png";
    print(f3,"-dpng",figSnapshotImage3);
    picturesAll(3) = Picture(figSnapshotImage3);
    set(0, 'CurrentFigure', allfigures(1));
    figSnapshotImage4 = "loop" +currClusterBy+ "-Cluster"+num2str(clusterIndex)+"_4.png";
    print(allfigures(1),"-dpng",figSnapshotImage4);
    picturesAll(4) = Picture(figSnapshotImage4);
    set(0, 'CurrentFigure', allfigures(2));
    figSnapshotImage5 = "loop" +currClusterBy+ "-Cluster"+num2str(clusterIndex)+"_5.png";
    print(allfigures(2),"-dpng",figSnapshotImage5);
    picturesAll(5) = Picture(figSnapshotImage5);
    set(0, 'CurrentFigure', allfigures(3)); 
    figSnapshotImage6 = "loop" +currClusterBy+ "-Cluster"+num2str(clusterIndex)+"_6.png";
    print(allfigures(3),"-dpng",figSnapshotImage6);
    picturesAll(6) = Picture(figSnapshotImage6);

%     figure(7); imshow(figSnapshotImage5);

    labelsAll = ["events amounts - individual mice" "events amounts normalized - individual mice" "events percentages - individual mice" "events amounts - all mice" "events amounts normalized - all mice" "events percentages - all mice"];
    slideTitle = "Clustering " + currClusterBy + " - cluster " + clusterIndex;
    PPTFiller.FillSlide(ppt,  'SixPictures', 6, slideTitle, picturesAll, labelsAll);
    
%     delete(f1); delete(f2);delete(f3);delete(f4);delete(f5);delete(f6);
%     delete(figSnapshotImage1);delete(figSnapshotImage2);delete(figSnapshotImage3);delete(figSnapshotImage4);delete(figSnapshotImage5);delete(figSnapshotImage6);
    close all; clear picturesAll; 

end
