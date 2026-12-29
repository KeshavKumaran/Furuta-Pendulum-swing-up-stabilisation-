% Signed external load [N m, s]. Fixed onset at 5 s.
loads = [0.1 0.15; -0.1 0.15; 0.4 0.15; -0.4 0.15;
         0.8 0.15; -0.8 0.15; 0.8 0.05; -0.8 0.05];
disturbance = validation_cases("disturbance","D"+string(1:8), ...
    repmat([0 pi 0 0],8,1),repmat(parameters(),8,1),loads);
