
function [A_lin,B_lin] =linearize_model(p)
A=p.A;
B=p.B;
C=p.C;
del=A*B-C^2;
A_lin=[0 0 1 0 
   0 0 0 1
   0 -C*p.mp*p.g*p.lp /del -B*p.br/del C*p.bp/del
   0  A*p.mp*p.g*p.lp/del C*p.br/del -A*p.bp/del];

B_lin=1/del*[0;0;B;-C];
end



function [A,B] = numerical_linearization(x_eq,u_eq,p)
eps=1e-05;
n=numel(x_eq);
A=zeros(n,n);
B=zeros(n,numel(u_eq));
for k=1:n
e=zeros(n,1);
e(k)=1;
A(:,k)=(nonlinear_dynamics(0,x_eq+eps*e,p,u_eq)-nonlinear_dynamics(0,x_eq-eps*e,p,u_eq))/(2*eps);
end
for k=1:numel(u_eq)
e=zeros(numel(u_eq),1);
e(k)=1;
B(:,k)=(nonlinear_dynamics(0,x_eq,p,u_eq+eps*e)-nonlinear_dynamics(0,x_eq,p,u_eq-eps*e))/(2*eps);
end
end
function [passed,kalman_rank,C_controllability] = kalman_test(A_lin,B_lin)
n=size(A_lin,1);
m=size(B_lin,2);
C_controllability=zeros(n,m*n);
for k=1:n
    C_controllability(:,(k-1)*m+1:(k)*m)=(A_lin^(k-1))*B_lin;
end
kalman_rank=rank(C_controllability);
passed=(kalman_rank==n);
end

function [passed,pbh_ranks] = pbh_test(A_lin,B_lin,lam)
n=size(A_lin,1);
pbh_ranks=zeros(size(lam));
flag=0;
for k=1:numel(lam)
    pbh_ranks(k)=rank([lam(k)*eye(size(A_lin))-A_lin, B_lin]);
    if pbh_ranks(k)==n
        flag = flag + 1;
    end
end
passed=(flag==n);
end



p=parameters();
p_decoupled=parameters();
x_eq=zeros(4,1);
u_eq=0;
[A_num, B_num] = numerical_linearization(x_eq, u_eq, p_decoupled);
[A_lin, B_lin] = linearize_model(p_decoupled);

frobenius_normA=norm(A_lin-A_num,'fro');
frobenius_normB=norm(B_lin-B_num,'fro');

[V,D]=eig(A_lin);
lam = diag(D);
[kalman_pass,kalman_rank,C_controllability] = kalman_test(A_lin,B_lin);
[pbh_pass,pbh_ranks] = pbh_test(A_lin,B_lin,lam);


