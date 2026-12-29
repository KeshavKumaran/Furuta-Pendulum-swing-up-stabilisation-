function p = derived_parameters(p)
% Uniform rods. Rebuild all inertia terms after a change in mass or geometry.
p.Jr = p.mr*p.Lr^2/3;
p.Jp = p.mp*p.Lp^2/12;
p.A = p.Jr+p.mp*p.Lr^2;
p.B = p.Jp+p.mp*p.lp^2;
p.C = p.mp*p.Lr*p.lp;
end
