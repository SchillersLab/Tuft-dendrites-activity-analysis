function c = createColorsMatrixExpertCNO(numColorsNeeded)

         % RGB values
           CNO_color = [0.8500 0.3250 0.0980];
           expert_color = [0.4660 0.6740 0.1880];
        rgbValues = [
            
            expert_color;
            CNO_color;
            0.72 0.72 0.72;
            0.4940 0.1840 0.5560;
            0.9290 0.6940 0.1250;
            0.3010 0.7450 0.9330;
            0.6350 0.0780 0.1840;
            0.7800 0.7800 0.7800;
            0.8280 0.9560 0.4360;
            0.8000 0.7640 0.9240;
            0.9800 0.5400 0.5600
        ];
    
        % Initialize color array
        c = zeros(numColorsNeeded, 3);
        
        % Assign RGB values based on the given array and fill the rest with random colors
        for i = 1:numColorsNeeded
            if i <= size(rgbValues, 1)
                c(i, :) = rgbValues(i, :);
            else
                c(i, :) = rand(1, 3);
            end
        end
        
  



end