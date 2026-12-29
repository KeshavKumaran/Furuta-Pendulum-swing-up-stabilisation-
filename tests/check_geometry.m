function check_geometry()
p=parameters();
for theta=[0 pi/2 -.7]
    for alpha=[0 pi/2 pi -.6]
        T=makehgtform('zrotate',theta)*makehgtform('translate',[p.Lr 0 0])*makehgtform('xrotate',-alpha);
        tip=T*[0;0;p.Lp;1];
        joint=p.Lr*[cos(theta);sin(theta);0];
        expected=joint+p.Lp*[-sin(alpha)*sin(theta);sin(alpha)*cos(theta);cos(alpha)];
        assert(norm(T(1:3,4)-joint)<1e-12 && norm(tip(1:3)-expected)<1e-12)
    end
end
end
