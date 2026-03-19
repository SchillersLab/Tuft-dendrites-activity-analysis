function CreateFigureForAllEventsAndFillSlide(ppt, outputpath, daysLabels, groupsLabels, miceLabels, AllClustersData, daysCount, colorCodeGradient)
    
    import mlreportgen.ppt.*

    close all;

    f1 = figure; hold on;
    title("All events across days"); 
    
    f2 = figure; hold on;
    title("All events across days - normalized by trial count");


    legendsAll = [string(miceLabels.control) ; string(miceLabels.CNO)];

    xAxisPlot = 1:daysCount;
    for groupIndex = 1:length(groupsLabels)

        currGroupMouseCount = length(AllClustersData.AllEvents.(char(daysLabels(1))).(char(groupsLabels(groupIndex))).eventsAmount);
        
        % https://www.mathworks.com/matlabcentral/answers/1440139-how-to-set-plot-color-for
        % -n-curves-to-be-a-gradient-of-n-color-shades-between-light-blue-and-dark-bl
        lightCOLOR = colorCodeGradient(groupIndex*2-1, :);
        darkCOLOR = colorCodeGradient(groupIndex*2, :);
        GRADIENTflexible = @(i,currGroupMouseCount) lightCOLOR + (darkCOLOR-lightCOLOR)*((i-1)/(currGroupMouseCount-1));


        eventsCurrMouse.eventsAmount = zeros(1, daysCount);
        eventsCurrMouse.eventsAmountNormalizedByTC = zeros(1, daysCount);

        allMiceEvents.(char(groupsLabels(groupIndex))).eventsAmount = zeros(currGroupMouseCount, daysCount);
        allMiceEvents.(char(groupsLabels(groupIndex))).eventsAmountNormalizedByTC = zeros(currGroupMouseCount, daysCount);

        for mouseIndex = 1:currGroupMouseCount

            for dayIndex = 1:daysCount

                getCurrEvents = AllClustersData.AllEvents.(char(daysLabels(dayIndex))).(char(groupsLabels(groupIndex)));
                allMiceEvents.(char(groupsLabels(groupIndex))).eventsAmount(mouseIndex, dayIndex) = getCurrEvents.eventsAmount(mouseIndex);
                allMiceEvents.(char(groupsLabels(groupIndex))).eventsAmountNormalizedByTC(mouseIndex, dayIndex) = getCurrEvents.eventsAmountNormalizedByTC(mouseIndex);

            end % done all days for this specific mouse
            
            set(0, 'CurrentFigure', f1)
            plot(allMiceEvents.(char(groupsLabels(groupIndex))).eventsAmount(mouseIndex, :), '-o', 'Color', GRADIENTflexible(mouseIndex, currGroupMouseCount));
            set(0, 'CurrentFigure', f2)
            plot(xAxisPlot, allMiceEvents.(char(groupsLabels(groupIndex))).eventsAmountNormalizedByTC(mouseIndex, :), '-o', 'Color', GRADIENTflexible(mouseIndex, currGroupMouseCount));
            
        end


    end

    set(0, 'CurrentFigure', f1);
    legend(legendsAll);
    xticklabels(daysLabels);
    savetitle = sprintf('/AllEventsAcrossDays_eventsAmounts');
    mysave(f1, [outputpath, savetitle]);
    set(0, 'CurrentFigure', f2);
    legend(legendsAll);
    xticklabels(daysLabels);
    savetitle = sprintf('/AllEventsAcrossDays_eventsAmountsNormalizedByTC');
    mysave(f2, [outputpath, savetitle]);
    

    f3 = figure; hold on;
    f4 = figure; hold on;
    allfigures = [f3, f4];

    eventsLabels = ["eventsAmount" "eventsAmountNormalizedByTC"];

    for figureIndex = 1:length(allfigures)

        set(0, 'CurrentFigure', allfigures(figureIndex));
        meanEvents.control = mean(allMiceEvents.control.(char(eventsLabels(figureIndex))), 'omitnan');    
        stdEvents.control = std(allMiceEvents.control.(char(eventsLabels(figureIndex))), 'omitnan');
        plot(meanEvents.control,'r')
        up_Events = meanEvents.control + stdEvents.control/sqrt(length(miceLabels.control));
        down_Events = meanEvents.control - stdEvents.control/sqrt(length(miceLabels.control));
        x2=[1:daysCount,fliplr(1:daysCount)];
        inbetween=[up_Events, fliplr(down_Events)];
        h=fill(x2,inbetween,'r','facealpha',0.3,'EdgeColor', 'w')%'LneStyle','none');
        meanEvents.CNO = mean(allMiceEvents.CNO.(char(eventsLabels(figureIndex))), 'omitnan');    
        stdEvents.CNO = std(allMiceEvents.CNO.(char(eventsLabels(figureIndex))), 'omitnan');
        plot(meanEvents.CNO,'b')
        up_Events = meanEvents.CNO + stdEvents.CNO/sqrt(length(miceLabels.CNO));
        down_Events = meanEvents.CNO - stdEvents.CNO/sqrt(length(miceLabels.CNO));
        x3=[1:daysCount,fliplr(1:daysCount)];
        inbetween=[up_Events, fliplr(down_Events)];
        fill(x3,inbetween,'b','facealpha',0.3,'EdgeColor', 'w');
        xticklabels(daysLabels);
        legend('control', 'control SEM', 'CNO', 'CNO SEM');
        titlePlot1 = "All mice events";
        titlePlot2 = eventsLabels(figureIndex);
        title({titlePlot1, titlePlot2}); % breaking title to multiple lines
        savetitle = sprintf('/AllMiceAvg_acrossDays_%s', eventsLabels(figureIndex));
        mysave(allfigures(figureIndex), [outputpath, savetitle]);

    end


    set(0, 'CurrentFigure', f1);
    figSnapshotImage1 = "img_1.png";
    print(f1,"-dpng",figSnapshotImage1);
    picturesAll(1) = Picture(figSnapshotImage1);
    set(0, 'CurrentFigure', f2);
    figSnapshotImage2 = "img_2.png";
    print(f2,"-dpng",figSnapshotImage2);
    picturesAll(2) = Picture(figSnapshotImage2);
    set(0, 'CurrentFigure', f3);
    figSnapshotImage3 = "img_3.png";
    print(f3,"-dpng",figSnapshotImage3);
    picturesAll(3) = Picture(figSnapshotImage3);
    set(0, 'CurrentFigure', allfigures(1));
    figSnapshotImage4 = "img_4.png";
    print(f4,"-dpng",figSnapshotImage4);
    

    labelsAll = ["events amounts - individual mice" "events amounts normalized - individual mice" "events amounts - all mice" "events amounts normalized - all mice"];
    slideTitle = "All events for all clusters";
    PPTFiller.FillSlide(ppt,  'FourPictures', 4, slideTitle, picturesAll, labelsAll);
    
%     delete(f1); delete(f2);delete(f3);delete(f4);delete(f5);delete(f6);
%     delete(figSnapshotImage1);delete(figSnapshotImage2);delete(figSnapshotImage3);delete(figSnapshotImage4);delete(figSnapshotImage5);delete(figSnapshotImage6);
    close all; clear picturesAll; 

end
