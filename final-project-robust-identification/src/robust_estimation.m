clearvars;
clc;
close all;

% παράμετροι συστήματος 
a11 = -3.5;
a12 =  0.25;
a21 = -0.30;
a22 = -4.2;
b1  =  1.8;
b2  =  1.2;

A_true = [a11 a12;
          a21 a22];

theta1_true = [a11; a12; b1];
theta2_true = [a21; a22; b2];

% όρια των άγνωστων παραμέτρων απο την εκφώνηση 
bounds1 = [-5    -2;      % a11
           -0.5   0.5;    % a12
            1     2.5];   % b1

bounds2 = [-0.5   0.5;    % a21
           -5    -2;      % a22
            0.5   2];     % b2

% αρχικές συνθήκες καταστάσεων 
x0 = [0; 0];
xhat0 = [0; 0];

% αρχικές συνθήκες παραμέτρων (μέσα στα όρια)
theta1hat0 = [-2.5; 0.0; 1.2];
theta2hat0 = [ 0.0; -2.5; 0.8];

% μαζεμένες οι αρχικες συνθηκες του συστηματος για την ode45
z0 = [x0;            % x10 x20
      xhat0;         % x(hat)10 x(hat)20
      theta1hat0;    % a(hat)11 a(hat)12 b(hat)1
      theta2hat0];   % a(hat)21 a(hat)22 b(hat)2

% παράμετροι κερδών
k1 = 10;
k2 = 4;

gamma1 = diag([50, 200, 80]);
gamma2 = diag([100, 150, 200]);

% παράμετροι απλης σ-τροποποίησης
sigma1 = 0.03;
sigma2 = 0.02;

% Βάζουμε M λίγο μεγαλύτερο ώστε M > ||theta*||
M1 = 5.0;   % για theta1 (||theta1*|| ~ 3.96)
M2 = 5.0;   % για theta2 (||theta2*|| ~ 4.40)

% μέτρο πόλωσης (αλλαγη χειροκινητα στις τιμες 0.01, 0.05, 0.1)
omega_bar = 0.01;

tspan = [0 200];
[t, z] = ode45(@(t, z) system_dynamics(t, z, theta1_true, theta2_true, ...
                gamma1, gamma2, k1, k2, sigma1, sigma2, M1, M2, omega_bar, ...
                bounds1, bounds2), tspan, z0);

% εξαγωγή αποτελεσμάτων 
x = z(:, 1:2);
xhat = z(:, 3:4);
theta1hat = z(:, 5:7);
theta2hat = z(:, 8:10);

% σφάλματα καταστάσεων
e = x - xhat;

% παραμετρικά σφάλματα
theta1_error = theta1hat - theta1_true.';
theta2_error = theta2hat - theta2_true.';

% αναλυτικά τα παραμετρικά σφάλματα
a11hat = theta1hat(:,1);
a12hat = theta1hat(:,2);
b1hat  = theta1hat(:,3);

a21hat = theta2hat(:,1);
a22hat = theta2hat(:,2);
b2hat  = theta2hat(:,3);

eA11 = a11hat - a11;
eA12 = a12hat - a12;
eA21 = a21hat - a21;
eA22 = a22hat - a22;

eb1 = b1hat - b1;
eb2 = b2hat - b2;

% ΔΙΑΓΡΑΜΜΑΤΑ
% 1) πραγματικες και εκτιμωμενες καταστασεις x1-x2
figure(1);
subplot(2,1,1);
plot(t,x(:,1),'LineWidth',1.5); hold on;
plot(t,xhat(:,1),'--','LineWidth',1.5);
grid on;
xlabel('t [s]');
ylabel('$x_1,\ \hat{x}_1$', 'Interpreter', 'latex');
legend('$x_1$', '$\hat{x}_1$', 'Interpreter', 'latex');
title('State and estimate x_{1}');

subplot(2,1,2);
plot(t,x(:,2),'LineWidth',1.5); hold on;
plot(t,xhat(:,2),'--','LineWidth',1.5);
grid on;
xlabel('t [s]');
ylabel('$x_2,\ \hat{x}_2$', 'Interpreter', 'latex');
legend('$x_2$', '$\hat{x}_2$', 'Interpreter', 'latex');
title('State and estimate x_{2}');

% 2) σφαλματα καταστασεων
figure(2);
subplot(2,1,1);
plot(t,e(:,1),'LineWidth',1.5);
grid on;
xlabel('t [s]');
ylabel('e_{1}');
title('State estimation error e_{1}');

subplot(2,1,2);
plot(t,e(:,2),'LineWidth',1.5);
grid on;
xlabel('t [s]');
ylabel('e_{2}');
title('State estimation error e_{2}');

% 3) πραγματικες και εκτιμωμενες παραμετροι theta1
figure(3);
subplot(3,1,1);
plot(t,a11hat,'LineWidth',1.5); hold on;
yline(a11,'--','LineWidth',1.2);
grid on;
xlabel('t [s]');
ylabel('$\hat{a}_{11}$', 'Interpreter', 'latex');
legend('$\hat{a}_{11}$','$a_{11}$', 'Interpreter', 'latex');
title('Estimate of a_{11}');

subplot(3,1,2);
plot(t,a12hat,'LineWidth',1.5); hold on;
yline(a12,'--','LineWidth',1.2);
grid on;
xlabel('t [s]');
ylabel('$\hat{a}_{12}$', 'Interpreter', 'latex');
legend('$\hat{a}_{12}$','$a_{12}$', 'Interpreter', 'latex');
title('Estimate of a_{12}');

subplot(3,1,3);
plot(t,b1hat,'LineWidth',1.5); hold on;
yline(b1,'--','LineWidth',1.2);
grid on;
xlabel('t [s]');
ylabel('$\hat{b}_1$', 'Interpreter', 'latex');
legend('$\hat{b}_1$','$b_{1}$', 'Interpreter', 'latex');
title('Estimate of b_{1}');

% 4) πραγματικες και εκτιμωμενες παραμετροι theta2
figure(4);
subplot(3,1,1);
plot(t,a21hat,'LineWidth',1.5); hold on;
yline(a21,'--','LineWidth',1.2);
grid on;
xlabel('t [s]');
ylabel('$\hat{a}_{21}$', 'Interpreter', 'latex');
legend('$\hat{a}_{21}$','$a_{21}$', 'Interpreter', 'latex');
title('Estimate of a_{21}');

subplot(3,1,2);
plot(t,a22hat,'LineWidth',1.5); hold on;
yline(a22,'--','LineWidth',1.2);
grid on;
xlabel('t [s]');
ylabel('$\hat{a}_{22}$', 'Interpreter', 'latex');
legend('$\hat{a}_{22}$','$a_{22}$', 'Interpreter', 'latex');
title('Estimate of a_{22}');

subplot(3,1,3);
plot(t,b2hat,'LineWidth',1.5); hold on;
yline(b2,'--','LineWidth',1.2);
grid on;
xlabel('t [s]');
ylabel('$\hat{b}_2$', 'Interpreter', 'latex');
legend('$\hat{b}_2$','$b_{2}$', 'Interpreter', 'latex');
title('Estimate of b_{2}');

% 5) σφαλματα theta1-theta2
figure(5);
subplot(3,2,1);
plot(t,eA11,'LineWidth',1.5);
grid on;
xlabel('t [s]');
ylabel('e_{a11}');
title('$\mathbf{e_{a11} = \hat{a}_{11} - a_{11}}$', 'Interpreter', 'latex');

subplot(3,2,2);
plot(t,eA12,'LineWidth',1.5);
grid on;
xlabel('t [s]');
ylabel('e_{a12}');
title('$\mathbf{e_{a12} = \hat{a}_{12} - a_{12}}$', 'Interpreter', 'latex');

subplot(3,2,3);
plot(t,eA21,'LineWidth',1.5);
grid on;
xlabel('t [s]');
ylabel('e_{a21}');
title('$\mathbf{e_{a21} = \hat{a}_{21} - a_{21}}$', 'Interpreter', 'latex');

subplot(3,2,4);
plot(t,eA22,'LineWidth',1.5);
grid on;
xlabel('t [s]');
ylabel('e_{a22}');
title('$\mathbf{e_{a22} = \hat{a}_{22} - a_{22}}$', 'Interpreter', 'latex');

subplot(3,2,5);
plot(t,eb1,'LineWidth',1.5);
grid on;
xlabel('t [s]');
ylabel('e_{b1}');
title('$\mathbf{e_{b1} = \hat{b}_1 - b_1}$', 'Interpreter', 'latex');

subplot(3,2,6);
plot(t,eb2,'LineWidth',1.5);
grid on;
xlabel('t [s]');
ylabel('e_{b2}');
title('$\mathbf{e_{b2} = \hat{b}_2 - b_2}$', 'Interpreter', 'latex');

% εκτυπωση τελικων εκτιμησεων 
fprintf('\n========== TRUE PARAMETERS ==========\n');
fprintf('a11 = %.4f\n',a11);
fprintf('a12 = %.4f\n',a12);
fprintf('a21 = %.4f\n',a21);
fprintf('a22 = %.4f\n',a22);
fprintf('b1  = %.4f\n',b1);
fprintf('b2  = %.4f\n',b2);

fprintf('\n========== FINAL ESTIMATES ==========\n');
fprintf('a11hat = %.4f\n',a11hat(end));
fprintf('a12hat = %.4f\n',a12hat(end));
fprintf('a21hat = %.4f\n',a21hat(end));
fprintf('a22hat = %.4f\n',a22hat(end));
fprintf('b1hat  = %.4f\n',b1hat(end));
fprintf('b2hat  = %.4f\n',b2hat(end));

fprintf('\n========== FINAL STATE ERRORS ==========\n');
fprintf('e1(T) = %.6f\n',e(end,1));
fprintf('e2(T) = %.6f\n',e(end,2));

fprintf('\nomega_bar = %.2f | M1 = %.1f | M2 = %.1f\n', omega_bar, M1, M2);

% =========================================================
function dz = system_dynamics(t, z, theta1_true, theta2_true, ...
                gamma1, gamma2, k1, k2, sigma1, sigma2, M1, M2, omega_bar, ...
                bounds1, bounds2)

    % καταστασεις 
    x      = z(1:2);
    xhat   = z(3:4);
    theta1hat = z(5:7);
    theta2hat = z(8:10);

    x1    = x(1);    x2    = x(2);
    xhat1 = xhat(1); xhat2 = xhat(2);

    % είσοδος συστήματος
    u = 1.5*sin(t) + 0.8*sin(2.3*t) + 0.5*cos(0.7*t);

    % σφάλμα πόλωσης
    omega1 = (omega_bar/sqrt(2))*sin(1.7*t);
    omega2 = (omega_bar/sqrt(2))*cos(1.3*t);

    % διανύσματα παλινδρόμισης
    phi1 = [x1; x2; u];
    phi2 = [x1; x2; u/(1+x1^2)];

    d1 = (sin(x1) + x2^2)*u;

    % πραγματικό σύστημα
    x1dot = phi1.'*theta1_true + d1 + omega1;
    x2dot = phi2.'*theta2_true + omega2;

    % σφάλματα καταστάσεων
    e1 = x1 - xhat1;
    e2 = x2 - xhat2;

    % εκτιμητής
    xhat1dot = phi1.'*theta1hat + d1 + k1*e1;
    xhat2dot = phi2.'*theta2hat + k2*e2;

    % -------------------------------------------------------
    % SWITCHING σ-ΤΡΟΠΟΠΟΙΗΣΗ 
    % σ_δ = 0        αν ||θ̂|| < M
    % σ_δ = σ̄        αν ||θ̂|| >= M
    % -------------------------------------------------------
    if norm(theta1hat) >= M1
        sigma1_sw = sigma1;
    else
        sigma1_sw = 0;
    end

    if norm(theta2hat) >= M2
        sigma2_sw = sigma2;
    else
        sigma2_sw = 0;
    end

    % τύποι ενημέρωσης πριν την προβολή
    y1 = gamma1*phi1*e1 - sigma1_sw*gamma1*theta1hat;
    y2 = gamma2*phi2*e2 - sigma2_sw*gamma2*theta2hat;

    % ΠΡΟΒΟΛΗ
    theta1hatdot = projection(theta1hat, y1, bounds1);
    theta2hatdot = projection(theta2hat, y2, bounds2);

    dz = [x1dot; x2dot; xhat1dot; xhat2dot; theta1hatdot; theta2hatdot];

end