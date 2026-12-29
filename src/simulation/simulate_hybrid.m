function result = simulate_hybrid(x0,p_nominal,p_plant,K,config)
% Hybrid Furuta simulation. States are [theta alpha theta_dot alpha_dot] in SI.
% Modes: 0 startup pulse, 1 swing-up, 2 LQR. Time is in seconds.
if nargin < 5, config = struct(); end
if ~isfield(config,'loadNm'), config.loadNm = 0; end
if ~isfield(config,'loadStart'), config.loadStart = 5; end
if ~isfield(config,'duration'), config.duration = 0.15; end
if ~isfield(config,'horizon'), config.horizon = 15; end
if ~isfield(config,'step'), config.step = 0.002; end

if ~isfield(config,'ktheta'), config.ktheta = 0; end
kE = 500;
pulseTorque = 0.05;
pulseEnd = 0.05;
opts = odeset('RelTol',1e-9,'AbsTol',1e-11);
edges = config.horizon;
if config.loadNm ~= 0
    edges = [config.loadStart, config.loadStart+config.duration, edges];
    assert(all(diff([0 edges])>0),'Load must lie inside the simulation interval.')
end

z = x0(:);
now = 0;
if abs(abs(wrap(z(2)))-pi)<1e-6 && norm(z(3:4),inf)<1e-6
    mode = 0;
elseif entry(z)<=0
    mode = 2;
else
    mode = 1;
end

data = zeros(0,9);
modeLog = zeros(0,2);
failure = "";
switchTime = NaN;
switchState = nan(4,1);
while now < config.horizon
    if isempty(modeLog) || modeLog(end,2)~=mode
        modeLog(end+1,:) = [now mode];
    end
    if mode==2 && isnan(switchTime)
        switchTime = now;
        switchState = z;
    end
    % Restart at both disturbance edges without counting a controller change.
    finish = min(edges(edges>now));
    loadOn = now>=config.loadStart && now<config.loadStart+config.duration;
    external = config.loadNm*loadOn;
    phaseOpts = opts;
    switch mode
        case 0
            torque = @(x) pulseTorque;
            finish = min(finish,pulseEnd);
        case 1
            torque = @(x) swing_up(x,p_nominal,kE,config.ktheta);
            phaseOpts = odeset(opts,'Events',@enter_lqr);
        case 2
            torque = @(x) -K*[x(1);wrap(x(2));x(3:4)];
            phaseOpts = odeset(opts,'Events',@leave_lqr);
    end

    try
        rhs = @(t,x) nonlinear_dynamics(t,x,p_plant,sat(torque(x))+external);
        sol = ode45(rhs,[now finish],z,phaseOpts);
        hit = isfield(sol,'xe') && ~isempty(sol.xe);
        tf = sol.x(end);
        if hit, tf = sol.xe(1); end
        assert(tf>now,'Integration stopped advancing.')
        % Keep solver nodes and midpoints for narrow torque peaks.
        nodes = [sol.x(sol.x<tf) tf];
        ts = unique([nodes, nodes(1:end-1)+diff(nodes)/2, ...
            linspace(now,tf,ceil((tf-now)/config.step)+1)]).';
        xs = deval(sol,ts.').';
        cmd = zeros(size(ts));
        for j = 1:numel(ts)
            cmd(j) = torque(xs(j,:).');
        end
        assert(all(isfinite([xs cmd]),'all'),'Nonfinite state or torque.')
        % Equal timestamps preserve both torque limits at discontinuities.
        data = [data; ts xs cmd sat(cmd) external*ones(size(ts)) mode*ones(size(ts))];
        z = xs(end,:).';
        now = tf;
        if ~hit && tf<finish
            failure = "Solver returned a partial trajectory";
            break
        end
        if mode==0
            mode = 1;
        elseif hit
            mode = 3-mode;
        end
    catch err
        failure = string(err.message);
        break
    end
end

result.t = data(:,1);
result.x = data(:,2:5);
result.u_cmd = data(:,6);
result.u_applied = data(:,7);
result.external = data(:,8);
result.mode = data(:,9);
result.modeLog = modeLog;
result.switchTime = switchTime;
result.switchState = switchState;
result.p_nominal = p_nominal;
result.p_plant = p_plant;
result.K = K;
result.config = config;
result.x0 = x0(:);
Ed = p_nominal.mp*p_nominal.g*p_nominal.lp;
result.E = 0.5*p_nominal.B*result.x(:,4).^2 + Ed*cos(result.x(:,2));
result.E_error = result.E-Ed;
result.integrated = failure=="" && now==config.horizon;
result.metrics = hybrid_metrics(result,failure);
result.transitions = result.metrics.Transitions;
result.reentries = result.metrics.Reentries;
result.recovered = result.metrics.Recovered;
result.settlingTime = result.metrics.Settling_s;
result.failureReason = result.metrics.Reason;
end

function a = wrap(q)
a = mod(q+pi,2*pi)-pi;
end

function value = entry(x)
value = max([abs(wrap(x(2)))/deg2rad(30); abs(x(3:4))])-1;
end

function [value,terminal,direction] = enter_lqr(~,x)
value = entry(x);
terminal = 1;
direction = -1;
end

function [value,terminal,direction] = leave_lqr(~,x)
value = deg2rad(45)-abs(wrap(x(2)));
terminal = 1;
direction = -1;
end
