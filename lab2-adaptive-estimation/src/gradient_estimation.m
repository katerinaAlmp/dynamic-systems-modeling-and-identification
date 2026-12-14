clearvars; % clear workspace
clc; % clear command window
close all;

% πραγματικές παράμετροι
J = 0.025;
k = 0.3; % ε[0.1, 0.5]
b = 1.0; % ε[0.5, 1.5]

% πινακας κερδων, θετικα γ
G = diag([400, 400]);

% αρχικές συνθήκες
% [phi, phi_dot, theta1_hat, theta2_hat, phi_hat, phi_dot_hat]
x0 = [0; 0; 0; 0; 0; 0];

tspan = [0 100];

% λυση ΔΕ για το 1α
%[t, x] = ode45(@(t,x) system_a(t,x,J,k,b,G), tspan, x0);

% λυση της ΔΕ για το 1β
[t, x] = ode45(@(t,x) system_b(t,x,J,k,b,G), tspan, x0);

% ανάκτηση μεταβλητών
phi = x(:,1);
phi_dot = x(:,2);

theta1_hat = x(:,3);
theta2_hat = x(:,4);

phi_hat = x(:,5);
phi_dot_hat = x(:,6);

k_hat = J * theta1_hat;
b_hat = J * theta2_hat;

% ορισμος σφαλματων 
e_phi = phi - phi_hat;
e_k = k_hat - k;
e_b = b_hat - b;

% γραφικες παραστασεις

% φ και φ̂
figure;
plot(t, phi, 'b', t, phi_hat, 'r--','LineWidth',1.5);
xlabel('Χρόνος (sec)');
ylabel('Γωνία $\phi$ (rad)');
legend('$\phi(t)$', '$\hat{\phi}(t)$', 'Interpreter', 'latex');
title('Πραγματική vs Εκτιμώμενη Γωνία');
grid on;

% σφάλμα φ
figure;
plot(t, e_phi,'LineWidth',1.5);
xlabel('Χρόνος (sec)');
ylabel('Σφάλμα e_\phi (rad)');
title('Σφάλμα Εκτίμησης Γωνίας e_\phi(t)');
grid on;

% εκτίμηση k
figure;
plot(t, k_hat, 'b', t, k*ones(size(t)), 'r--','LineWidth',1.5);
xlabel('Χρόνος (sec)');
ylabel('Τιμή παραμέτρου k');
legend('$\hat{k}(t)$', 'k', 'Interpreter', 'latex');
title('Εκτίμηση Συντελεστή Απόσβεσης k');
grid on;

% εκτίμηση b
figure;
plot(t, b_hat, 'b', t, b*ones(size(t)), 'r--','LineWidth',1.5);
xlabel('Χρόνος (sec)');
ylabel('Τιμή παραμέτρου b');
legend('$\hat{b}(t)$', 'b', 'Interpreter', 'latex');
title('Εκτίμηση Σταθεράς Ελέγχου b');
grid on;

% σφάλμα k
figure;
plot(t, e_k,'LineWidth',1.5);
xlabel('Χρόνος (sec)');
ylabel('Σφάλμα e_k');
title('Σφάλμα Εκτίμησης Παραμέτρου e_k(t)');
grid on;

% σφάλμα b
figure;
plot(t, e_b,'LineWidth',1.5);
xlabel('Χρόνος (sec)');
ylabel('Σφάλμα e_b');
title('Σφάλμα Εκτίμησης Παραμέτρου e_b(t)');
grid on;