clearvars; % clear workspace
clc; % clear command window
close all;


% Ρυθμίσεις
theta_true = [-1.0; 3.0; 0.5];

T  = 100;
Ts = 0.02;
x0 = 0.2;

input_ids = 1:3;
model_ids = 1:8;

filter_pole = 5;

% lambda = 1 σημαίνει ότι δεν υπάρχει λήθη και κάνει το αποτέλεσμα
% ανεξάρτητο από τη σειρά των δύο πειραμάτων εκπαίδευσης.
rls_P0_scale = 1e4;
rls_lambda   = 1.0;

if rls_P0_scale <= 0 || rls_lambda <= 0 || rls_lambda > 1
    error('RLS requires P0_scale > 0 and 0 < lambda <= 1.');
end

% Μια ελεύθερη προσομοίωση που ξεπερνά αυτό το όριο ταξινομείται ως αποκλίνουσα.
% Οι πραγματικές τροχιές που παράγονται από τις τρεις εισόδους παραμένουν πολύ κάτω από αυτό.
divergence_limit = 25;

t_grid = (0:Ts:T).';

ode_options = odeset( ...
    'RelTol',1e-8, ...
    'AbsTol',1e-10, ...
    'MaxStep',Ts);

num_inputs = numel(input_ids);
num_models = numel(model_ids);

% Δημιουργία των τριών ανεξάρτητων συνόλων δεδομένων
data_sets = cell(num_inputs,1);

for i = 1:num_inputs
    input_id = input_ids(i);

    [t_data,x_data] = ode45(@(t,x) true_dynamics( ...
        t,x,theta_true,input_id),t_grid,x0,ode_options);

    if numel(t_data) ~= numel(t_grid)
        error('True-system simulation did not reach T for input %d.',input_id);
    end

    u_data = arrayfun(@(t) input_signal(t,input_id),t_data);

    data_sets{i} = struct( ...
        'input_id',input_id, ...
        't',t_data, ...
        'x',x_data, ...
        'u',u_data);
end


% Δημιουργία φιλτραρισμένων παλινδρομήσεων για κάθε μοντέλο και κάθε πείραμα
regression_sets = cell(num_models,num_inputs);
basis_labels    = strings(num_models,1);
dim_phi         = zeros(num_models,1);

for m = 1:num_models
    model_id = model_ids(m);
    [phi_probe,basis_labels(m)] = basis_functions(0,0,model_id);
    dim_phi(m) = numel(phi_probe);

    for i = 1:num_inputs
        regression_sets{m,i} = build_filtered_regression( ...
            data_sets{i},model_id,filter_pole);
    end
end


% Διασταυρωμένη επικύρωση αφήνοντας μία είσοδο εκτός
K_train = Inf(num_models,num_inputs);
K_validation = Inf(num_models,num_inputs);
rls_ok = false(num_models,num_inputs);

fprintf('\n============================================================\n');
fprintf('LEAVE-ONE-INPUT-OUT CROSS-VALIDATION\n');
fprintf('K = integral_0^T (x-xhat)^2 dt from free simulation\n');
fprintf('============================================================\n');

for m = 1:num_models
    model_id = model_ids(m);

    fprintf('\nModel %d: %s\n',model_id,char(basis_labels(m)));

    for fold = 1:num_inputs
        validation_index = fold;
        training_indices = setdiff(1:num_inputs,validation_index,'stable');

        fold_regressions = regression_sets(m,training_indices);

        [theta_hat,~,fit_ok] = train_rls( ...
            fold_regressions,rls_P0_scale,rls_lambda);

        rls_ok(m,fold) = fit_ok;

        if fit_ok
            K_train_sets = Inf(numel(training_indices),1);

            for j = 1:numel(training_indices)
                train_index = training_indices(j);
                [K_train_sets(j),~,~] = free_simulation_cost( ...
                    data_sets{train_index},theta_hat,model_id, ...
                    divergence_limit,ode_options);
            end

            K_train(m,fold) = mean(K_train_sets);

            [K_validation(m,fold),~,~] = free_simulation_cost( ...
                data_sets{validation_index},theta_hat,model_id, ...
                divergence_limit,ode_options);
        end

        fprintf(['  fold %d | train inputs [%s] | validation input %d' ...
                 ' | Ktrain = %.6g | Kval = %.6g\n'], ...
            fold,num2str(input_ids(training_indices)), ...
            input_ids(validation_index),K_train(m,fold), ...
            K_validation(m,fold));
    end
end


% Στατιστικά cross validation
mean_K_train = mean(K_train,2);
mean_K_validation = mean(K_validation,2);
std_K_validation = std(K_validation,0,2);

RMSE_validation = sqrt(mean_K_validation/T);
generalization_gap_pct = 100*(mean_K_validation-mean_K_train) ./ ...
    max(mean_K_train,eps);

fit_failures = sum(~rls_ok,2);
divergent_folds = sum(~isfinite(K_validation) & rls_ok,2);
invalid_folds = sum(~isfinite(K_validation),2);

model_column = model_ids(:);

results_table = table( ...
    model_column,basis_labels,dim_phi, ...
    mean_K_train,mean_K_validation,std_K_validation, ...
    RMSE_validation,generalization_gap_pct, ...
    fit_failures,divergent_folds, ...
    'VariableNames',{ ...
        'Model','Basis_Functions','dim_phi', ...
        'Mean_K_train','Mean_K_validation','Std_K_validation', ...
        'RMSE_validation','GeneralizationGap_percent', ...
        'RLS_Failures','DivergentFolds'});

fold_variable_names = cellstr(compose('Kval_input_%d',input_ids));
fold_table = array2table(K_validation, ...
    'VariableNames',fold_variable_names);
fold_table = addvars(fold_table,model_column,basis_labels, ...
    'Before',1,'NewVariableNames',{'Model','Basis_Functions'});

fprintf('\n\n================ VALIDATION K BY FOLD ================\n');
disp(fold_table);

fprintf('\n================ MODEL COMPARISON ====================\n');
disp(results_table);


% Ανεξάρτητος έλεγχος γενίκευσης για το χειροκίνητα επιλεγμένο μοντέλο
% αφού εχω δει μια φορα τα στατιστικα και εχω επιλέξει το μοντέλο μου 
selected_model_id = 5;

selected_index = find(model_ids == selected_model_id,1);

if isempty(selected_index)
    error('selected_model_id must be one of the candidate model ids.');
end

% Επανεκπαίδευση της επιλεγμένης δομής και με τα 3 αρχικά σύνολα δεδομένων
[theta_final,~,final_fit_ok] = train_rls( ...
    regression_sets(selected_index,:),rls_P0_scale,rls_lambda);

if ~final_fit_ok
    error('Final RLS training failed for model %d.',selected_model_id);
end

% Νέες είσοδοι και νέες αρχικές συνθήκες. Αυτά τα πειράματα πρέπει να παραμείνουν
% ανέπαφα κατά την επιλογή μοντέλου, ώστε να παρέχουν έναν ειλικρινή έλεγχο γενίκευσης.
new_input_ids = 4:6;
new_initial_conditions = [-0.6; 0.6; 1.0];
num_new_tests = numel(new_input_ids);

new_data_sets = cell(num_new_tests,1);
new_predictions = cell(num_new_tests,1);

K_test = Inf(num_new_tests,1);
RMSE_test = Inf(num_new_tests,1);
max_abs_error_test = Inf(num_new_tests,1);
simulation_ok_test = false(num_new_tests,1);

for i = 1:num_new_tests
    input_id = new_input_ids(i);
    test_x0 = new_initial_conditions(i);

    [t_test,x_test] = ode45(@(t,x) true_dynamics( ...
        t,x,theta_true,input_id),t_grid,test_x0,ode_options);

    if numel(t_test) ~= numel(t_grid)
        error('True test simulation did not reach T for input %d.',input_id);
    end

    u_test = arrayfun(@(t) input_signal(t,input_id),t_test);

    new_data_sets{i} = struct( ...
        'input_id',input_id, ...
        't',t_test, ...
        'x',x_test, ...
        'u',u_test);

    [K_test(i),xhat_test,simulation_ok_test(i)] = ...
        free_simulation_cost( ...
            new_data_sets{i},theta_final,selected_model_id, ...
            divergence_limit,ode_options);

    new_predictions{i} = xhat_test;

    if simulation_ok_test(i)
        error_test = x_test-xhat_test;
        RMSE_test(i) = sqrt(K_test(i)/T);
        max_abs_error_test(i) = max(abs(error_test));
    end
end

test_column = (1:num_new_tests).';
input_column = new_input_ids(:);

generalization_table = table( ...
    test_column,input_column,new_initial_conditions, ...
    K_test,RMSE_test,max_abs_error_test,simulation_ok_test, ...
    'VariableNames',{ ...
        'TestSet','InputID','InitialCondition', ...
        'K_test','RMSE_test','MaxAbsError','SimulationOK'});

fprintf('\n================ INDEPENDENT GENERALIZATION TEST ================\n');
fprintf('Manually selected model %d: %s\n', ...
    selected_model_id,char(basis_labels(selected_index)));
fprintf('Final parameters estimated from original inputs 1-3:\n');
disp(theta_final);
disp(generalization_table);



% Διάγραμμα
figure('Name','Independent generalization tests');
tiledlayout(num_new_tests,2);

for i = 1:num_new_tests
    nexttile;
    plot(new_data_sets{i}.t,new_data_sets{i}.x,'LineWidth',1.4);
    hold on;

    if simulation_ok_test(i)
        plot(new_data_sets{i}.t,new_predictions{i},'--','LineWidth',1.3);
        legend('x','xhat','Location','best');
    else
        legend('x','Location','best');
    end

    grid on;
    ylabel('state');
    title(sprintf('New input %d, x0 = %.2f, K = %.4g', ...
        new_input_ids(i),new_initial_conditions(i),K_test(i)));

    nexttile;

    if simulation_ok_test(i)
        plot(new_data_sets{i}.t, ...
            new_data_sets{i}.x-new_predictions{i},'LineWidth',1.2);
    else
        plot(new_data_sets{i}.t,NaN(size(new_data_sets{i}.t)));
    end

    grid on;
    ylabel('x-xhat');
    title(sprintf('Prediction error, RMSE = %.4g',RMSE_test(i)));
end

xlabel('t [s]');


% Τοπικές συναρτήσεις

function dx = true_dynamics(t,x,theta_true,input_id)
    u = input_signal(t,input_id);
    dx = -0.8*x.^3.*exp(x) + theta_true(1)*x + ...
         theta_true(2)*sin(x) + theta_true(3)*exp(-x) + u;
end

function u = input_signal(t,input_id)
    switch input_id
        case 1
            u = 1.2*sin(t) + 0.8*sin(2.1*t) + 0.5*cos(0.6*t);
        case 2
            u = 1.4*sin(1.5*t) + 0.8*cos(3.0*t) - 0.6;
        case 3
            u = 1.2*sin(0.7*t) + sin(2.8*t) + 0.5*cos(4.0*t) - 0.5;
        case 4
            u = sin(0.3*t) + 0.9*cos(1.8*t) + 0.4*sin(3.5*t);
        case 5
            u = 0.7*sin(2.5*t) + 1.1*cos(0.9*t) - 0.3*sin(4.2*t) + 0.4;
        case 6
            u = 1.3*cos(1.2*t) + 0.6*sin(3.3*t) + 0.5*cos(0.4*t) - 0.7;
        otherwise
            error('Unknown input id: %d.',input_id);
    end
end

function regression = build_filtered_regression(data,model_id,filter_pole)
    t = data.t;
    x = data.x;
    u = data.u;

    num_samples = numel(t);
    dt = t(2)-t(1);

    phi0 = basis_functions(x(1),u(1),model_id);
    num_parameters = numel(phi0);

    Phi = zeros(num_samples,num_parameters);

    for k = 1:num_samples
        Phi(k,:) = basis_functions(x(k),u(k),model_id).';
    end

    % Τραπεζοειδής διακριτοποίηση του H(s)=1/(s+filter_pole).
    % Και τα δύο φίλτρα ξεκινούν από το μηδέν. Ο εκθετικός όρος παρακάτω αφαιρεί το
    % μεταβατικό της αρχικής συνθήκης από την ταυτότητα της φιλτραρισμένης παραγώγου.
    filter_a = (2-filter_pole*dt)/(2+filter_pole*dt);
    filter_b = dt/(2+filter_pole*dt);

    x_filtered = zeros(num_samples,1);
    Phi_filtered = zeros(num_samples,num_parameters);

    for k = 2:num_samples
        x_filtered(k) = filter_a*x_filtered(k-1) + ...
            filter_b*(x(k)+x(k-1));

        Phi_filtered(k,:) = filter_a*Phi_filtered(k-1,:) + ...
            filter_b*(Phi(k,:)+Phi(k-1,:));
    end

    y_filtered = x - filter_pole*x_filtered - ...
        exp(-filter_pole*t)*x(1);

    regression = struct( ...
        'Phi_filtered',Phi_filtered, ...
        'y_filtered',y_filtered, ...
        'dt',dt);
end

function [theta,P,fit_ok] = train_rls( ...
    regression_sets,P0_scale,forgetting_factor)

    first_set = regression_sets{1};
    num_parameters = size(first_set.Phi_filtered,2);

    theta = zeros(num_parameters,1);
    P = P0_scale*eye(num_parameters);
    fit_ok = true;

    for experiment = 1:numel(regression_sets)
        regression = regression_sets{experiment};
        Phi_filtered = regression.Phi_filtered;
        y_filtered = regression.y_filtered;

        % Το sqrt(dt) κάνει το RLS να ελαχιστοποιεί ένα ολοκλήρωμα ως προς τον χρόνο. Συνεπώς, το
        % αποτέλεσμα δεν αλλάζει ουσιαστικά όταν αλλάζει ο χρόνος δειγματοληψίας.
        sample_weight = sqrt(regression.dt);

        for k = 2:size(Phi_filtered,1)
            phi_k = sample_weight*Phi_filtered(k,:).';
            y_k = sample_weight*y_filtered(k);

            denominator = forgetting_factor + phi_k.'*P*phi_k;

            if ~isfinite(denominator) || denominator <= eps
                fit_ok = false;
                return;
            end

            gain = P*phi_k/denominator;
            innovation = y_k - phi_k.'*theta;

            theta = theta + gain*innovation;
            P = (P-gain*(phi_k.'*P))/forgetting_factor;
            P = 0.5*(P+P.');

            if any(~isfinite(theta)) || any(~isfinite(P(:))) || ...
                    norm(theta,inf) > 1e8
                fit_ok = false;
                return;
            end
        end
    end
end

function [K,xhat,simulation_ok] = free_simulation_cost( ...
    data,theta,model_id,divergence_limit,ode_options)

    simulation_ok = false;
    K = Inf;
    xhat = NaN(size(data.x));

    free_options = odeset(ode_options,'Events', ...
        @(t,x) divergence_event(t,x,divergence_limit));

    try
        [t_hat,xhat_raw] = ode45(@(t,x) model_dynamics( ...
            t,x,theta,model_id,data.input_id), ...
            data.t,data.x(1),free_options);

        reached_final_time = ~isempty(t_hat) && ...
            t_hat(end) >= data.t(end)-1e-8*max(1,data.t(end));

        if ~reached_final_time || numel(t_hat) ~= numel(data.t) || ...
                any(~isfinite(xhat_raw))
            return;
        end

        xhat = xhat_raw;
        error_signal = data.x-xhat;
        K = trapz(data.t,error_signal.^2);

        simulation_ok = isfinite(K);

        if ~simulation_ok
            K = Inf;
        end
    catch
        K = Inf;
        xhat = NaN(size(data.x));
        simulation_ok = false;
    end
end

function dxhat = model_dynamics(t,xhat,theta,model_id,input_id)
    u = input_signal(t,input_id);
    phi = basis_functions(xhat,u,model_id);
    dxhat = theta.'*phi;
end

function [value,isterminal,direction] = divergence_event( ...
    ~,x,divergence_limit)

    value = divergence_limit-abs(x);
    isterminal = 1;
    direction = -1;
end


% υποψήφια μοντέλα
function [phi,label] = basis_functions(x,u,model_id)
    switch model_id
        case 1
            phi = [1; u];
            label = '[1, u]';

        case 2
            phi = [1; x; u];
            label = '[1, x, u]';

        case 3
            phi = [1; x; x^2; u];
            label = '[1, x, x^2, u]';

        case 4
            phi = [1; x; x^2; x^3; u];
            label = '[1, x, x^2, x^3, u]';

        case 5
            phi = [1; x^3; sin(x); x^2*exp(x); exp(-x); u];
            label = '[1, x^3, sin(x), x^2*exp(x), exp(-x), u]';

        case 6
            phi = [1; x; x^2; x^5; sin(x); x^2*exp(x); u];
            label = '[1, x, x^2, x^5; sin(x), x^2*exp(x), u]';

        case 7
            phi = [1; x^2;  x^3; x^4; x^5; sin(x); u];
            label = '[1, x^2, x^3, x^4, x^5, sin(x), u]';

        case 8 %το ίδιο μοντέλο απλά για να δω αν έχει μηδενικό σφάλμα
            phi = [x; x^3*exp(x); exp(-x); sin(x); u];
            label = '[x, x^3*exp(x), exp(-x), sin(x), u]';

        otherwise
            error('Unknown model id: %d.',model_id);
    end
end