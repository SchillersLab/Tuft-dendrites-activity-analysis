function createSuccessFailureArray

savepath = "\\192.114.20.109\e\Maisan\2ph experiments\Analysis\CT75\22_11_28 HR tuft control";
trialCount = 50;
all = zeros(1, trialCount);
successIndxes =  [8 19 20 26 30 31 37 38 42 49];

for i=1:length(successIndxes)
    all(successIndxes(i)) = 1;
end

failureIndexes = find(all==0);

 save([fullfile(savepath, '\SuccessFailureIndexes.mat')], 'all', 'successIndxes', 'failureIndexes');



end