clearvars; % clear workspace
clc; % clear command window
close all

%ορισμος παραμέτρων
m = 0.8;  % ε[0.75 1]
k = 12;   % ε[10 15]
c = 0.25; % ε[0.15 0.35]

%μηδενικες αρχικες συνθηκες
x0 = [0; 0];

%ορισμος φιλτρου 
s = tf('s');
p1 = 1;
p2 = 1;
L = (s+p1)*(s+p2);

Ts_vec = 0.001:0.01:0.4;

% Πίνακες για τα σφάλματα
err_m = zeros(size(Ts_vec));
err_c = zeros(size(Ts_vec));
err_k = zeros(size(Ts_vec));

for i = 1:length(Ts_vec)
    Ts_curr = Ts_vec(i);
    t_span_curr = 0:Ts_curr:20;
    
    % λυση της ΔΕ για το συγκεκριμένο Ts
    [t_curr, sol_curr] = ode45(@(t, x) ode_sol(t, x, m, k, c), t_span_curr, x0);
    
    pos_curr = sol_curr(:, 1);
    u_curr = 5*sin(2.5 * t_curr);
    
    %κατασκευη του πινακα φ 
    z1_c = lsim(-s/L, pos_curr, t_curr);
    z2_c = lsim(-1/L, pos_curr, t_curr);
    z3_c = lsim(1/L, u_curr, t_curr);
    
    Phi_curr = [z1_c, z2_c, z3_c];
    y_curr = pos_curr;
    
    % ελάχιστα τετράγωνα
    theta_hat_curr = (Phi_curr' * Phi_curr) \ (Phi_curr' * y_curr);

    m_i = 1 / theta_hat_curr(3);
    c_i = (theta_hat_curr(1) + 2) * m_i;
    k_i = (theta_hat_curr(2) + 1) * m_i;
   
    err_m(i) = abs(m - m_i);
    err_c(i) = abs(c - c_i);
    err_k(i) = abs(k - k_i);
end


% διαγραμματα του σφαλματος καθε παραμετρου και της περιοδου δειγματοληψιας

figure('Units', 'pixels', 'Position', [100, 100, 1000, 600]);
subplot(3,1,1);
plot(Ts_vec, err_m, '-ro', 'LineWidth', 1.5, 'MarkerFaceColor', 'r');
grid on;
ylabel('σφάλμα m');

subplot(3,1,2);
plot(Ts_vec, err_c, '-go', 'LineWidth', 1.5, 'MarkerFaceColor', 'g');
grid on;
ylabel('σφάλμα c');

subplot(3,1,3);
plot(Ts_vec, err_k, '-bo', 'LineWidth', 1.5, 'MarkerFaceColor', 'b');
grid on;
ylabel('σφάλμα k');
xlabel('Περίοδος δειγματοληψίας Ts [sec]');
