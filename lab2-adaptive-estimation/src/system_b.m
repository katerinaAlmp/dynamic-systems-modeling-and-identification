function dx = system_b(t,x,J,k,b,G)

% Καταστάσεις
phi = x(1);
phi_dot = x(2);
theta1_hat = x(3);
theta2_hat = x(4);
phi_hat = x(5);
phi_dot_hat = x(6);

u = 0.25 * sin(0.5*pi*t);
d = 0.02 * sin(2*t);

% πραγματικο συστημα
phi_ddot = (-k*phi_dot + b*u + d) / J;

% μοντελο εκτιμησης
phi_ddot_hat = -theta1_hat * phi_dot + theta2_hat * u;

% σφάλμα εκτιμησης
e = phi_ddot - phi_ddot_hat;

% διάνυσμα παλινδρόμησης
D_t = [-phi_dot; u];

% μεθοδος κλισης
theta_dot = G * D_t * e;

% εκτιμητή κατάστασης
%phi_hat_ddot = -theta1_hat * phi_dot_hat + theta2_hat * u;

e_state = phi - phi_hat;          % σφάλμα κατάστασης
L = 10;                           % κέρδος παρατηρητή
phi_hat_ddot = -theta1_hat * phi_dot + theta2_hat * u + L * e_state;

dx = zeros(6,1);

% πραγματικό σύστημα
dx(1) = phi_dot;
dx(2) = phi_ddot;

% εκτιμητής παραμέτρων
dx(3) = theta_dot(1);
dx(4) = theta_dot(2);

% εκτιμητής κατάστασης
dx(5) = phi_dot_hat;
dx(6) = phi_hat_ddot;
end