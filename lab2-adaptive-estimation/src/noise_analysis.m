clearvars; clc; close all;

% Παράμετροι συστήματος
g = 9.81;
l_true = 1.5; 
c_true = 0.5; 
a_true = 1/l_true;

% Κέρδη Lyapunov (Υψηλά κέρδη βοηθούν στη γρήγορη σύγκλιση)
gamma1 = 1; gamma2 = 1;
gm1 = 10; gm2 = 10;

% Ορισμός εύρους πλάτους θορύβου η0 (π.χ. από 0 έως 0.2)
eta0_vector = linspace(0, 0.1, 10); 
mean_error_c = zeros(size(eta0_vector));
mean_error_l = zeros(size(eta0_vector));

tspan = [0 60]; % Μεγάλο tspan για να προλάβει να συγκλίνει
x0 = [0.1; 0; 0; 0; 0.4; 1/1.2]; % Αρχικές τιμές κοντά στις πραγματικές

for i = 1:length(eta0_vector)
    eta0 = eta0_vector(i);
    
    % Επίλυση
    [t, x] = ode45(@(t, x) dynamics_with_noise(t, x, g, a_true, c_true, gamma1, gamma2, gm1, gm2, eta0), tspan, x0);
    
    % Υπολογισμός σφαλμάτων στο τελευταίο 20% του χρόνου (Steady State)
    % Παίρνουμε το μέσο απόλυτο σφάλμα στο τέλος για να αγνοήσουμε το αρχικό μεταβατικό
    idx = t > (0.8 * tspan(2)); 
    
    current_c_hat = x(idx, 5);
    current_l_hat = 1./x(idx, 6);
    
    mean_error_c(i) = mean(abs(c_true - current_c_hat));
    mean_error_l(i) = mean(abs(l_true - current_l_hat));
end

% Δημιουργία Γραφημάτων
figure('Units', 'pixels', 'Position', [100, 100, 1000, 400]);

subplot(2,1,1);
plot(eta0_vector, mean_error_c, 'ro-', 'LineWidth', 2);
xlabel('Πλάτος Θορύβου \eta_0'); ylabel('Μέσο Σφάλμα c');
title('Σφάλμα Εκτίμησης Απόσβεσης συναρτήσει του Θορύβου'); grid on;

subplot(2,1,2);
plot(eta0_vector, mean_error_l, 'bo-', 'LineWidth', 2);
xlabel('Πλάτος Θορύβου \eta_0'); ylabel('Μέσο σφάλμα l');
title('Σφάλμα Εκτίμησης Μήκους συναρτήσει του Θορύβου'); grid on;





function dxdt = dynamics_with_noise(t, x, g, a, c, g1, g2, gm1, gm2, eta0)
    th1 = x(1); th2 = x(2);      
    th1h = x(3); th2h = x(4);    
    ch = x(5); ah = x(6);        
    
    % Θόρυβος στις μετρήσεις
    noise = eta0 * sin(20 * pi * t);
    th1_m = th1 + noise;  
    th2_m = th2 + noise;  
    u = 0.5 * sin(t);
    u_m = u + noise; 
    
    e1_m = th1_m - th1h;
    e2_m = th2_m - th2h;
    
    % Πραγματικό Σύστημα
    dth1 = th2;
    dth2 = -g * a * sin(th1) - c * th2 + u;
    
    % Εκτιμητής (με θορυβώδεις μετρήσεις)
    dth1h = th2_m + gm1 * e1_m;
    dth2h = -g * ah * sin(th1_m) - ch * th2_m + u_m + gm2 * e2_m;
    
    % Νόμοι Ενημέρωσης
    dch = -g1 * e2_m * th2_m;
    dah = -g2 * e2_m * g * sin(th1_m);

    if ah < 0.1, dah = max(0, dah); end

    dxdt = [dth1; dth2; dth1h; dth2h; dch; dah];
end
