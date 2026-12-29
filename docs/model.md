# Equations used in the simulation

The state is [theta, alpha, theta_dot, alpha_dot]. The arm rotates around the world z axis. Alpha measures pendulum displacement from upright in the rotating tangential plane. The uniform arm rotates about its end. The pendulum centre of mass lies halfway along its link.

Let Jr = mr Lr²/3 and Jp = mp Lp²/12. The constants used in the code are A = Jr + mp Lr², B = Jp + mp lp² and C = mp Lr lp. The velocity of the pendulum centre follows by differentiating the tip position in [the geometry notes](geometry.md) with lp substituted for Lp. Combining arm and pendulum kinetic energy terms gives

$$
T=\tfrac12(A+B\sin^2\alpha)\dot\theta^2+C\cos\alpha\dot\theta\dot\alpha+\tfrac12 B\dot\alpha^2,\qquad V=m_p g l_p\cos\alpha .
$$

Apply the Euler–Lagrange operator to T − V with generalized forces [u − br theta_dot, −bp alpha_dot]. Collecting acceleration terms gives the README mass matrix. The remaining terms on the left are

$$
f_1=B\sin(2\alpha)\dot\alpha\dot\theta-C\sin\alpha\dot\alpha^2+b_r\dot\theta,
$$

$$
f_2=-m_pgl_p\sin\alpha+b_p\dot\alpha-\tfrac12 B\sin(2\alpha)\dot\theta^2.
$$

Eliminating pendulum acceleration gives u = beta v + gamma for desired arm acceleration v, where beta = M11 − M12²/B and gamma = f1 − M12 f2/B. The applied motor torque is clipped afterwards.

The conserved arm momentum in the unforced, frictionless case is the derivative of T with respect to arm speed. With damping, the derivative of T + V equals motor power minus br theta_dot² and bp alpha_dot². The swing-up energy signal uses pendulum rotational kinetic energy and V only. The live tests use full mechanical energy.
