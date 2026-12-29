function m = hybrid_metrics(r,failure)
% Absolute peaks. Angles in the final error are radians, rates in rad/s.
t = r.t;
x = r.x;
c = r.config;
m.Integrated = r.integrated;
m.Recovered = false;
m.FinalWithin = false;
m.Entry_s = r.switchTime;
m.Settling_s = NaN;
m.Arm_deg = NaN;
m.ArmRate = NaN;
m.PendRate = NaN;
m.Cmd_Nm = NaN;
m.Applied_Nm = NaN;
m.Sat_pct = NaN;
m.Transitions = size(r.modeLog,1)-1;
m.Reentries = max(0,nnz(r.modeLog(:,2)==2)-1);
m.FinalTheta = NaN;
m.FinalAlpha = NaN;
m.FinalThetaDot = NaN;
m.FinalAlphaDot = NaN;
m.Reason = failure;
if c.loadNm~=0
    m.Load_Nm = c.loadNm;
    m.Duration_s = c.duration;
    m.PostPend_deg = NaN;
    m.PostArm_deg = NaN;
    m.Recovery_s = NaN;
    m.LQRheld = NaN;
    m.Fallback = NaN;
    m.PostMotor_Nm = NaN;
    m.PreBalanced = false;
end
if isempty(t), return, end

e = x;
e(:,2) = mod(e(:,2)+pi,2*pi)-pi;
inside = all(abs(e)<=[deg2rad(1) deg2rad(1) 0.01 0.01],2);
m.FinalWithin = r.integrated && inside(end);
m.Recovered = m.FinalWithin && r.mode(end)==2;
m.Arm_deg = rad2deg(max(abs(x(:,1))));
m.ArmRate = max(abs(x(:,3)));
m.PendRate = max(abs(x(:,4)));
m.Cmd_Nm = max(abs(r.u_cmd));
m.Applied_Nm = max(abs(r.u_applied));
m.Sat_pct = 100*trapz(t,double(abs(r.u_cmd)>=0.5))/t(end);
m.FinalTheta = e(end,1);
m.FinalAlpha = e(end,2);
m.FinalThetaDot = e(end,3);
m.FinalAlphaDot = e(end,4);
if m.FinalWithin
    m.Settling_s = settled_after(t,inside,0);
end
if r.integrated && ~m.Recovered
    if isnan(m.Entry_s)
        m.Reason = "No LQR entry";
    elseif r.mode(end)~=2
        m.Reason = "Ended in swing-up";
    else
        m.Reason = "Outside final tolerance";
    end
end
if c.loadNm==0 || t(end)<c.loadStart, return, end
pre = t>=c.loadStart-0.5 & t<=c.loadStart;
post = t>=c.loadStart;
m.PreBalanced = any(pre) && all(inside(pre) & r.mode(pre)==2);
m.PostPend_deg = rad2deg(max(abs(e(post,2))));
m.PostArm_deg = rad2deg(max(abs(x(post,1))));
m.PostMotor_Nm = max(abs(r.u_applied(post)));
m.LQRheld = double(all(r.mode(post)==2));
m.Fallback = double(any(r.mode(post)==1));
if ~m.PreBalanced
    m.Recovered = false;
    if r.integrated, m.Reason = "Not balanced before load"; end
elseif m.Recovered
    m.Recovery_s = settled_after(t,inside,c.loadStart+c.duration);
end
end

function dt = settled_after(t,inside,start)
% First sample after the last violation, measured from start.
last = find(t>=start & ~inside,1,'last');
dt = 0;
if ~isempty(last), dt = t(last+1)-start; end
end
