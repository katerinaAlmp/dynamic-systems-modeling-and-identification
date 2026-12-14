clearvars; % clear workspace
clc; % clear command window
close all

%ορισμος παραμέτρων
m = 0.8;  % ε[0.75 1]
k = 12;   % ε[10 15]
c = 0.25; % ε[0.15 0.35]

%μηδενικες αρχικες συνθηκες
x0 = [0; 0];

% χρονος δειγματοληψιας
Ts = 0.05;
tspan = (0:Ts:20);

%λυση της ΔΕ και καταστασεις του συστηματος στις χρ στιγμες δειγματοληψιας
[t, sol] = ode45(@(t, x) ode_sol(t, x, m, k, c),  tspan, x0); % y
position = sol(:, 1);
velocity = sol(:, 2);
u = 5*sin(2.5*tspan)';

%προσθετω θορυβο στα δεδομενα δειγματοληψιας 
noise = randn(size(position));
y = position + 0.05*noise;

%ορισμος φιλτρου 
s = tf('s');
p1 = 1;
p2 = 1;
L = (s+p1)*(s+p2);

%κατασκευη του πινακα φ 
z1 = lsim (-s/L, y, tspan);
z2 = lsim (-1/L, y, tspan);
z3 = lsim (1/L, u, tspan);

Phi = [z1, z2, z3];

%υπολογιζω το θ μεσω της μεθοδου ελαχιστων τετραγωνων (φ'φ)^(-1) φ' y
theta_hat = (Phi' * Phi) \ (Phi' * y);
y_hat = Phi * theta_hat;

m_hat = 1 / theta_hat(3);
c_hat = (theta_hat(1) + (p1+p2)) * m_hat;
k_hat = (theta_hat(2) + (p1*p2)) * m_hat; 

%ξαναλύνω την ΔΕ με τις εκτιμώμενες τιμές και βρίσκω την έξοδο
[~, sol_hat] = ode45(@(t,x) ode_sol(t, x, m_hat, k_hat, c_hat), tspan, x0);
pos_hat = sol_hat(:, 1);
error = position - pos_hat;

fprintf('Πραγματικά: m=%.2f, c=%.2f, k=%.2f\n', m, c, k);
fprintf('Εκτιμημένα: m=%.2f, c=%.2f, k=%.2f\n', m_hat, c_hat, k_hat);


% σύγκριση x(t) και x_hat(t)
figure (1);
plot(tspan, position, 'b', 'LineWidth', 2); hold on;
plot(tspan, pos_hat, 'r--', 'LineWidth', 1.5);
grid on;
title('Σύγκριση Πραγματικής και Εκτιμώμενης Θέσης με Τs = 0.05');
xlabel('Χρόνος (sec)');
ylabel('Θέση x(m)');
legend('Πραγματική x(t)', 'Εκτιμώμενη x(t)');


% σφάλμα e_x(t)
figure (2);
plot(tspan, error, 'k', 'LineWidth', 1.2);
grid on;
title('Σφάλμα Εκτίμησης e_x(t) με Τs = 0.05');
xlabel('Χρόνος (sec)');
ylabel('Σφάλμα (m)');