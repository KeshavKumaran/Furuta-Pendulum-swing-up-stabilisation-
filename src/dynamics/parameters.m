function p=parameters()
    p.Lr=0.20;
    p.mr=0.20;
    p.Lp=0.30;
    p.lp=0.15;
    p.mp=0.10;
    p.g = 9.81;
    p.br=0.002;
    p.bp=0.0005;
    p = derived_parameters(p);
end
