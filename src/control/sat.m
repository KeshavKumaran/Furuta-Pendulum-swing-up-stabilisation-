function [u_out] = sat(u,torqueLimit)
%SAT Summary of this function goes here
%   Detailed explanation goes here
    arguments
        u double
        torqueLimit double = 0.5

    end
u_out= max(-torqueLimit,min(torqueLimit,u));


end
