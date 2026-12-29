function animate_furuta(result,videoPath)
% Play a saved result struct or MAT filename. Optional MP4 output at 30 fps.
if ~isstruct(result)
    data = load(result,'result'); result = data.result;
end
if nargin<2, videoPath = ''; end
p = result.p_plant;
[t,i] = unique(result.t,'last'); % outgoing controller owns each boundary
frames = (0:round((t(end)-t(1))*30))'/30+t(1);
frames(end) = t(end);
q = interp1(t,result.x(i,1:2),frames,'linear');
idx = interp1(t,i,frames,'previous');
fig = figure('Name','Furuta pendulum','Color','w','Position',[50 60 800 600]);
ax = axes(fig,'Position',[.05 .1 .9 .84]);
hold(ax,'on'); axis(ax,'equal'); axis(ax,[-.4 .4 -.4 .4 -.36 .36]);
axis(ax,'vis3d'); view(ax,38,19); axis(ax,'off')
steel = [.42 .49 .55]; body = [.17 .24 .31]; copper = [.80 .39 .12];
world = hgtransform('Parent',ax);
tube(world,.105,-.34,-.32,body); tube(world,.073,-.32,-.095,steel);
tube(world,.025,-.095,0,body);
arm = hgtransform('Parent',world);
beam = hgtransform('Parent',arm,'Matrix',makehgtform('yrotate',pi/2));
tube(beam,.009,0,p.Lr,steel);
pivot = hgtransform('Parent',arm,'Matrix',makehgtform('translate',[p.Lr 0 0]));
pin = hgtransform('Parent',pivot,'Matrix',makehgtform('yrotate',pi/2));
tube(pin,.019,-.015,.015,body);
link = hgtransform('Parent',pivot); tube(link,.007,0,p.Lp,copper);
camlight(ax,'headlight'); lighting(ax,'gouraud')
hud = annotation(fig,'textbox',[.06 .02 .9 .09],'EdgeColor','none','Color',body,'FontSize',13);
names = ["Startup pulse","Swing-up","LQR balance"];
if ~isempty(videoPath)
    writer = VideoWriter(videoPath,'MPEG-4'); writer.FrameRate=30;
    open(writer); cleanup=onCleanup(@() close(writer));
end
clock = tic;
for k=1:numel(frames)
    if ~isgraphics(fig), break, end
    arm.Matrix = makehgtform('zrotate',q(k,1));
    link.Matrix = makehgtform('xrotate',-q(k,2));
    j=idx(k);
    hud.String=sprintf('%.2f s    %s    Motor %+.3f N m',frames(k),names(result.mode(j)+1),result.u_applied(j));
    if result.external(j)~=0
        hud.String=sprintf('%s    External %+.2f N m',hud.String,result.external(j));
    end
    drawnow
    if ~isempty(videoPath), writeVideo(writer,getframe(fig));
    else, pause(max(0,frames(k)-frames(1)-toc(clock))); end
end
end

function tube(parent,r,z0,z1,color)
[x,y,z]=cylinder(r,48);
surface('XData',x,'YData',y,'ZData',z0+(z1-z0)*z,'Parent',parent,'FaceColor',color,'EdgeColor','none');
for height=[z0 z1]
    patch('XData',x(1,:),'YData',y(1,:),'ZData',height*ones(size(x(1,:))), ...
        'Parent',parent,'FaceColor',color,'EdgeColor','none');
end
end
