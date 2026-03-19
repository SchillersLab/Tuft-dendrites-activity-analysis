function successRates_3stages

    colorBeg = [234, 185, 50] / 255;    % For 0 <= y < 0.2
    colorMid = [106, 183, 193] / 255;    % For 0.2 <= y < 0.4
    colorExp = [75, 109, 51] / 255;    % For y >= 0.4
    currcolors = [colorBeg; colorMid; colorExp];
    % load data
    load('\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\Behavioral\Run9 - control mice - updated\workspace.mat');

    f = figure; nexttile; hold on;
    coloredBoxTile(experimentsSR, currcolors,xLabels, "Success Rates Across Days");
    
end

