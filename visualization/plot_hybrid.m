function fig = plot_hybrid(r,caption)
if nargin<2, caption = 'Nominal swing-up and balance'; end
fig = figure('Color','w','Position',[60 60 1060 840]);
layout = tiledlayout(4,2,'TileSpacing','compact','Padding','compact');
title(layout,caption,'Color','k')
t = r.t;
values = [rad2deg(r.x(:,1)),rad2deg(mod(r.x(:,2)+pi,2*pi)-pi),r.x(:,3:4)];
% Leave a gap at the wrapped angle discontinuity.
values([false; abs(diff(values(:,2)))>180],2) = NaN;
names = {'Arm (deg)','Pendulum (deg)','Arm speed (rad/s)','Pendulum speed (rad/s)'};
for j = 1:4
    nexttile
    plot(t,values(:,j),'k','LineWidth',1.1)
    ylabel(names{j})
end
nexttile([1 2])
plot(t,r.u_cmd,'k--',t,r.u_applied,'k-','LineWidth',1.1)
ylabel('Torque (N m)')
legend('Command','Motor','Location','best','Box','off')
nexttile
plot(t,r.E,'k','LineWidth',1.1)
yline(r.E(1)-r.E_error(1),'k--','Target')
ylabel('Pendulum energy (J)')
xlabel('Time (s)')
nexttile
plot(t,r.E_error,'k','LineWidth',1.1)
yline(0,'k--')
ylabel('Energy error (J)')
xlabel('Time (s)')
for ax = findall(fig,'Type','axes').'
    for j = 2:size(r.modeLog,1)
        xline(ax,r.modeLog(j,1),'k:','HandleVisibility','off')
    end
    if ~isempty(t) && t(end)>0, xlim(ax,[0 t(end)]); end
end
style_validation(fig)
end
