function largeEventPercentage = calculateLargeEventPercentage(perMouse_allEventsAmpAllROIsPerLearningStage, meanAmplitudePerMouse, animalsCount, learningStagesCount, animalsNamesFields, experimentsLabels)

    largeEventPercentage = nan(animalsCount, learningStagesCount);

    for animalIndex = 1:animalsCount
        for learningStageIndex = 1:learningStagesCount
            currAnimalField = animalsNamesFields(animalIndex);
            currLearningField = experimentsLabels(learningStageIndex);
            currAmps = perMouse_allEventsAmpAllROIsPerLearningStage.(char(currAnimalField)).(char(currLearningField));
            largeEventsCount = sum(currAmps>meanAmplitudePerMouse(animalIndex));
            largeEventPercentage(animalIndex, learningStageIndex) = largeEventsCount/length(currAmps);
        end
    end

    

end
