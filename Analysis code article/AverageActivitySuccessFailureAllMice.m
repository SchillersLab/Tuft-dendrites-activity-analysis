%% load data 
close all; 
clear;

load('\\192.114.20.109\e\Maisan\2ph experiments\Analysis\Average Activity Analysis\Run25 - without CT47 with CT49 - day0,4,9 - minusBaselineFromAvg\ComparisonsData.mat');
startDay = 2;
folder= '\\192.114.20.109\e\Maisan\2ph experiments\Analysis\Average Activity Analysis\Success Failure';
runNumber = '\Run5';
savepath = strcat(folder, runNumber);
mkNewFolder(savepath);



% compare successes between control mice across days
daysCount = size(all_mice_control{1}.day, 2);
miceCountControl = size(all_mice_control, 2);
miceCountCNO = size(all_mice_CNO, 2);

successActivityControl = cell(daysCount, miceCountControl);
successActivityControl_MinusBaseline = cell(daysCount, miceCountControl);
failureActivityControl = cell(daysCount, miceCountControl);
failureActivityControl_MinusBaseline = cell(daysCount, miceCountControl);
successActivityCNO = cell(daysCount, miceCountCNO);
successActivityCNO_MinusBaseline = cell(daysCount, miceCountCNO);
failureActivityCNO = cell(daysCount, miceCountCNO);
failureActivityCNO_MinusBaseline = cell(daysCount, miceCountCNO);


range = (120:180);
maxBetweenRangeFailureControl = zeros(miceCountControl, daysCount);
meanBetweenRangeFailureControl = zeros(miceCountControl, daysCount);
maxBetweenRangeFailureControl_MinusBaseline = zeros(miceCountControl, daysCount);
meanBetweenRangeFailureControl_MinusBaseline = zeros(miceCountControl, daysCount);
diffBetweenRangeFailureControl = zeros(miceCountControl, daysCount);
maxBetweenRangeFailureCNO = zeros(miceCountCNO, daysCount);
meanBetweenRangeFailureCNO = zeros(miceCountCNO, daysCount);
maxBetweenRangeFailureCNO_MinusBaseline = zeros(miceCountCNO, daysCount);
meanBetweenRangeFailureCNO_MinusBaseline = zeros(miceCountCNO, daysCount);
diffBetweenRangeFailureCNO = zeros(miceCountCNO, daysCount);

rangeToMinus = (1:119);

p_max = zeros(1,daysCount);
h_max = zeros(1,daysCount);
p_mean = zeros(1,daysCount);
h_mean = zeros(1,daysCount);
p_diff = zeros(1,daysCount);
h_diff = zeros(1,daysCount);
p_mean_MinusBaseline = zeros(1,daysCount);
h_mean_MinusBaseline = zeros(1,daysCount);
p_max_MinusBaseline = zeros(1,daysCount);
h_max_MinusBaseline = zeros(1,daysCount);


figureindx = [1,4 ; 2,5 ; 3,6];
for i=1:12
    figure(i); hold on;
    xticks(0:30:360);
    xticklabels(0:12);
    xlim([0 360]);
end

daysLabels = ["day0" "day4" "day9"];
imagingFrequency=360;

ControlMice3DMatrixSuccess = zeros(miceCountControl, imagingFrequency, daysCount);
ControlMice3DMatrixSuccess_MinusBaseline = zeros(miceCountControl, imagingFrequency, daysCount);
ControlMice3DMatrixFailure = zeros(miceCountControl, imagingFrequency, daysCount);
ControlMice3DMatrixFailure_MinusBaseline = zeros(miceCountControl, imagingFrequency, daysCount);

CNOMice3DMatrixSuccess = zeros(miceCountCNO, imagingFrequency, daysCount);
CNOMice3DMatrixSuccess_MinusBaseline = zeros(miceCountCNO, imagingFrequency, daysCount);
CNOMice3DMatrixFailure = zeros(miceCountCNO, imagingFrequency, daysCount);
CNOMice3DMatrixFailure_MinusBaseline = zeros(miceCountCNO, imagingFrequency, daysCount);


for dayIndx=startDay:daysCount
    for mouseIndx=1:miceCountControl
        % for each mouse we get the avg of the success trials alone and avg
        % of failure trials alone
        currentMouse = all_mice_control{mouseIndx};

        successActivityControl{dayIndx, mouseIndx} = currentMouse.day(dayIndx).activity(currentMouse.day(dayIndx).behav==1,:);
        figure (figureindx(dayIndx, 1)) % figure for successful trials
        plot(mean(successActivityControl{dayIndx, mouseIndx}));
        titlePS = sprintf('average successful trials for all control mice - day %s',  daysLabels(dayIndx));
        title(titlePS);
        ControlMice3DMatrixSuccess(mouseIndx, :, dayIndx) = mean(successActivityControl{dayIndx, mouseIndx});

        getMeanData = mean(successActivityControl{dayIndx, mouseIndx});
        baselineRangeData = getMeanData(rangeToMinus);
        baselineToMinus = mean(baselineRangeData);
        successActivityControl_MinusBaseline{dayIndx, mouseIndx} = successActivityControl{dayIndx, mouseIndx}-baselineToMinus;
        ControlMice3DMatrixSuccess_MinusBaseline(mouseIndx, :, dayIndx) = mean(successActivityControl_MinusBaseline{dayIndx, mouseIndx});


        failureActivityControl{dayIndx, mouseIndx} = currentMouse.day(dayIndx).activity(currentMouse.day(dayIndx).behav==0,:);
        figure (figureindx(dayIndx, 2)) % figure for failure trials
        plot(mean(failureActivityControl{dayIndx, mouseIndx}));
        titlePF = sprintf('average failure trials for all control mice - day %s',  daysLabels(dayIndx));
        title(titlePF);
        ControlMice3DMatrixFailure(mouseIndx, :, dayIndx) = mean(failureActivityControl{dayIndx, mouseIndx});

        getMeanData = mean(failureActivityControl{dayIndx, mouseIndx}, 1);
        baselineRangeData = getMeanData(rangeToMinus);
        baselineToMinus = mean(baselineRangeData);
        failureActivityControl_MinusBaseline{dayIndx, mouseIndx} = failureActivityControl{dayIndx, mouseIndx}-baselineToMinus;
        ControlMice3DMatrixFailure_MinusBaseline(mouseIndx, :, dayIndx) = mean(failureActivityControl_MinusBaseline{dayIndx, mouseIndx});

        getRangeToCheckFailureControl = ControlMice3DMatrixFailure(mouseIndx, range, dayIndx);
        getRangeToCheckFailureControl_MinusBaseline = ControlMice3DMatrixFailure_MinusBaseline(mouseIndx, range, dayIndx);
        maxBetweenRangeFailureControl(mouseIndx, dayIndx) = max(getRangeToCheckFailureControl);
        maxBetweenRangeFailureControl_MinusBaseline(mouseIndx, dayIndx) = max(getRangeToCheckFailureControl_MinusBaseline);
        meanBetweenRangeFailureControl(mouseIndx, dayIndx) = mean(getRangeToCheckFailureControl);
        meanBetweenRangeFailureControl_MinusBaseline(mouseIndx, dayIndx) = mean(getRangeToCheckFailureControl_MinusBaseline);
        diffBetweenRangeFailureControl(mouseIndx, dayIndx) = max(getRangeToCheckFailureControl) - getRangeToCheckFailureControl(1);
    end

    figOffset = 6;

    for mouseIndx=1:miceCountCNO
        % for each mouse we get the avg of the success trials alone and avg
        % of failure trials alone
        currentMouse = all_mice_CNO{mouseIndx};

        successActivityCNO{dayIndx, mouseIndx} = currentMouse.day(dayIndx).activity(currentMouse.day(dayIndx).behav==1,:);
        figure (figureindx(dayIndx, 1)+figOffset) % figure for successful trials
        plot(mean(successActivityCNO{dayIndx, mouseIndx}));
        titlePS = sprintf('average successful trials for all CNO mice - day %s',  daysLabels(dayIndx));
        title(titlePS);
        CNOMice3DMatrixSuccess(mouseIndx, :, dayIndx) = mean(successActivityCNO{dayIndx, mouseIndx});

        % get success values for day 9 only in CNO group because in the CNO
        % sessions there are no successes
        if dayIndx == 3
            getMeanData = mean(successActivityCNO{dayIndx, mouseIndx}, 1);
            baselineRangeData = getMeanData(rangeToMinus);
            baselineToMinus = mean(baselineRangeData);
            successActivityCNO_MinusBaseline{dayIndx, mouseIndx} = successActivityCNO{dayIndx, mouseIndx}-baselineToMinus;
            CNOMice3DMatrixSuccess_MinusBaseline(mouseIndx, :, dayIndx) = mean(successActivityCNO_MinusBaseline{dayIndx, mouseIndx});
        end
       

        failureActivityCNO{dayIndx, mouseIndx} = currentMouse.day(dayIndx).activity(currentMouse.day(dayIndx).behav==0,:);
        figure (figureindx(dayIndx, 2)+figOffset) % figure for failure trials
        plot(mean(failureActivityCNO{dayIndx, mouseIndx}));
        titlePF = sprintf('average failure trials for all CNO mice - day %s',  daysLabels(dayIndx));
        title(titlePF);
        CNOMice3DMatrixFailure(mouseIndx, :, dayIndx) = mean(failureActivityCNO{dayIndx, mouseIndx});

        getMeanData = mean(failureActivityCNO{dayIndx, mouseIndx});
        baselineRangeData = getMeanData(rangeToMinus);
        baselineToMinus = mean(baselineRangeData);
        failureActivityCNO_MinusBaseline{dayIndx, mouseIndx} = failureActivityCNO{dayIndx, mouseIndx}-baselineToMinus;
        CNOMice3DMatrixFailure_MinusBaseline(mouseIndx, :, dayIndx) = mean(failureActivityCNO_MinusBaseline{dayIndx, mouseIndx});


        getRangeToCheckFailureCNO = CNOMice3DMatrixFailure(mouseIndx, range, dayIndx);
        getRangeToCheckFailureCNO_MinusBaseline = CNOMice3DMatrixFailure_MinusBaseline(mouseIndx, range, dayIndx);
        maxBetweenRangeFailureCNO(mouseIndx, dayIndx) = max(getRangeToCheckFailureCNO);
        maxBetweenRangeFailureCNO_MinusBaseline(mouseIndx, dayIndx) = max(getRangeToCheckFailureCNO_MinusBaseline);
        meanBetweenRangeFailureCNO(mouseIndx, dayIndx) = mean(getRangeToCheckFailureCNO);
        meanBetweenRangeFailureCNO_MinusBaseline(mouseIndx, dayIndx) = mean(getRangeToCheckFailureCNO_MinusBaseline);
        diffBetweenRangeFailureCNO(mouseIndx, dayIndx) = max(getRangeToCheckFailureCNO) - getRangeToCheckFailureCNO(1);


    end


    [p_max(dayIndx),h_max(dayIndx)] = ranksum(maxBetweenRangeFailureControl(:, dayIndx),maxBetweenRangeFailureCNO(:, dayIndx));
    [p_max_MinusBaseline(dayIndx),h_max_MinusBaseline(dayIndx)] = ranksum(maxBetweenRangeFailureControl_MinusBaseline(:, dayIndx),maxBetweenRangeFailureCNO_MinusBaseline(:, dayIndx));
    [p_mean(dayIndx),h_mean(dayIndx)] = ranksum(meanBetweenRangeFailureControl(:, dayIndx),meanBetweenRangeFailureCNO(:, dayIndx));
    [p_mean_MinusBaseline(dayIndx),h_mean_MinusBaseline(dayIndx)] = ranksum(meanBetweenRangeFailureControl_MinusBaseline(:, dayIndx),meanBetweenRangeFailureCNO_MinusBaseline(:, dayIndx));
    [p_diff(dayIndx),h_diff(dayIndx)] = ranksum(diffBetweenRangeFailureControl(:, dayIndx),diffBetweenRangeFailureCNO(:, dayIndx));

end

SFLabels = ["Success" "Failure"];
for sf=1:2
    for dayIndx=1:daysCount
        offset = (sf-1)*daysCount;
        f = figure(dayIndx+offset);
        titleSave = sprintf('/%sTrialsAverageAllMice_day%s',  SFLabels(sf), daysLabels(dayIndx));
        mysave(f, [savepath, titleSave]);
    end
end

close all;




for dayIndx=1:daysCount
    f1 = figure; hold on;
    twoDSuccess = ControlMice3DMatrixSuccess(:, :, dayIndx);
    averageActivitySuccess = mean(twoDSuccess);
    stdAvgSuccess = std(twoDSuccess);
    plot(averageActivitySuccess);
    up_std_success= averageActivitySuccess + stdAvgSuccess/sqrt(miceCountControl);
    down_std_success = averageActivitySuccess - stdAvgSuccess/sqrt(miceCountControl);
    x2=[1:imagingFrequency,fliplr(1:imagingFrequency)];
    inbetween=[up_std_success, fliplr(down_std_success)];
    h=fill(x2,inbetween,'b','facealpha',0.3,'EdgeColor', 'w')%'LneStyle','none');

    twoDFailure = ControlMice3DMatrixFailure(:, :, dayIndx);
    averageActivityFailure = mean(twoDFailure);
    stdAvgFailure = std(twoDFailure);
    plot(averageActivityFailure);
    up_std_Failure= averageActivityFailure + stdAvgFailure/sqrt(miceCountControl);
    down_std_Failure = averageActivityFailure - stdAvgFailure/sqrt(miceCountControl);
    x2=[1:imagingFrequency,fliplr(1:imagingFrequency)];
    inbetween=[up_std_Failure, fliplr(down_std_Failure)];
    h=fill(x2,inbetween,'r','facealpha',0.3,'EdgeColor', 'w')%'LneStyle','none');
    xticks(0:30:360);
    xticklabels(0:12);

    titlePS = sprintf('Success vs failure trials for all mice - %s',  daysLabels(dayIndx));
    title(titlePS);
    legend('Success', 'Success error', 'Failure', 'Failure error');
    titleSave = sprintf('/SuccessFailureAverageAllMice_day%s', daysLabels(dayIndx));
    mysave(f1, [savepath, titleSave]);
    close all;


    f2 = figure; hold on;

    twoDFailure = ControlMice3DMatrixFailure(:, :, dayIndx);
    averageActivityFailure = mean(twoDFailure);
    stdAvgFailure = std(twoDFailure);
    plot(averageActivityFailure);
    up_std_Failure= averageActivityFailure + stdAvgFailure/sqrt(miceCountControl);
    down_std_Failure = averageActivityFailure - stdAvgFailure/sqrt(miceCountControl);
    x2=[1:imagingFrequency,fliplr(1:imagingFrequency)];
    inbetween=[up_std_Failure, fliplr(down_std_Failure)];
    h=fill(x2,inbetween,'b','facealpha',0.3,'EdgeColor', 'w')%'LneStyle','none');
    xticks(0:30:360);
    xticklabels(0:12);

    twoDFailureCNO = CNOMice3DMatrixFailure(:, :, dayIndx);
    averageActivityFailureCNO = mean(twoDFailureCNO);
    stdAvgFailureCNO = std(twoDFailureCNO);
    plot(averageActivityFailureCNO);
    up_std_FailureCNO= averageActivityFailureCNO + stdAvgFailureCNO/sqrt(miceCountCNO);
    down_std_FailureCNO = averageActivityFailureCNO - stdAvgFailureCNO/sqrt(miceCountCNO);
    x2=[1:imagingFrequency,fliplr(1:imagingFrequency)];
    inbetween=[up_std_FailureCNO, fliplr(down_std_FailureCNO)];
    h=fill(x2,inbetween,'r','facealpha',0.3,'EdgeColor', 'w')%'LneStyle','none');
    xticks(0:30:360);
    xticklabels(0:12);

    titlePFailureControlCNO = sprintf('Failure trials for control and CNO mice - %s',  daysLabels(dayIndx));
    title(titlePFailureControlCNO);
    legend('Control', 'Control error', 'CNO', 'CNO error');
    titleSave = sprintf('/FailureControlCNOMice_day%s', daysLabels(dayIndx));
    mysave(f2, [savepath, titleSave]);


    f3 = figure; hold on;

    twoDFailure_MinusBaseline = ControlMice3DMatrixFailure_MinusBaseline(:, :, dayIndx);
    averageActivityFailure_MinusBaseline = mean(twoDFailure_MinusBaseline);
    stdAvgFailure_MinusBaseline = std(twoDFailure_MinusBaseline);
    plot(averageActivityFailure_MinusBaseline);
    up_std_Failure_MinusBaseline= averageActivityFailure_MinusBaseline + stdAvgFailure_MinusBaseline/sqrt(miceCountControl);
    down_std_Failure_MinusBaseline = averageActivityFailure_MinusBaseline - stdAvgFailure_MinusBaseline/sqrt(miceCountControl);
    x2=[1:imagingFrequency,fliplr(1:imagingFrequency)];
    inbetween=[up_std_Failure_MinusBaseline, fliplr(down_std_Failure_MinusBaseline)];
    h=fill(x2,inbetween,'b','facealpha',0.3,'EdgeColor', 'w')%'LneStyle','none');
    xticks(0:30:360);
    xticklabels(0:12);

    twoDFailureCNO_MinusBaseline = CNOMice3DMatrixFailure_MinusBaseline(:, :, dayIndx);
    averageActivityFailureCNO_MinusBaseline = mean(twoDFailureCNO_MinusBaseline);
    stdAvgFailureCNO_MinusBaseline = std(twoDFailureCNO_MinusBaseline);
    plot(averageActivityFailureCNO_MinusBaseline);
    up_std_FailureCNO_MinusBaseline= averageActivityFailureCNO_MinusBaseline + stdAvgFailureCNO_MinusBaseline/sqrt(miceCountCNO);
    down_std_FailureCNO_MinusBaseline = averageActivityFailureCNO_MinusBaseline - stdAvgFailureCNO_MinusBaseline/sqrt(miceCountCNO);
    x2=[1:imagingFrequency,fliplr(1:imagingFrequency)];
    inbetween=[up_std_FailureCNO_MinusBaseline, fliplr(down_std_FailureCNO_MinusBaseline)];
    h=fill(x2,inbetween,'r','facealpha',0.3,'EdgeColor', 'w');%'LneStyle','none');
    xticks(0:30:360);
    xticklabels(0:12);

    titlePFailureControlCNO = sprintf('Failure trials for control and CNO mice - _MinusBaseline - %s',  daysLabels(dayIndx));
    title(titlePFailureControlCNO);
    legend('Control', 'Control error', 'CNO', 'CNO error');
    titleSave = sprintf('/FailureControlCNOMice_MinusBaseline_%s', daysLabels(dayIndx));
    mysave(f3, [savepath, titleSave]);

    f4 = figure; hold on;
    twoDSuccess_MinusBaseline = ControlMice3DMatrixSuccess_MinusBaseline(:, :, dayIndx);
    averageActivitySuccess_MinusBaseline = mean(twoDSuccess_MinusBaseline);
    stdAvgSuccess_MinusBaseline = std(twoDSuccess_MinusBaseline);
    plot(averageActivitySuccess_MinusBaseline);
    up_std_success_MinusBaseline= averageActivitySuccess_MinusBaseline + stdAvgSuccess_MinusBaseline/sqrt(miceCountControl);
    down_std_success_MinusBaseline = averageActivitySuccess_MinusBaseline - stdAvgSuccess_MinusBaseline/sqrt(miceCountControl);
    x2=[1:imagingFrequency,fliplr(1:imagingFrequency)];
    inbetween=[up_std_success_MinusBaseline, fliplr(down_std_success_MinusBaseline)];
    h=fill(x2,inbetween,'k','facealpha',0.3,'EdgeColor', 'w')%'LneStyle','none');
    plot(averageActivityFailure_MinusBaseline);
    x2=[1:imagingFrequency,fliplr(1:imagingFrequency)];
    inbetween=[up_std_Failure_MinusBaseline, fliplr(down_std_Failure_MinusBaseline)];
    h=fill(x2,inbetween,'b','facealpha',0.3,'EdgeColor', 'w')%'LneStyle','none');
    plot(averageActivityFailureCNO_MinusBaseline);
    x2=[1:imagingFrequency,fliplr(1:imagingFrequency)];
    inbetween=[up_std_FailureCNO_MinusBaseline, fliplr(down_std_FailureCNO_MinusBaseline)];
    h=fill(x2,inbetween,'r','facealpha',0.3,'EdgeColor', 'w');%'LneStyle','none');
    xticks(0:30:360);
    xticklabels(0:12);

    titlePFailureControlCNO = sprintf('F/S trials for control mice, failure trials for CNO - _MinusBaseline - %s',  daysLabels(dayIndx));
    title(titlePFailureControlCNO);
    legend('Control Success', 'Control Success error', 'Control Failure', 'Control Failure error', 'CNO Failure', 'CNO Failure error');
    titleSave = sprintf('/FailureSuccessControlFailureCNOMice_MinusBaseline_%s', daysLabels(dayIndx));
    mysave(f4, [savepath, titleSave]);

    if dayIndx==3

        f5 = figure; hold on;
        plot(averageActivitySuccess_MinusBaseline);
        x2=[1:imagingFrequency,fliplr(1:imagingFrequency)];
        inbetween=[up_std_success_MinusBaseline, fliplr(down_std_success_MinusBaseline)];
        h=fill(x2,inbetween,'k','facealpha',0.3,'EdgeColor', 'w')%'LneStyle','none');
        plot(averageActivityFailure_MinusBaseline);
        x2=[1:imagingFrequency,fliplr(1:imagingFrequency)];
        inbetween=[up_std_Failure_MinusBaseline, fliplr(down_std_Failure_MinusBaseline)];
        h=fill(x2,inbetween,'b','facealpha',0.3,'EdgeColor', 'w')%'LneStyle','none');
        twoDSuccessCNO_MinusBaseline = CNOMice3DMatrixSuccess_MinusBaseline(:, :, dayIndx);
        averageActivitySuccessCNO_MinusBaseline = mean(twoDSuccessCNO_MinusBaseline);
        stdAvgSuccessCNO_MinusBaseline = std(twoDSuccessCNO_MinusBaseline);
        plot(averageActivitySuccessCNO_MinusBaseline);
        up_std_successCNO_MinusBaseline= averageActivitySuccessCNO_MinusBaseline + stdAvgSuccessCNO_MinusBaseline/sqrt(miceCountControl);
        down_std_successCNO_MinusBaseline = averageActivitySuccessCNO_MinusBaseline - stdAvgSuccessCNO_MinusBaseline/sqrt(miceCountControl);
        x2=[1:imagingFrequency,fliplr(1:imagingFrequency)];
        inbetween=[up_std_successCNO_MinusBaseline, fliplr(down_std_successCNO_MinusBaseline)];
        h=fill(x2,inbetween,'y','facealpha',0.3,'EdgeColor', 'w')%'LneStyle','none');
        plot(averageActivityFailureCNO_MinusBaseline);
        x2=[1:imagingFrequency,fliplr(1:imagingFrequency)];
        inbetween=[up_std_FailureCNO_MinusBaseline, fliplr(down_std_FailureCNO_MinusBaseline)];
        h=fill(x2,inbetween,'r','facealpha',0.3,'EdgeColor', 'w');%'LneStyle','none');
        twoDSuccessCNO_MinusBaseline = ControlMice3DMatrixSuccess_MinusBaseline(:, :, dayIndx);
        averageActivitySuccessCNO_MinusBaseline = mean(twoDSuccessCNO_MinusBaseline);
        stdAvgSuccessCNO_MinusBaseline = std(twoDSuccessCNO_MinusBaseline);
        
        xticks(0:30:360);
        xticklabels(0:12);
        titlePFailureControlCNO = sprintf('F/S trials for control and CNO mice - _MinusBaseline - %s',  daysLabels(dayIndx));
        title(titlePFailureControlCNO);
        legend('Control Success', 'Control Success error', 'Control Failure', 'Control Failure error', 'CNO Success', 'CNO Success error', 'CNO Failure', 'CNO Failure error');
        titleSave = sprintf('/FailureSuccessControlCNOMice_MinusBaseline_%s', daysLabels(dayIndx));
        mysave(f5, [savepath, titleSave]);


    end


    close all;

end



save([fullfile(savepath, '\SuccessFailureAveragesDataAllMice.mat')], 'p_max', 'h_max','p_mean', 'h_mean', 'p_diff', 'h_diff', ...
    'p_mean_MinusBaseline', 'h_mean_MinusBaseline', 'p_max_MinusBaseline', 'h_max_MinusBaseline', 'experimentsExcelCNO', 'experimentsExcelControl', ...
    'ControlMice3DMatrixSuccess', 'ControlMice3DMatrixFailure', 'CNOMice3DMatrixFailure', ...
    'ControlMice3DMatrixFailure_MinusBaseline', 'CNOMice3DMatrixFailure_MinusBaseline');

clear all;
close all;






% m = mean(successActivity{1, 1})

% m1 = mean(successActivity{1, :})



% mc=all_mice_CNO{1};
% bc=mc.day(2).behav;
% 
% 
% m=all_mice_control{4};
% b=m.day(2).behav;
% 
% 
% figure 
% d=3;
% hold on 
% plot(mean(m.day(d).activity(m.day(d).behav==0,:)),'b')
% plot(mean(mc.day(d).activity(mc.day(d).behav==0,:)),'r')
% 
% imagesc(m.day(2).activity(b==1))
