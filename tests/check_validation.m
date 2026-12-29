
% Existing conservation and linearization tests, then saved hybrid runs.
clearvars sat
run('test.mlx')
run('linearize.m')
assert(frobenius_normA<1e-6 && frobenius_normB<1e-6 && kalman_pass && pbh_pass)
run('LQR.m')
source = fullfile('results','matlab');
if isfile(fullfile('generated','matlab','disturbance.csv'))
    source = fullfile('generated','matlab');
end
for group = ["initial","uncertainty","disturbance"]
    T = readtable(fullfile(source,group+".csv"),'TextType','string');
    for id = T.Case.'
        saved = load(fullfile(source,id+".mat"));
        r = saved.result;
        assert(isequal(r.p_nominal,parameters()) && norm(r.K-K)<1e-10)
        assert(isequal(r.p_plant,derived_parameters(r.p_plant)))
        assert(r.integrated && r.t(end)==15 && all(diff(r.t)>=0))
        assert(all(abs(r.u_applied)<=0.5) && isequal(r.u_applied,sat(r.u_cmd)))
        jumps = diff(r.x);
        assert(all(abs(jumps(diff(r.t)==0,:))<1e-8,'all'))
        if group=="disturbance", assert(r.metrics.PreBalanced); end
        if id=="Nominal"
            assert(r.recovered && abs(r.switchTime-1.27143)<0.005)
            assert(isequal(r.modeLog(:,2),[0;1;2]))
        end
    end
end
disp('Validation consistency checks passed.')
check_geometry
check_model_properties
