% Interactive nominal run. Batch experiments use simulate_hybrid directly.
clearvars sat
run('linearize.m');
run('LQR.m');
x0 = [0; pi; 0; 0];
config = struct('ktheta',50); % Set to 0 for the frozen baseline.
result = simulate_hybrid(x0,p,p,K,config);
t = result.t;
x = result.x;
u_cmd = result.u_cmd;
u_applied = result.u_applied;
E = result.E;
E_error = result.E_error;
E_des = p.mp*p.g*p.lp;
switchTime = result.switchTime;
switchState = result.switchState;
switched = ~isnan(switchTime);
recovered = result.recovered;
labels = ["Pulse";"Swing-up";"LQR"];
modeLog = table(result.modeLog(:,1),labels(result.modeLog(:,2)+1),'VariableNames',{'Time','Mode'});
disp(modeLog)
disp(result.metrics)
plot_hybrid(result,sprintf('Swing-up and balance, arm position gain = %g',config.ktheta));
