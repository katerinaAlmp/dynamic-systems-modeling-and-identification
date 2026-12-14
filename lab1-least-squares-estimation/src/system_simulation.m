clearvars; % clear workspace
clc; % clear command window
close all;

%μηδενικες αρχικες συνθηκες
x0 = [0; 0];

%ορισμος παραμέτρων
m = 0.8;  % ε[0.75 1]
k = 12;   % ε[10 15]
c = 0.25; % ε[0.15 0.35]

%μηδενικες αρχικες συνθηκες
x0 = [0; 0];

tspan = 0:0.0005:20; 

% λυση της δε με ode45
[t, sol] = ode45(@(t, x) ode_sol(t, x, m, k, c),  tspan, x0);

position = sol(:, 1);
velocity = sol(:, 2);


% γραφικες παραστασεις
figure('Units', 'pixels', 'Position', [100, 100, 1000, 300]);
plot(t, position);
title('Μετατόπιση x(t)');
xlabel('χρόνος [s]');
ylabel('θέση [m]');

figure('Units', 'pixels', 'Position', [100, 100, 1000, 300]);
plot(t, velocity);
title('Ταχύτητα dx(t)/dt');
xlabel('χρόνος [s]');
ylabel('ταχύτητα [m/s]');