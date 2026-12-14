clearvars; % clear workspace
clc; % clear command window
close all;

% Παράμετροι συστήματος
g = 9.81;
l = 1.5; % Πραγματικό (άγνωστο στον εκτιμητή)
c = 0.5; % Πραγματικό (άγνωστο στον εκτιμητή)
a = 1/l;

% Κέρδη Lyapunov (δοκίμασε διάφορες τιμές)
gamma1 = 100;
gamma2 = 100;
gm1 = 5; 
gm2 = 5;

% Αρχικές συνθήκες: [theta1, theta2, theta1_hat, theta2_hat, c_hat, a_hat]
% Ξεκινάμε με λάθος εκτιμήσεις για να δούμε τη σύγκλιση
x0 = [0.1; 0; 0; 0; 0.2; 1/1.0]; 

tspan = [0 100];
[t, x] = ode45(@(t, x) system_dynamics(t, x, g, a, c, gamma1, gamma2, gm1, gm2), tspan, x0);

% Εξαγωγή αποτελεσμάτων
theta1 = x(:,1);       
theta1_hat = x(:,3);
c_hat = x(:,5);
a_hat = x(:,6);

l_hat = 1 ./ a_hat;

% 1. Γράφημα: Σύγκριση Γωνίας θ
figure(1);
plot(t, theta1, 'b', 'LineWidth', 1.5); hold on;
plot(t, theta1_hat, 'r--', 'LineWidth', 1.5);
xlabel('Χρόνος (s)'); ylabel('\theta (rad)');
title('Σύγκριση Πραγματικής και Εκτιμώμενης Γωνίας x_1(t)');
legend('$x_1$', '$\hat{x}_1$', 'Interpreter', 'latex');
grid on;

% 2. Γράφημα: Σφάλμα Γωνίας e_theta
figure(2);
plot(t, theta1 - theta1_hat, 'g', 'LineWidth', 1.5);
xlabel('Χρόνος (s)'); ylabel('e_{x1} (rad)');
title('Σφάλμα Εκτίμησης Γωνίας x_{1}');
grid on;

% 3. Γράφημα: Σύγκριση Παραμέτρου c
figure(3);
plot(t, c*ones(size(t)), 'k', 'LineWidth', 1.5); hold on;
plot(t, c_hat, 'r--', 'LineWidth', 1.5);
xlabel('Χρόνος (s)'); ylabel('Τιμή παραμέτρου c');
title('Εκτίμηση Παραμέτρου Απόσβεσης c');
legend('c', ' $\hat{c}$', 'Interpreter', 'latex');
grid on;

% 4. Γράφημα: Σφάλμα Παραμέτρου e_c
figure(4);
plot(t, c - c_hat, 'm', 'LineWidth', 1.5);
xlabel('Χρόνος (s)'); ylabel('e_c(t)');
title('Σφάλμα Εκτίμησης Παραμέτρου Απόσβεσης c');
grid on;

% 5. Γράφημα: Σύγκριση Παραμέτρου l
figure(5);
plot(t, l*ones(size(t)), 'k', 'LineWidth', 1.5); hold on;
plot(t, l_hat, 'r--', 'LineWidth', 1.5); % 1/a_hat = l_hat
xlabel('Χρόνος (s)'); ylabel('Μήκος l (m)');
title('Εκτίμηση Παραμέτρου Μήκους l (l = 1/a)');
legend('l', ' $\hat{l}$', 'Interpreter', 'latex');
grid on;

% 6. Γράφημα: Σφάλμα Παραμέτρου e_l
figure(6);
plot(t, l_hat - l, 'b', 'LineWidth', 1.5);
xlabel('Χρόνος (s)'); ylabel('e_l (m)');
title('Σφάλμα Εκτίμησης Παραμέτρου Μήκους l');
grid on;

function dxdt = system_dynamics(t, x, g, a, c, gamma1, gamma2, gm1, gm2)
    % Καταστάσεις
    th1 = x(1); th2 = x(2);      % Πραγματικό
    th1h = x(3); th2h = x(4);    % Εκτιμητής
    ch = x(5); ah = x(6);        % Παράμετροι
    
    u = 0.5 * sin(t);            % Είσοδος ελέγχου
    e1 = th1 - th1h;             % Σφάλματα
    e2 = th2 - th2h;

    % Πραγματικό Σύστημα
    dth1 = th2;
    dth2 = -g * a * sin(th1) - c * th2 + u;

    % (α) Εκτιμητής - Βάσει των εξισώσεών σου
    dth1h = th2 + gm1 * e1;
    dth2h = -g * ah * sin(th1) - ch * th2 + u + gm2 * e2;

    % (α) Νόμοι Ενημέρωσης Παραμέτρων
    dch = -gamma1 * e2 * th2;          % Από τη Lyapunov σου
    dah = -gamma2 * e2 * g * sin(th1); % Από τη Lyapunov σου (πρόσεξε το πρόσημο)

    dxdt = [dth1; dth2; dth1h; dth2h; dch; dah];
end