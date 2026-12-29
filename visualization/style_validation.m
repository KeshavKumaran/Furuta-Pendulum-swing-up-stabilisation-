function style_validation(fig)
set(fig,'Color','w')
set(findall(fig,'Type','axes'),'Color','w','XColor','k','YColor','k', ...
    'FontName','Arial','FontSize',10,'Box','off','YGrid','on','GridColor','k','GridAlpha',0.10)
set(findall(fig,'Type','text'),'Color','k')
set(findall(fig,'Type','legend'),'TextColor','k','Color','w')
end
