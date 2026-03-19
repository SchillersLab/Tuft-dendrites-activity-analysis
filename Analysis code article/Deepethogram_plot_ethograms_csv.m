function Deepethogram_plot_ethograms_csv
% set the path and files
files_path = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Videos\CN4\Fixed\23_07_20 HR tuft control\Train\Exp_2024_02_19_16_20_56_deepethogram\DATA\all trials predictions';

% do you want to make perch = 0 and table = 0 if they are ==1 at the same
% time that another event is occuring?
doRemoveOnesFromPerchAndTable = 0;

files_path_and_name_predictions = [files_path, '\trial*_predictions.csv'];
files_path_and_name_labels = [files_path, '\trial*_labels.csv'];

files_predictions = dir(files_path_and_name_predictions);
files_labels = dir(files_path_and_name_labels);

files = [files_predictions; files_labels];


% files_path_and_name = [files_path, '\trial*_predictions.csv'];
% files = dir(files_path_and_name);

% files_path_and_name = '\\192.114.20.62\e\Maisan (Jackie-C-Analys)\2ph Experiments\Videos\CT93\fixed videos\23_03_27 HR tuft control\Figures\DATA\all trials predictions\trial*_predictions.csv';

% set the labels you want to plot
names = {'Perch','Lift','Reach','Sup','Grab','AtMouth', 'BackPerch','Grab_nonPellet', 'AtMouth_nonPellet', 'Table', 'background'};

whiteLabel = 'background';
whiteLabel1 = 'Perch';
whiteLabel2 = 'Table';

% whiteLabel3 = 'Grab_nonPellet';
% whiteLabel4 = 'AtMouth_nonPellet';


for fi = 1%
    M = readtable(fullfile(files(fi).folder, files(fi).name));
    
    if (doRemoveOnesFromPerchAndTable)
        M = deepethogram_RemoveMultipleOnes(M);
    end
   
    X = zeros(size(M.Variables, 1), length(files));
    for i = 1:length(names)
        inds = find(M.(names{i}));
        X(inds, fi) = i;
    end


    clrmap = colormap(jet);
    clrmap = interp1(linspace(0, 1, size(clrmap, 1)), clrmap, linspace(0, 1, length(names)));
    clrmap(find(strcmp(names, whiteLabel)), :) = [1 1 1];
    clrmap(find(strcmp(names, whiteLabel1)), :) = [1 1 1];
    clrmap(find(strcmp(names, whiteLabel2)), :) = [1 1 1];
%     clrmap(find(strcmp(names, whiteLabel3)), :) = [1 1 1];
%     clrmap(find(strcmp(names, whiteLabel4)), :) = [1 1 1];

% clrmap = cat(1, [1 1 1], clrmap);

end
for fi = 2:length(files)
    M = readtable(fullfile(files(fi).folder, files(fi).name));

     if (doRemoveOnesFromPerchAndTable)
        M = deepethogram_RemoveMultipleOnes(M);
     end
    
    for i = 1:length(names)
        inds = find(M.(names{i}));
        X(inds, fi) = i;
    end
end

f_ethogram = figure;

imagesc(linspace(-4, 8, 2400), 1:size(X, 2), X');
colormap(clrmap);
c=colorbar;
for i=1:length(names)
    names1{i} = names{i};
    names1{i}(names1{i} == '_') = ' ';
end
c.Ticks=0:length(names1);
c.TickLabels=cat(2, {''},names1);

mysave(f_ethogram, [files_path, '/ethogram']);

close all;