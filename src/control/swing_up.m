
function [u]=swing_up(x,p,kE,ktheta)
if nargin<4, ktheta=0; end
A=p.A;
B=p.B;
C=p.C;
alpha=x(2);
alpha_dot=x(4);
theta_dot=x(3);
beta=A+B*sin(alpha)^2-(C^2*cos(alpha)^2/B);
f1=B*sin(2*alpha)*alpha_dot*theta_dot-C*sin(alpha)*alpha_dot^2+p.br*theta_dot;
f2 = -p.mp*p.g*p.lp*sin(alpha) + p.bp*alpha_dot - p.B*sin(2*alpha)*theta_dot^2/2;
gamma=f1-(C*cos(alpha)*f2/B);
E = 0.5*B*alpha_dot^2 + p.mp*p.g*p.lp*cos(alpha);
E_des=p.mp*p.g*p.lp;
% Use the unwrapped arm angle relative to the zero reference.
kd = 15;
v = kE*(E-E_des)*alpha_dot*cos(alpha) - kd*theta_dot - ktheta*x(1);
u = beta*v + gamma;

end
