% Replay the frozen validation cases and compare peak absolute arm angles.
source = fullfile('generated','matlab');
if ~isfile(fullfile(source,'disturbance.csv')), run_validation; end
out = fullfile('generated','matlab_ktheta50');
if ~isfolder(out), mkdir(out); end
comparison = table();
for group = ["initial","uncertainty","disturbance"]
    cases = readtable(fullfile(source,group+".csv"),'TextType','string');
    for id = cases.Case.'
        saved = load(fullfile(source,id+".mat"),'result');
        ref = saved.result;
        cfg = ref.config;
        cfg.ktheta = 50;
        result = simulate_hybrid(ref.x0,ref.p_nominal,ref.p_plant,ref.K,cfg);
        save(fullfile(out,id+".mat"),'result')
        m = result.metrics;
        row = table(group,id,ref.metrics.Arm_deg,m.Arm_deg,m.Arm_deg-ref.metrics.Arm_deg, ...
            m.Recovered,ref.metrics.Settling_s,m.Settling_s,m.Reason,'VariableNames', ...
            {'Group','Case','Arm0_deg','Arm50_deg','Change_deg','Recovered50','Settling0_s','Settling50_s','Reason'});
        comparison = [comparison; row];
    end
end
disp(comparison)
writetable(comparison,fullfile(out,'comparison.csv'))
