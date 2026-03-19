function expert_compareAmplitudesCtrlCNO
    
    folderPath = 'C:\Users\Jackie\Dropbox (Technion Dropbox)\Maisan - 2ph Experiments\Manuscript - Thalamocortical\Figures\Figure 4 new - CNO all\V01\Amplitudes\Expert-Control vs. CNO';
    load('\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\Amplitudes\Run60 - control mice good - N = 10\workspace.mat');
    ctrl_avg = cell2mat(struct2cell(AvgPerMousePerDay_MinusBaseline));
    expert_ctrl_avg = ctrl_avg(:, 3);

    load('\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Analysis\Amplitudes\Run64 - CNO mice good - N=7+2\workspace.mat');
    cno_avg = cell2mat(struct2cell(AvgPerMousePerDay_MinusBaseline));
    expert_cno_avg = cno_avg(:, 4);

    maxlength = max(length(expert_ctrl_avg), length(expert_cno_avg));
    if maxlength > length(expert_ctrl_avg)
        padded_expert_ctrl_avg = nan(1, maxlength);
        padded_expert_ctrl_avg(1:length(expert_ctrl_avg)) = expert_ctrl_avg;
        expert_ctrl_avg = padded_expert_ctrl_avg';
    elseif maxlength > length(expert_cno_avg)
        padded_expert_cno_avg = nan(1, maxlength);
        padded_expert_cno_avg(1:length(expert_cno_avg)) = expert_cno_avg;
        expert_cno_avg = padded_expert_cno_avg';
    end

    matrix_expert_comparison = nan(maxlength, 2);
    matrix_expert_comparison(:, 1) = expert_ctrl_avg;
    matrix_expert_comparison(:, 2) = expert_cno_avg;

    expert_color_ctrl = [90 130 126]/250;
    expert_color_CNO = [132 174 146]/250;
    currColors = [expert_color_ctrl; expert_color_CNO];
    xLabels = ["Expert-Control" "Expert-CNO"];

    f_figure = figure;
    nexttile; hold on;
    coloredBoxTile(matrix_expert_comparison, currColors, xLabels, "Expert Stage - Ctrl vs. CNO group - Avg. Amplitudes");
    [h, p] = ttest(expert_ctrl_avg, expert_cno_avg);
    mysave(f_figure, [folderPath, '/f_ExpertCtrlCNO_AvgAmp']);
    save(fullfile(folderPath, 'workspace.mat'));

end
