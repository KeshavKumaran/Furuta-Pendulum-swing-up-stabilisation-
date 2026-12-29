function [xdot]=nonlinear_dynamics(t,x,p,u)
    theta=x(1);
    alpha=x(2);
    theta_dot=x(3);
    alpha_dot=x(4);
    M=[p.A+p.B*sin(alpha)^2  , p.C*cos(alpha); p.C*cos(alpha),p.B];
    rhs=[u-p.br*theta_dot+p.C*sin(alpha)*alpha_dot^2-p.B*sin(2*alpha)*alpha_dot*theta_dot
         -p.bp*alpha_dot+p.B*sin(2*alpha)*theta_dot^2/2+p.mp*p.lp*p.g*sin(alpha)];
    q_ddot=M \ rhs;
    theta_ddot=q_ddot(1); 
    alpha_ddot=q_ddot(2);
    xdot=[theta_dot
        alpha_dot
        theta_ddot
        alpha_ddot];
end
