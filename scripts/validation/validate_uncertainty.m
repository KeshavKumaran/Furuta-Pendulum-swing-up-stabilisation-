% Names give the parameter and percent of nominal, e.g. mp80 = 0.8*mp.
fields = ["mp","mp","mr","mr","bp","bp","br","br"];
percent = [80 120 80 120 50 150 50 150];
plants = repmat(parameters(),8,1);
for j = 1:numel(fields)
    plant = parameters();
    key = fields(j);
    plant.(key) = plant.(key)*percent(j)/100;
    plants(j) = derived_parameters(plant);
end
uncertainty = validation_cases("uncertainty",fields+string(percent), ...
    repmat([0 pi 0 0],8,1),plants);
