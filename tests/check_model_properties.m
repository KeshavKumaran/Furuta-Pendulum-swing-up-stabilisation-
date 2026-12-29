function check_model_properties()
p=parameters();
% det(M) = AB-C^2 + (B^2+C^2)*sin(alpha)^2.
assert(p.B>0 && p.A*p.B-p.C^2>0)
% Integrate dissipated power independently of the mechanical energy calculation.
rhs = @(t,z) [nonlinear_dynamics(t,z(1:4),p,0); p.br*z(3)^2+p.bp*z(4)^2];
opts = odeset('RelTol',1e-10,'AbsTol',1e-12);
[t,z] = ode45(rhs,[0 10],[0;pi/6;0.1;0;0],opts);
q=z(:,2); v=z(:,3); w=z(:,4);
E=0.5*(p.A+p.B*sin(q).^2).*v.^2+p.C*cos(q).*v.*w+0.5*p.B*w.^2+p.mp*p.g*p.lp*cos(q);
assert(t(end)==10 && max(abs(E-E(1)+z(:,5)))<1e-8)
linearize
assert(kalman_pass && pbh_pass)
p.C=0;
A0=[0 0 1 0;0 0 0 1;0 0 -p.br/p.A 0;0 p.mp*p.g*p.lp/p.B 0 -p.bp/p.B];
B0=[0;0;1/p.A;0];
assert(rank(ctrb(A0,B0))==2)
unstable=eig(A0); unstable=unstable(real(unstable)>0);
assert(any(arrayfun(@(s) rank([s*eye(4)-A0 B0])<4,unstable)))
end
