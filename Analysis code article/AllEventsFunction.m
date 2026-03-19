function picBack = AllEventsFunction(allEventsTableCol, eventsCount, titleSend, titleSave, titleX, newFolder, xlimSent, ylimSent)
           
    import mlreportgen.ppt.*

            f1 = figure;
            histogram(allEventsTableCol, eventsCount);
            xlabel(titleX);
            if ~isnan(xlimSent)
                xlim([0 xlimSent]);
            end
            ylabel("count");
            if ~isnan(ylimSent)
                ylim([0 ylimSent]);
            end
            meanValue = mean(allEventsTableCol);
            medianValue = median(allEventsTableCol);
            hold on;
            line([meanValue, meanValue], ylim, 'Color', 'r', 'LineStyle', '--');
            line([medianValue, medianValue], ylim, 'Color', 'b', 'LineStyle', '--');
            title(titleSend);
            legend('events', 'mean', 'median');
            mysave(f1, [convertStringsToChars(newFolder + "\") ,titleSave]);
            getPic = [convertStringsToChars(newFolder + "\") ,titleSave, '.tif'];
            picBack = Picture(strcat(getPic));

end