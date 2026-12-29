# Animation geometry

The origin is on the shaft axis at arm height. An arm rotation Rz(theta) carries the hinge to [Lr cos(theta), Lr sin(theta), 0]. A radial hinge pin allows the pendulum to swing in the tangential plane. The link extends along local positive z. Its world transform is Rz(theta) Tx(Lr) Rx(-alpha).

At theta = 0 the three tip positions for alpha = 0, pi/2 and pi are (0.20,0,0.30), (0.20,0.30,0) and (0.20,0,-0.30) metres. At theta = pi/2 and alpha = pi/2 the tip is (-0.30,0.20,0). The link stays at least Lr from the vertical shaft axis. The illustrative base radius is 0.105 m and its top lies below the lowest tip. Housing, pin and rod radii serve visualization only.

From the repository root run setup_project and check_geometry. The animation interpolates raw continuous angles. At a duplicate time the last row supplies the outgoing mode and torque. Motor and external efforts use the most recent recorded sample. Each movie includes both endpoints on a 30 Hz grid. The HUD shows signed applied motor torque and indicates an active external load.

Run `export_demos` in a graphical MATLAB session with MPEG-4 encoding support.
