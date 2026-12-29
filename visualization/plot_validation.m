function plot_validation(source)
% Plot the saved MATLAB validation results.
if nargin<1, source = fullfile('results','matlab'); end
out = fullfile('generated','figures');
if ~isfolder(out), mkdir(out); end
r = load_case(source,"Nominal");
export_plot(plot_hybrid(r),out,"nominal")
failed = "";
for group = ["initial","uncertainty","disturbance"]
    T = readtable(fullfile(source,group+".csv"),'TextType','string');
    bad = find(~logical(T.Recovered),1);
    if failed=="" && ~isempty(bad), failed = T.Case(bad); end
    if group=="disturbance", continue, end
    fig = figure('Color','w','Position',[50 50 1030 480]);
    layout = tiledlayout(1,2,'TileSpacing','compact');
    if group=="initial"
        heading = 'Initial conditions';
    else
        heading = 'Model uncertainty  |  suffix = percent of nominal';
    end
    title(layout,heading,'Color','k')
    y = (1:height(T)).';
    nexttile
    plot(T.Entry_s,y,'ko',T.Settling_s,y,'ks','MarkerFaceColor','w')
    legend('LQR entry','Settling','Location','southoutside','Orientation','horizontal')
    xlabel('Elapsed time (s)')
    nexttile
    plot(T.Arm_deg,y,'kd','MarkerFaceColor','k')
    xlabel('Peak absolute arm angle (deg)')
    names = T.Case;
    bad = ~logical(T.Recovered);
    names(bad) = names(bad)+" (failed)";
    set(findall(fig,'Type','axes'),'YTick',y,'YTickLabel',names,'YDir','reverse','YLim',[0 height(T)+1])
    export_plot(fig,out,group)
end
fig = figure('Color','w','Position',[50 50 1000 760]);
layout = tiledlayout(3,2,'TileSpacing','compact');
title(layout,'Disturbance rejection  |  +0.8 N m at 5 s','Color','k')
ids = ["D7","D5"];
for col = 1:2
    r = load_case(source,ids(col));
    alpha = rad2deg(mod(r.x(:,2)+pi,2*pi)-pi);
    alpha([false; abs(diff(alpha))>180]) = NaN;
    for row = 1:3
        nexttile(2*(row-1)+col)
        if row==1
            plot(r.t,alpha,'k')
            title(sprintf('%.0f ms pulse',1000*r.metrics.Duration_s))
            ylabel('Pendulum (deg)')
        elseif row==2
            plot(r.t,rad2deg(r.x(:,1)),'k')
            ylabel('Arm (deg)')
        else
            plot(r.t,r.u_applied,'k-',r.t,r.external,'k--','LineWidth',1.1)
            legend('Motor','External','Box','off')
            ylabel('Torque (N m)')
            xlabel('Time (s)')
        end
        for j = find(r.modeLog(:,1)>5).'
            xline(r.modeLog(j,1),'k:','HandleVisibility','off')
        end
        xlim([4.9 9.2])
    end
end
export_plot(fig,out,"disturbance")
if failed~=""
    r = load_case(source,failed(1));
    if ~isempty(r.t), export_plot(plot_hybrid(r,"Failed case "+failed(1)),out,"failure"); end
end
end

function r = load_case(source,id)
data = load(fullfile(source,id+".mat"),'result');
r = data.result;
end

function export_plot(fig,out,name)
style_validation(fig)
exportgraphics(fig,fullfile(out,name+".pdf"),'ContentType','vector','BackgroundColor','white')
exportgraphics(fig,fullfile(out,name+".png"),'Resolution',300,'BackgroundColor','white')
end
