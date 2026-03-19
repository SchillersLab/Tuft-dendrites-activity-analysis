function createSuccessFailureArray

savepath = "\\192.114.20.109\e\Maisan\2ph experiments\Analysis\CT35\22_02_10-HandReach-Tuft";
trialCount = 50;
all = zeros(1, trialCount);
successIndxes = [1 2 4 6 7 10 11 15:17 22:26 28:33 38:40 44 47:48 50];
noMovementIndexes = [];

for i=1:length(successIndxes)
    all(successIndxes(i)) = 1;
end

for i=1:length(noMovementIndexes)
    all(noMovementIndexes(i)) = -1;
end


failureIndexes = find(all==0);

 save([fullfile(savepath, '\SuccessFailureIndexes.mat')], 'all', 'successIndxes', 'failureIndexes', 'noMovementIndexes');



end