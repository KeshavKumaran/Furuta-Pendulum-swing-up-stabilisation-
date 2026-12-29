% theta and alpha in degrees, angular velocities in rad/s.
starts = [0 180 0 0; 0 170 0 0; 0 190 0 0; 0 90 0 0; 0 -90 0 0;
          30 180 0 0; 0 180 1 0; 0 180 0 1; 0 180 0 -1; 0 10 0 0];
starts(:,1:2) = deg2rad(starts(:,1:2));
initial = validation_cases("initial",["Nominal" "IC"+string(1:9)],starts);
