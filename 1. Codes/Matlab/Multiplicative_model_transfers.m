%% MODEL %%

%% Housekeeping

clear all
clc
close all

%% Exogenous Parameters

% labour demand elasticity
theta = 3; % Hsieh and Moretti (2019), Adao et al. (2024)

% employment elasticity to wages
b = 1/(0.3); % extensive margin labour supply elasticity

%% Moments
neduc = 3;
ncountries = 2;
Nt = 2;

moments = readtable("../../Output/Temp/model_moments.csv");

% create vectors that contain the moments
w_s_w_L = zeros(neduc, Nt, ncountries);
g_s = zeros(neduc, Nt, ncountries);
l_y_s = zeros(neduc, Nt, ncountries);
l_o_s = zeros(neduc, Nt, ncountries);
rho_y_s = zeros(neduc, Nt, ncountries);
rho_o_s = zeros(neduc, Nt, ncountries);
transfer_y = zeros(neduc, Nt, ncountries);
transfer_o = zeros(neduc, Nt, ncountries);
N_o = zeros(Nt, ncountries);
N_y = zeros(Nt, ncountries);
w_L = zeros(Nt, ncountries);

% fill the vectors
    w_s_w_L(:,:,1) = moments{1:2,3:5}';
    w_s_w_L(:,:,2) = moments{3:4,3:5}';

    g_s(:,:,1) = moments{1:2,6:8}';
    g_s(:,:,2) = moments{3:4,6:8}';

    l_y_s(1,:,1) = moments{1:2,'e0y'};
    l_y_s(1,:,2) = moments{3:4,'e0y'};
    l_y_s(2,:,1) = moments{1:2,'e1y'};
    l_y_s(2,:,2) = moments{3:4,'e1y'};
    l_y_s(3,:,1) = moments{1:2,'e2y'};
    l_y_s(3,:,2) = moments{3:4,'e2y'};
    l_o_s(1,:,1) = moments{1:2,'e0o'};
    l_o_s(1,:,2) = moments{3:4,'e0o'};
    l_o_s(2,:,1) = moments{1:2,'e1o'};
    l_o_s(2,:,2) = moments{3:4,'e1o'};
    l_o_s(3,:,1) = moments{1:2,'e2o'};
    l_o_s(3,:,2) = moments{3:4,'e2o'};

    rho_y_s(1,:,1) = moments{1:2,'rho_0_t'};
    rho_y_s(1,:,2) = moments{3:4,'rho_0_t'};
    rho_y_s(2,:,1) = moments{1:2,'rho_1_t'};
    rho_y_s(2,:,2) = moments{3:4,'rho_1_t'};
    rho_y_s(3,:,1) = moments{1:2,'rho_2_t'};
    rho_y_s(3,:,2) = moments{3:4,'rho_2_t'};
    rho_o_s(1,:,1) = moments{1:2,'rho_0_tm1'};
    rho_o_s(1,:,2) = moments{3:4,'rho_0_tm1'};
    rho_o_s(2,:,1) = moments{1:2,'rho_1_tm1'};
    rho_o_s(2,:,2) = moments{3:4,'rho_1_tm1'};
    rho_o_s(3,:,1) = moments{1:2,'rho_2_tm1'};
    rho_o_s(3,:,2) = moments{3:4,'rho_2_tm1'};

    N_y(:,1) = moments{1:2,'N_y'};
    N_y(:,2) = moments{3:4,'N_y'};
    N_o(:,1) = moments{1:2,'N_o'};
    N_o(:,2) = moments{3:4,'N_o'};

    w_L(:,1) = moments{1:2,'w_base'};
    w_L(:,2) = moments{3:4,'w_base'};

    transfer_y(1,:,1) = moments{1:2,'transfer_0_y'};
    transfer_y(1,:,2) = moments{3:4,'transfer_0_y'};
    transfer_y(2,:,1) = moments{1:2,'transfer_1_y'};
    transfer_y(2,:,2) = moments{3:4,'transfer_1_y'};
    transfer_y(3,:,1) = moments{1:2,'transfer_2_y'};
    transfer_y(3,:,2) = moments{3:4,'transfer_2_y'};
    transfer_o(1,:,1) = moments{1:2,'transfer_0_o'};
    transfer_o(1,:,2) = moments{3:4,'transfer_0_o'};
    transfer_o(2,:,1) = moments{1:2,'transfer_1_o'};
    transfer_o(2,:,2) = moments{3:4,'transfer_1_o'};
    transfer_o(3,:,1) = moments{1:2,'transfer_2_o'};
    transfer_o(3,:,2) = moments{3:4,'transfer_2_o'};

%% derived quantities from data moments

N_y = permute(repmat(N_y,1,1,neduc), [3 1 2]);
N_o = permute(repmat(N_o,1,1,neduc), [3 1 2]);

N_y = N_y./(N_y + N_o);
N_o = N_o./(N_y + N_o);

n_growth = N_y./N_o - 1;
%n_growth=zeros(neduc, Nt, ncountries);
rho_growth = rho_y_s./rho_o_s-1;
rho_growth_L = repmat(rho_growth(3,:,:), neduc,1,1);

%obtain the transfer rate from the transfer size
tau_y = transfer_y./(1-l_y_s);
tau_o = transfer_o./(1-l_o_s);

ttau_y = tau_y./(w_s_w_L);
ttau_o = tau_o./(w_s_w_L);

% labour supply
L_s = (1+g_s).*l_o_s.*N_o.*rho_o_s + l_y_s .* N_y .* rho_y_s;
L_L = repmat(L_s(3,:,:),neduc,1,1);

%% estimate parameters

a_s = 1/(1-1/theta)*( log(w_s_w_L) + 1/theta * log(L_s./L_L) );
w_L = log(permute(repmat(w_L,1,1,neduc), [3 1 2]));

a_L = (1-1/theta).*w_L + 1/theta.*(1-1/theta).*log(L_L) - 1/theta.*log(repmat(sum(exp(a_s).*(L_s).^(1-1/theta),1),neduc,1,1));

%a_L = (1-1/theta).*w_L + (1-1/theta).*log(repmat(sum(w_s_w_L.*L_s,1),neduc,1,1)) - log(repmat(sum(exp(a_s).*(L_s).^(1-1/theta),1),neduc,1,1));

% Find a/kappa
alpha_kappa_o_s = -log(1+g_s-ttau_o) - log(w_s_w_L) - w_L - log(1+b) + b.*log(l_o_s);
alpha_kappa_y_s = -log(1-ttau_y)     -log(w_s_w_L)  - w_L - log(1+b) + b.*log(l_y_s);

% Derive the actual parameters from the log ratios
A_s = exp(a_s + a_L);
w_s = w_s_w_L.*exp(w_L);
alpha_kappa_o_s = exp(alpha_kappa_o_s);
alpha_kappa_y_s = exp(alpha_kappa_y_s);

% find kappa by matching the education shares
alpha_o_stp1 = repmat(alpha_kappa_o_s(:,2,:),1,Nt,1);

alpha_y_L = repmat(alpha_kappa_y_s(3,:,:),neduc,1,1);
alpha_o_L = repmat(alpha_kappa_o_s(3,:,:),neduc,1,1);

A_L = repmat(A_s(3,:,:),neduc,1,1);

alpha_o_Ltp1 = repmat(alpha_o_L(:,2,:),1,Nt,1);

dw_s = w_s(:,2,:)./w_s(:,1,:) -1;
dw_s = repmat(dw_s,1,Nt,1);
dw_s(:,2,:) = 0;
dw_L = repmat(dw_s(3,:,:),neduc,1,1);
dw_L(:,2,:) = 0;
g_s_t1 = repmat(g_s(:,2,:),1,Nt,1);
g_L_t1 = repmat(g_s_t1(3,:,:),neduc,1,1);
g_L = repmat(g_s(3,:,:),neduc,1,1);
w_L = repmat(w_s(3,:,:),neduc,1,1);
w_s_w_L1 = w_s./w_L;
wage_growth = repmat(w_s(:,2,:)./w_s(:,1,:),1,Nt,1) -1;
wage_growth_L = repmat(wage_growth(3,:,:),neduc,1,1);
ttau_y_L = repmat(ttau_y(3,:,:),neduc,1,1);
ttau_o_L = repmat(ttau_o(3,:,:),neduc,1,1);
ttau_o_t1 = repmat(ttau_o(:,2,:),1,Nt,1);
ttau_o_L_t1 = repmat(ttau_o_t1(3,:,:),neduc,1,1);

rho_ratio = rho_y_s./repmat(rho_y_s(3,:,:), neduc,1,1);

%find kappa
dist_cycle = 1;
kappa_s = ones(neduc,Nt,ncountries); % guess a value for kappa;
while(dist_cycle>1e-08)
    kappa_old = kappa_s;

    % notice that since we are using alpha/kappa, the term (kappa_s.^(1/b) ) .* (ttau_y + ttau_o_t1) ./ w_s.^(1/b) 
    % is divided by (kappa_s.^(1/b) ), hence it is just  (ttau_y_L + ttau_o_L_t1) ./ w_L.^(1/b) 
    Omega = ( (1-ttau_y).^(1+1/b) .* alpha_kappa_y_s.^(1/b) + ...
                (1+g_s_t1-ttau_o_t1).^(1+1/b) .* (1+wage_growth).^(1+1/b) .* alpha_o_stp1.^(1/b) + ...
                (ttau_y + ttau_o_t1) ./ w_s.^(1/b) ) ...
        ./ ( (1-ttau_y_L).^(1+1/b) .* alpha_y_L.^(1/b) + ...
                (1+g_L_t1-ttau_o_L_t1).^(1+1/b) .* (1+wage_growth_L).^(1+1/b) .*  alpha_o_Ltp1.^(1/b) + ...
                (ttau_y_L + ttau_o_L_t1) ./ w_L.^(1/b) );

    kappa_s = rho_ratio .* ( ( (1-ttau_y).^(1/b) .* alpha_kappa_y_s.^(1/b) + ((1+g_s) .* (1+g_s-ttau_o).^(1/b) .* alpha_kappa_o_s.^(1/b) )./((1+n_growth).*(1+rho_growth)) ) ...
                           ./ ( (1-ttau_y_L).^(1/b) .* alpha_y_L.^(1/b) + ((1+g_L) .* (1+g_L-ttau_o_L).^(1/b) .* alpha_o_L.^(1/b))./((1+n_growth).*(1+rho_growth_L)) )  ) ...
        .* (A_s./A_L).^(1-theta) .* Omega.^(-(1+b*theta)/(1+b));

    kappa_s = kappa_s.^(-(1+b)./(theta*b + 1));
    kappa_s = repmat(kappa_s(:,1,:),1,Nt,1);

    dist_cycle = sum(abs(kappa_s - kappa_old));
    kappa_s = kappa_s./2 + kappa_old./2;
end

% get alphas
alpha_o_s = alpha_kappa_o_s .* kappa_s;
alpha_y_s = alpha_kappa_y_s .* kappa_s;
alpha_y_L = repmat(alpha_y_s(3,:,:),neduc,1,1);
alpha_o_L = repmat(alpha_o_s(3,:,:),neduc,1,1);
kappa_L = repmat(kappa_s(3,:,:), neduc,1,1);

% estimate the implied relative expectations

relative_exp = rho_ratio .* ( ( (1-ttau_y).^(1/b) .* alpha_y_s.^(1/b) + ((1+g_s) .* (1+g_s-ttau_o).^(1/b) .* alpha_o_s.^(1/b) )./((1+n_growth).*(1+rho_growth)) ) ...
                              ./ ( (1-ttau_y_L).^(1/b) .* alpha_y_L.^(1/b) + ((1+g_L) .* (1+g_L-ttau_o_L).^(1/b) .* alpha_o_L.^(1/b))./((1+n_growth).*(1+rho_growth_L)) )  ) ...
                .* kappa_s.^(theta) .* (A_s./A_L).^(1-theta);
relative_exp = relative_exp .^((1+b)/(1+b*theta));

%% save parameters
% Put the parameters in the same common object
Parameters.alpha_y_s = squeeze(alpha_y_s(:,2,:));
Parameters.alpha_o_s = squeeze(alpha_o_s(:,2,:));
Parameters.g_s = squeeze(g_s(:,2,:));
Parameters.A_s = squeeze(A_s(:,2,:));
Parameters.kappa_s = squeeze(kappa_s(:,2,:));
Parameters.ttau_y = ttau_y;
Parameters.ttau_o = ttau_o;
Parameters.tau_y = tau_y;
Parameters.tau_o = tau_o;

Parameters.b = b;
Parameters.N_y = squeeze(N_y(:,2,:));
Parameters.N_o = squeeze(N_o(:,2,:));
Parameter.n_growth = squeeze(n_growth(:,2,:));
Parameters.theta = theta;

Initial_conditions.rho = squeeze(rho_o_s(:,2,:));
Initial_conditions.rhoy = squeeze(rho_y_s(:,2,:));
Initial_conditions.relative_exp = squeeze(relative_exp(:,2,:));

param_table = zeros(1,4);
param_table(1:3,:) = [squeeze(alpha_y_s(:,:,1)) squeeze(alpha_y_s(:,:,2))];
param_table(4:6,:) = [squeeze(alpha_o_s(:,:,1)) squeeze(alpha_o_s(:,:,2))];
param_table(7:9,:) = [squeeze(g_s(:,:,1)) squeeze(g_s(:,:,2))];
param_table(10:12,:) = [squeeze(A_s(:,:,1)) squeeze(A_s(:,:,2))];
param_table(13:15,:) = [squeeze(kappa_s(:,:,1)) squeeze(kappa_s(:,:,2))];
param_table(16,:) = [squeeze(n_growth(1,:,1)) squeeze(n_growth(1,:,2))];
param_table(17:19,:) = [squeeze(ttau_y(:,:,1)) squeeze(ttau_y(:,:,2))];
param_table(20:22,:) = [squeeze(ttau_o(:,:,1)) squeeze(ttau_o(:,:,2))];
fid = fopen( '../../Output/Tables/param_table_transfers.tex', 'wt' );
fprintf( fid, '\\begin{tabular}{llcccc}\n');
fprintf(fid, '\\toprule\n');
fprintf(fid, '\\multicolumn{2}{l}{ } & \\multicolumn{2}{c}{Poor} & \\multicolumn{2}{c}{Rich}  \\\\ \n');
fprintf(fid, ' & Skill & 2004 & 2018 & 2004 & 2018 \\\\ \n');
fprintf(fid, '\\midrule\n');
fprintf(fid, '& High & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(1,:),2,"decimals") );
fprintf(fid, ' $\\alpha^Y$ & Mid & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(2,:),2,"significant") );
fprintf(fid, '& Low & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(3,:),2,"decimals") );
fprintf(fid, '\\midrule\n');
fprintf(fid, '& High & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(4,:),2,"decimals") );
fprintf(fid, ' $\\alpha^O$ & Mid & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(5,:),2,"decimals") );
fprintf(fid, '& Low & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(6,:),2,"decimals") );
fprintf(fid, '\\midrule\n');
fprintf(fid, '& High & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(7,:),2,"decimals") );
fprintf(fid, ' $g$ & Mid & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(8,:),2,"decimals") );
fprintf(fid, '& Low & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(9,:),2,"decimals") );
fprintf(fid, '\\midrule\n');
fprintf(fid, '& High & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(10,:),2,"decimals") );
fprintf(fid, ' $A$ & Mid & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(11,:),2,"decimals") );
fprintf(fid, '& Low & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(12,:),2,"decimals") );
fprintf(fid, '\\midrule\n');
fprintf(fid, '& High & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(13,:),2,"decimals") );
fprintf(fid, ' $\\kappa$ & Mid & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(14,:),2,"decimals") );
fprintf(fid, '& Low & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(15,:),2,"decimals") );
fprintf(fid, '\\midrule\n');
fprintf(fid, ' $\\Delta n$ & & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(16,:),2,"decimals") );
fprintf(fid, '\\midrule\n');
fprintf(fid, ' & High & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(17,:),2,"decimals") );
fprintf(fid, ' $\\tau^y/w$ & Mid & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(18,:),2,"decimals") );
fprintf(fid, ' & Low & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(19,:),2,"decimals") );
fprintf(fid, '\\midrule\n');
fprintf(fid, ' & High & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(20,:),2,"decimals") );
fprintf(fid, ' $\\tau^o/w$ & Mid & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(21,:),2,"decimals") );
fprintf(fid, ' & Low & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(22,:),2,"decimals") );
fprintf(fid, '\\bottomrule\n');
fprintf( fid, '\\end{tabular}');
fclose(fid);

%% CREATE TABLE - TURNING ON ONE SHOCK AT A TIME

Parameters.alpha_y_s = squeeze(alpha_y_s(:,1,:));
Parameters.alpha_o_s = squeeze(alpha_o_s(:,1,:));
Parameters.g_s = squeeze(g_s(:,1,:));
Parameters.A_s = squeeze(A_s(:,1,:));
Parameters.kappa_s = squeeze(kappa_s(:,2,:));
Parameters.b = b;
Parameters.N_y = squeeze(N_y(:,1,:));
Parameters.N_o = squeeze(N_o(:,1,:));
Parameter.n_growth = squeeze(n_growth(:,1,:));
Parameters.theta = theta;

Parameters.ttau_y = squeeze(ttau_y(:,1,:));
Parameters.ttau_o = squeeze(ttau_o(:,1,:));
Parameters.tau_y = squeeze(tau_y(:,1,:).*w_L(:,1,:));
Parameters.tau_o = squeeze(tau_o(:,1,:).*w_L(:,1,:));

Initial_conditions.rho = squeeze(rho_o_s(:,2,:));
Initial_conditions.rhoy = squeeze(rho_y_s(:,2,:));
Initial_conditions.relative_exp = squeeze(relative_exp(:,2,:));

% declare tables
AGIR_table_output = zeros(2,7);
AGIR_growth_table_output = zeros(2,7);
AGIR_emp_growth_table_output = zeros(2,7);
AGIR_wage_growth_table_output = zeros(2,7);

% calculate data's AGIR
income_data_old = squeeze(sum(l_o_s .* rho_o_s .* w_s .* (1+g_s) + transfer_o.*rho_o_s .* w_L ,1));
employment_data_old = squeeze(sum(l_o_s .* rho_o_s,1));
wage_data_old = squeeze(sum(rho_o_s .* w_s .* (1+g_s),1));
emp_comp_old = (employment_data_old(2,:) - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
wage_comp_old = (wage_data_old(2,:) - wage_data_old(1,:)).*employment_data_old(1,:)./income_data_old(1,:);

income_data_young = squeeze(sum(l_y_s .* rho_y_s .* w_s + transfer_y.*rho_y_s .* w_L ,1));
employment_data_young = squeeze(sum(l_y_s .* rho_y_s,1));
wage_data_young = squeeze(sum(rho_y_s .* w_s,1));
emp_comp_young = (employment_data_young(2,:) - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
wage_comp_young = (wage_data_young(2,:) - wage_data_young(1,:)).*employment_data_young(1,:)./income_data_young(1,:);

AGIR_data = income_data_old./income_data_young;

AGIR_table_output(1,1:2) = AGIR_data(:,1);
AGIR_table_output(2,1:2) = AGIR_data(:,2);
AGIR_growth_table_output(:,2) = AGIR_data(2,:) - AGIR_data(1,:);
AGIR_emp_growth_table_output(:,2) = emp_comp_old - emp_comp_young;
AGIR_wage_growth_table_output(:,2) = wage_comp_old - wage_comp_young;

% check that model reproduces correct agir
Parameters_origin.alpha_y_s = squeeze(alpha_y_s(:,2,:));
Parameters_origin.alpha_o_s = squeeze(alpha_o_s(:,2,:));
Parameters_origin.g_s = squeeze(g_s(:,2,:));
Parameters_origin.A_s = squeeze(A_s(:,2,:));
Parameters_origin.kappa_s = squeeze(kappa_s(:,2,:));
Parameters_origin.b = b;
Parameters_origin.N_y = squeeze(N_y(:,2,:));
Parameters_origin.N_o = squeeze(N_o(:,2,:));
Parameters_origin.n_growth = squeeze(n_growth(:,2,:));
Parameters_origin.theta = theta;
Parameters_origin.ttau_y = squeeze(ttau_y(:,2,:));
Parameters_origin.ttau_o = squeeze(ttau_o(:,2,:));
Parameters_origin.tau_y = squeeze(tau_y(:,2,:).*w_L(:,2,:));
Parameters_origin.tau_o = squeeze(tau_o(:,2,:).*w_L(:,2,:));
% 2018
    Moments = solve_dynamic_eq_transfer(Parameters_origin, Initial_conditions, squeeze(w_s(:,2,:)), neduc);
    AGIR_model2018 = sum(Moments.l_o_s .* Moments.rho_o_s .* Moments.w_s .* (1+Parameters_origin.g_s) + Moments.ttau_o .* Moments.rho_o_s .* Moments.w_s .* (1-Moments.l_o_s),1)./sum(Moments.l_y_s .* Moments.rho_y_s .* Moments.w_s + Moments.ttau_y .* Moments.rho_y_s .* Moments.w_s .* (1-Moments.l_y_s),1)

% 2004
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_o_s(:,1,:));
    Initial_conditions2.relative_exp = squeeze(relative_exp(:,1,:));
    Moments = solve_dynamic_eq_transfer(Parameters, Initial_conditions2, squeeze(w_s(:,1,:)), neduc);
    AGIR_model2004 = sum(Moments.l_o_s .* Moments.rho_o_s .* Moments.w_s .* (1+Parameters.g_s) + Moments.ttau_o .* Moments.rho_o_s .* Moments.w_s .* (1-Moments.l_o_s),1)./sum(Moments.l_y_s .* Moments.rho_y_s .* Moments.w_s + Moments.ttau_y .* Moments.rho_y_s .* Moments.w_s  .* (1-Moments.l_y_s),1)

% CHANGE PRODUCTIVITY ONLY
    Parameters2 = Parameters;
    Parameters2.A_s = squeeze(A_s(:,2,:));
    
    Moments = solve_dynamic_eq_transfer(Parameters2, Initial_conditions2, squeeze(w_s(:,2,:)), neduc);

    income_cf_old = sum(Moments.l_o_s .* Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s) + Moments.ttau_o .* Moments.rho_o_s .* Moments.w_s .* (1-Moments.l_o_s),1);
    employment_cf_old = squeeze(sum(Moments.l_o_s .* Moments.rho_o_s,1));
    wage_cf_old = squeeze(sum(Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s),1));
    emp_comp_old = (employment_cf_old - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(1,:)./income_data_old(1,:);

    income_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s .* Moments.w_s + Moments.ttau_y .* Moments.rho_y_s .* Moments.w_s  .* (1-Moments.l_y_s),1));
    employment_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s,1));
    wage_cf_young = squeeze(sum(Moments.rho_y_s .* Moments.w_s,1));
    emp_comp_young = (employment_cf_young - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(1,:)./income_data_young(1,:);

    AGIR_cf = income_cf_old./income_cf_young

    AGIR_table_output(:,3) = AGIR_cf;
    AGIR_growth_table_output(:,3) = AGIR_cf - AGIR_data(1,:);
    AGIR_emp_growth_table_output(:,3) = emp_comp_old - emp_comp_young;
    AGIR_wage_growth_table_output(:,3) = wage_comp_old - wage_comp_young;

 % CHANGE EXPERIENCE PREMIUM ONLY
    Parameters2 = Parameters;
    Parameters2.g_s = squeeze(g_s(:,2,:));
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_o_s(:,1,:));
    Initial_conditions2.relative_exp = squeeze(relative_exp(:,1,:));
    Moments = solve_dynamic_eq_transfer(Parameters2, Initial_conditions2, squeeze(w_s(:,2,:)), neduc);

    income_cf_old = sum(Moments.l_o_s .* Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s) + Moments.ttau_o .* Moments.rho_o_s .* Moments.w_s .* (1-Moments.l_o_s),1);
    employment_cf_old = squeeze(sum(Moments.l_o_s .* Moments.rho_o_s,1));
    wage_cf_old = squeeze(sum(Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s),1));
    emp_comp_old = (employment_cf_old - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(1,:)./income_data_old(1,:);

    income_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s .* Moments.w_s + Moments.ttau_y .* Moments.rho_y_s .* Moments.w_s  .* (1-Moments.l_y_s),1));
    employment_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s,1));
    wage_cf_young = squeeze(sum(Moments.rho_y_s .* Moments.w_s,1));
    emp_comp_young = (employment_cf_young - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(1,:)./income_data_young(1,:);

    AGIR_cf = income_cf_old./income_cf_young

    AGIR_table_output(:,4) = AGIR_cf;
    AGIR_growth_table_output(:,4) = AGIR_cf - AGIR_data(1,:);
    AGIR_emp_growth_table_output(:,4) = emp_comp_old - emp_comp_young;
    AGIR_wage_growth_table_output(:,4) = wage_comp_old - wage_comp_young;

 % CHANGE OUTSIDE OPTION ONLY
    Parameters2 = Parameters;
    Parameters2.tau_y = squeeze(tau_y(:,2,:));
    Parameters2.tau_o = squeeze(tau_o(:,2,:));

    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_o_s(:,1,:));
    Initial_conditions2.relative_exp = squeeze(relative_exp(:,1,:));
    Moments = solve_dynamic_eq_transfer(Parameters2, Initial_conditions2, squeeze(w_s(:,2,:)), neduc);

    income_cf_old = sum(Moments.l_o_s .* Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s) + Moments.ttau_o .* Moments.rho_o_s .* Moments.w_s .* (1-Moments.l_o_s),1);
    employment_cf_old = squeeze(sum(Moments.l_o_s .* Moments.rho_o_s,1));
    wage_cf_old = squeeze(sum(Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s),1));
    emp_comp_old = (employment_cf_old - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(1,:)./income_data_old(1,:);

    income_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s .* Moments.w_s + Moments.ttau_y .* Moments.rho_y_s .* Moments.w_s  .* (1-Moments.l_y_s),1));
    employment_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s,1));
    wage_cf_young = squeeze(sum(Moments.rho_y_s .* Moments.w_s,1));
    emp_comp_young = (employment_cf_young - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(1,:)./income_data_young(1,:);

    AGIR_cf = income_cf_old./income_cf_young

    AGIR_table_output(:,5) = AGIR_cf;
    AGIR_growth_table_output(:,5) = AGIR_cf - AGIR_data(1,:);
    AGIR_emp_growth_table_output(:,5) = emp_comp_old - emp_comp_young;
    AGIR_wage_growth_table_output(:,5) = wage_comp_old - wage_comp_young;

 % CHANGE AGEING ONLY
    Parameters2 = Parameters;
    Parameters2.N_y = squeeze(N_y(:,2,:));
    Parameters2.N_o = squeeze(N_o(:,2,:));
    Parameter2.n_growth = squeeze(n_growth(:,2,:));
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_o_s(:,1,:));
    Initial_conditions2.relative_exp = squeeze(relative_exp(:,1,:));
    Moments = solve_dynamic_eq_transfer(Parameters2, Initial_conditions2, squeeze(w_s(:,2,:)), neduc);

    income_cf_old = sum(Moments.l_o_s .* Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s) + Moments.ttau_o .* Moments.rho_o_s .* Moments.w_s .* (1-Moments.l_o_s),1);
    employment_cf_old = squeeze(sum(Moments.l_o_s .* Moments.rho_o_s,1));
    wage_cf_old = squeeze(sum(Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s),1));
    emp_comp_old = (employment_cf_old - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(1,:)./income_data_old(1,:);

    income_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s .* Moments.w_s + Moments.ttau_y .* Moments.rho_y_s .* Moments.w_s  .* (1-Moments.l_y_s),1));
    employment_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s,1));
    wage_cf_young = squeeze(sum(Moments.rho_y_s .* Moments.w_s,1));
    emp_comp_young = (employment_cf_young - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(1,:)./income_data_young(1,:);

    AGIR_cf = income_cf_old./income_cf_young

    AGIR_table_output(:,6) = AGIR_cf;
    AGIR_growth_table_output(:,6) = AGIR_cf - AGIR_data(1,:);
    AGIR_emp_growth_table_output(:,6) = emp_comp_old - emp_comp_young;
    AGIR_wage_growth_table_output(:,6) = wage_comp_old - wage_comp_young;

    % CHANGE INITIAL EDUCATION OLD
    Parameters2 = Parameters;
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_o_s(:,2,:));
    Initial_conditions2.relative_exp = squeeze(relative_exp(:,2,:));
    Moments = solve_dynamic_eq_transfer(Parameters2, Initial_conditions2, squeeze(w_s(:,2,:)), neduc);

    income_cf_old = sum(Moments.l_o_s .* Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s) + Moments.ttau_o .* Moments.rho_o_s .* Moments.w_s .* (1-Moments.l_o_s),1);
    employment_cf_old = squeeze(sum(Moments.l_o_s .* Moments.rho_o_s,1));
    wage_cf_old = squeeze(sum(Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s),1));
    emp_comp_old = (employment_cf_old - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(1,:)./income_data_old(1,:);

    income_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s .* Moments.w_s + Moments.ttau_y .* Moments.rho_y_s .* Moments.w_s  .* (1-Moments.l_y_s),1));
    employment_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s,1));
    wage_cf_young = squeeze(sum(Moments.rho_y_s .* Moments.w_s,1));
    emp_comp_young = (employment_cf_young - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(1,:)./income_data_young(1,:);

    AGIR_cf = income_cf_old./income_cf_young

    AGIR_table_output(:,7) = AGIR_cf;
    AGIR_growth_table_output(:,7) = AGIR_cf - AGIR_data(1,:);
    AGIR_emp_growth_table_output(:,7) = emp_comp_old - emp_comp_young;
    AGIR_wage_growth_table_output(:,7) = wage_comp_old - wage_comp_young;

  % CHANGE ALL TOGETHER
    Parameters2 = Parameters;
    Parameters2.A_s = squeeze(A_s(:,2,:));
    Parameters2.tau_y = squeeze(tau_y(:,2,:));
    Parameters2.tau_o = squeeze(tau_o(:,2,:));
    Parameters2.g_s = squeeze(g_s(:,2,:));
    Parameters2.N_y = squeeze(N_y(:,2,:));
    Parameters2.N_o = squeeze(N_o(:,2,:));
    Parameter2.n_growth = squeeze(n_growth(:,2,:));
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_o_s(:,2,:));
    Initial_conditions2.relative_exp = squeeze(relative_exp(:,2,:));
    Moments = solve_dynamic_eq_transfer(Parameters2, Initial_conditions2, squeeze(w_s(:,2,:)), neduc);

    income_cf_old = sum(Moments.l_o_s .* Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s) + Moments.ttau_o .* Moments.rho_o_s .* Moments.w_s .* (1-Moments.l_o_s),1);
    employment_cf_old = squeeze(sum(Moments.l_o_s .* Moments.rho_o_s,1));
    wage_cf_old = squeeze(sum(Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s),1));
    emp_comp_old = (employment_cf_old - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(1,:)./income_data_old(1,:);

    income_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s .* Moments.w_s + Moments.ttau_y .* Moments.rho_y_s .* Moments.w_s  .* (1-Moments.l_y_s),1));
    employment_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s,1));
    wage_cf_young = squeeze(sum(Moments.rho_y_s .* Moments.w_s,1));
    emp_comp_young = (employment_cf_young - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(1,:)./income_data_young(1,:);

    AGIR_cf = income_cf_old./income_cf_young

    AGIR_table_output(:,8) = AGIR_cf;
    AGIR_growth_table_output(:,8) = AGIR_cf - AGIR_data(1,:);
    AGIR_emp_growth_table_output(:,8) = emp_comp_old - emp_comp_young;
    AGIR_wage_growth_table_output(:,8) = wage_comp_old - wage_comp_young;

AGIR_table_output = array2table(AGIR_table_output,...
    'VariableNames',{'2004','2018','CF - A','CF - g', 'CF - \tau',  'CF - ageing', 'CF - old educ', 'CF - all'},...
    'RowNames',{'Poor' 'Rich'});
AGIR_growth_table_output = array2table(AGIR_growth_table_output,...
    'VariableNames',{'2004','2018','CF - A','CF - g', 'CF - \tau',  'CF - ageing', 'CF - old educ', 'CF - all'},...
    'RowNames',{'Poor' 'Rich'});
AGIR_emp_growth_table_output = array2table(AGIR_emp_growth_table_output,...
    'VariableNames',{'2004','2018','CF - A','CF - g', 'CF - \tau',  'CF - ageing', 'CF - old educ', 'CF - all'},...
    'RowNames',{'Poor' 'Rich'});
AGIR_wage_growth_table_output = array2table(AGIR_wage_growth_table_output,...
    'VariableNames',{'2004','2018','CF - A','CF - g', 'CF - \tau',  'CF - ageing', 'CF - old educ', 'CF - all'},...
    'RowNames',{'Poor' 'Rich'});


display(AGIR_table_output)
display(AGIR_growth_table_output)
display(AGIR_emp_growth_table_output)
display(AGIR_wage_growth_table_output)

%% PLOT

AGIR_table_output_array = table2array(AGIR_table_output);
AGIR_table_output_array = AGIR_table_output_array(:,[2 3 4 5 6 7 8]);
AGIR_growth_table_output_array = table2array(AGIR_growth_table_output);
AGIR_growth_table_output_array = AGIR_growth_table_output_array(:,[2 3 4 5 6 7 8]);
AGIR_emp_growth_table_output_array = table2array(AGIR_emp_growth_table_output);
AGIR_emp_growth_table_output_array = AGIR_emp_growth_table_output_array(:,[2 3 4 5 6 7 8]);
AGIR_wage_growth_table_output_array = table2array(AGIR_wage_growth_table_output);
AGIR_wage_growth_table_output_array = AGIR_wage_growth_table_output_array(:,[2 3 4 5 6 7 8]);
label_CF ={'Data','Only TFP','Only ret. to age', 'Only transfer', 'Only Ageing', 'Only old educ.', 'All'}';

% All growth
figure2 = figure('PaperUnits','inches','PaperType','<custom>',...
        'PaperSize',[20 20],...
        'Color',[1 1 1]);
    set(figure2,'Units','centimeters','OuterPosition',[0,0,15,7],'Resize','off')
    axes1 = axes('Parent',figure2);
    b = bar(AGIR_growth_table_output_array(2,:)*100);
    colors = lines(7); % Generate 8 distinct colors
    for i = 1:length(AGIR_growth_table_output_array)
        b.FaceColor = 'flat';
        b.CData(i, :) = colors(i, :);
    end
    xticks(1:7); % Set x-ticks to align with bars
    xticklabels(label_CF); % Assign custom labels
    %xlabel('Categories'); % X-axis label
    ylabel('AGIR change'); % Y-axis label
    ylim([-15,30]);
    grid on;
    box on;
    set(gca,'FontSize',8)

saveas(figure2,'../../Output/Figures/model_cf_growth_trf.pdf')
system('pdfcrop ../../Output/Figures/model_cf_growth_trf.pdf ../../Output/Figures/model_cf_growth_trf.pdf');

%EMP GROWTH
figure3 = figure('PaperUnits','inches','PaperType','<custom>',...
        'PaperSize',[20 20],...
        'Color',[1 1 1]);
    set(figure3,'Units','centimeters','OuterPosition',[0,0,15,7],'Resize','off')
    axes1 = axes('Parent',figure3);
b = bar(AGIR_emp_growth_table_output_array(2,:)*100);
    colors = lines(7); % Generate 8 distinct colors
    for i = 1:length(AGIR_growth_table_output_array)
        b.FaceColor = 'flat';
        b.CData(i, :) = colors(i, :);
    end
    xticks(1:7); % Set x-ticks to align with bars
    xticklabels(label_CF); % Assign custom labels
    %xlabel('Categories'); % X-axis label
    ylabel('Employment margin - growth'); % Y-axis label
    ylim([-15,30]);
    grid on;
    box on;
    set(gca,'FontSize',8)

saveas(figure3,'../../Output/Figures/model_cf_employment_growth_trf.pdf')
system('pdfcrop ../../Output/Figures/model_cf_employment_growth_trf.pdf ../../Output/Figures/model_cf_employment_growth_trf.pdf');

figure4 = figure('PaperUnits','inches','PaperType','<custom>',...
        'PaperSize',[20 20],...
        'Color',[1 1 1]);
    set(figure4,'Units','centimeters','OuterPosition',[0,0,15,7],'Resize','off')
    axes1 = axes('Parent',figure4);
b = bar(AGIR_wage_growth_table_output_array(2,:)*100);
    colors = lines(7); % Generate 8 distinct colors
    for i = 1:length(AGIR_growth_table_output_array)
        b.FaceColor = 'flat';
        b.CData(i, :) = colors(i, :);
    end
    xticks(1:7); % Set x-ticks to align with bars
    xticklabels(label_CF); % Assign custom labels
    %xlabel('Categories'); % X-axis label
    ylabel('Wage margin - growth'); % Y-axis label
    ylim([-15,30]);
    grid on;
    box on;
    set(gca,'FontSize',8)

saveas(figure4,'../../Output/Figures/model_cf_wage_growth_trf.pdf')
system('pdfcrop ../../Output/Figures/model_cf_wage_growth_trf.pdf ../../Output/Figures/model_cf_wage_growth_trf.pdf');

%% PLOT POOR COUNTRIES

% All growth
figure5 = figure('PaperUnits','inches','PaperType','<custom>',...
        'PaperSize',[20 20],...
        'Color',[1 1 1]);
    set(figure5,'Units','centimeters','OuterPosition',[0,0,15,7],'Resize','off')
    axes1 = axes('Parent',figure2);
    bb = bar(AGIR_growth_table_output_array(1,:)*100);
    colors = lines(7); % Generate 8 distinct colors
    for i = 1:length(AGIR_growth_table_output_array)
        bb.FaceColor = 'flat';
        bb.CData(i, :) = colors(i, :);
    end
    xticks(1:6); % Set x-ticks to align with bars
    xticklabels(label_CF); % Assign custom labels
    %xlabel('Categories'); % X-axis label
    ylabel('AGIR GRD'); % Y-axis label
    ylim([-15,30]);
    grid on;
    box on;
    set(gca,'FontSize',8)

saveas(figure5,'../../Output/Figures/model_cf_growth_poor_trf.pdf')
system('pdfcrop ../../Output/Figures/model_cf_growth_poor_trf.pdf ../../Output/Figures/model_cf_growth_poor_trf.pdf');

%EMP GROWTH
figure6 = figure('PaperUnits','inches','PaperType','<custom>',...
        'PaperSize',[20 20],...
        'Color',[1 1 1]);
    set(figure6,'Units','centimeters','OuterPosition',[0,0,15,7],'Resize','off')
    axes1 = axes('Parent',figure3);
bb = bar(AGIR_emp_growth_table_output_array(1,:)*100);
colors = lines(7); % Generate 8 distinct colors
for i = 1:length(AGIR_emp_growth_table_output_array)
    bb.FaceColor = 'flat';
    bb.CData(i, :) = colors(i, :);
end
% Customize x-axis labels
xticks(1:6); % Set x-ticks to align with bars
xticklabels(label_CF); % Assign custom labels
%xlabel('Categories'); % X-axis label
ylabel('Employment margin - growth'); % Y-axis label
ylim([-15,30]);
grid on;
box on;
set(gca,'FontSize',8)

saveas(figure6,'../../Output/Figures/model_cf_employment_growth_poor_trf.pdf')
system('pdfcrop ../../Output/Figures/model_cf_employment_growth_poor_trf.pdf ../../Output/Figures/model_cf_employment_growth_poor_trf.pdf');

figure7 = figure('PaperUnits','inches','PaperType','<custom>',...
        'PaperSize',[20 20],...
        'Color',[1 1 1]);
    set(figure7,'Units','centimeters','OuterPosition',[0,0,15,7],'Resize','off')
    axes1 = axes('Parent',figure4);
bb = bar(AGIR_wage_growth_table_output_array(1,:)*100);
colors = lines(7); % Generate 8 distinct colors
for i = 1:length(AGIR_wage_growth_table_output_array)
    bb.FaceColor = 'flat';
    bb.CData(i, :) = colors(i, :);
end
% Customize x-axis labels
xticks(1:6); % Set x-ticks to align with bars
xticklabels(label_CF); % Assign custom labels
%xlabel('Categories'); % X-axis label
ylabel('Wage margin - growth'); % Y-axis label
ylim([-15,30]);
grid on;
box on;
set(gca,'FontSize',8)

saveas(figure7,'../../Output/Figures/model_cf_wage_growth_poor_trf.pdf')
system('pdfcrop ../../Output/Figures/model_cf_wage_growth_poor_trf.pdf ../../Output/Figures/model_cf_wage_growth_poor_trf.pdf');


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% DECOMPOSE AGIR LEVEL

% calculate data's AGIR
income_data_old = squeeze(sum(l_o_s .* rho_o_s .* w_s .* (1+g_s) + transfer_o.*rho_o_s .* w_L ,1));
employment_data_old = squeeze(sum(l_o_s .* rho_o_s,1));
wage_data_old = squeeze(sum(rho_o_s .* w_s .* (1+g_s),1));
emp_comp_old = (employment_data_old(2,:) - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
wage_comp_old = (wage_data_old(2,:) - wage_data_old(1,:)).*employment_data_old(1,:)./income_data_old(1,:);

income_data_young = squeeze(sum(l_y_s .* rho_y_s .* w_s + transfer_y.*rho_y_s .* w_L ,1));
employment_data_young = squeeze(sum(l_y_s .* rho_y_s,1));
wage_data_young = squeeze(sum(rho_y_s .* w_s,1));
emp_comp_young = (employment_data_young(2,:) - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
wage_comp_young = (wage_data_young(2,:) - wage_data_young(1,:)).*employment_data_young(1,:)./income_data_young(1,:);

AGIR_data = income_data_old./income_data_young;

% NEUTRAL COUNTERFACTUAL
    Parameters2 = Parameters;
    Parameters2.g_s = zeros(neduc,ncountries);
    Parameters2.tau_y = squeeze(tau_y(:,1,:));
    Parameters2.tau_o = squeeze(tau_y(:,1,:).*(1+Parameters2.g_s(:,1,:)));
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_o_s(:,1,:));
    Initial_conditions2.relative_exp = squeeze(relative_exp(:,1,:));
    Moments = solve_dynamic_eq_transfer(Parameters2, Initial_conditions2, squeeze(w_s(:,2,:)), neduc,1);

    income_cf_old = sum(Moments.l_o_s .* Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s) + Moments.ttau_o .* Moments.rho_o_s .* Moments.w_s .* (1-Moments.l_o_s),1);
    employment_cf_old = squeeze(sum(Moments.l_o_s .* Moments.rho_o_s,1));
    wage_cf_old = squeeze(sum(Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s),1));
    emp_comp_old = (employment_cf_old - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(1,:)./income_data_old(1,:);

    income_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s .* Moments.w_s + Moments.ttau_y .* Moments.rho_y_s .* Moments.w_s  .* (1-Moments.l_y_s),1));
    employment_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s,1));
    wage_cf_young = squeeze(sum(Moments.rho_y_s .* Moments.w_s,1));
    emp_comp_young = (employment_cf_young - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(1,:)./income_data_young(1,:);

    AGIR_neutral_2004 = income_cf_old./income_cf_young;

    Parameters2 = Parameters_origin;
    Parameters2.g_s = zeros(neduc,ncountries);
    Parameters2.tau_y = squeeze(tau_y(:,2,:));
    Parameters2.tau_o = squeeze(tau_y(:,2,:).*(1+Parameters2.g_s(:,1,:)));
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_o_s(:,1,:));
    Initial_conditions2.relative_exp = squeeze(relative_exp(:,2,:));
    Moments = solve_dynamic_eq_transfer(Parameters2, Initial_conditions2, squeeze(w_s(:,2,:)), neduc,1);

    income_cf_old = sum(Moments.l_o_s .* Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s) + Moments.ttau_o .* Moments.rho_o_s .* Moments.w_s .* (1-Moments.l_o_s),1);
    employment_cf_old = squeeze(sum(Moments.l_o_s .* Moments.rho_o_s,1));
    wage_cf_old = squeeze(sum(Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s),1));
    emp_comp_old = (employment_cf_old - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(1,:)./income_data_old(1,:);

    income_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s .* Moments.w_s + Moments.ttau_y .* Moments.rho_y_s .* Moments.w_s  .* (1-Moments.l_y_s),1));
    employment_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s,1));
    wage_cf_young = squeeze(sum(Moments.rho_y_s .* Moments.w_s,1));
    emp_comp_young = (employment_cf_young - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(1,:)./income_data_young(1,:);

    AGIR_neutral_2018 = income_cf_old./income_cf_young;

% EDUCATION COUNTERFACTUAL
    Parameters2 = Parameters;
    Parameters2.g_s = zeros(neduc,ncountries);
    Parameters2.tau_y = squeeze(tau_y(:,1,:));
    Parameters2.tau_o = squeeze(tau_y(:,1,:).*(1+Parameters2.g_s(:,1,:)));
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_o_s(:,1,:));
    Initial_conditions2.relative_exp = squeeze(relative_exp(:,1,:));
    Moments = solve_dynamic_eq_transfer(Parameters2, Initial_conditions2, squeeze(w_s(:,2,:)), neduc);

    income_cf_old = sum(Moments.l_o_s .* Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s) + Moments.ttau_o .* Moments.rho_o_s .* Moments.w_s .* (1-Moments.l_o_s),1);
    employment_cf_old = squeeze(sum(Moments.l_o_s .* Moments.rho_o_s,1));
    wage_cf_old = squeeze(sum(Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s),1));
    emp_comp_old = (employment_cf_old - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(1,:)./income_data_old(1,:);

    income_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s .* Moments.w_s + Moments.ttau_y .* Moments.rho_y_s .* Moments.w_s  .* (1-Moments.l_y_s),1));
    employment_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s,1));
    wage_cf_young = squeeze(sum(Moments.rho_y_s .* Moments.w_s,1));
    emp_comp_young = (employment_cf_young - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(1,:)./income_data_young(1,:);

    AGIR_educ_2004 = income_cf_old./income_cf_young - AGIR_neutral_2004;

    Parameters2 = Parameters_origin;
    Parameters2.g_s = zeros(neduc,ncountries);
    Parameters2.tau_y = squeeze(tau_y(:,2,:));
    Parameters2.tau_o = squeeze(tau_y(:,2,:).*(1+Parameters2.g_s(:,1,:)));
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_o_s(:,2,:));
    Initial_conditions2.relative_exp = squeeze(relative_exp(:,2,:));
    Moments = solve_dynamic_eq_transfer(Parameters2, Initial_conditions2, squeeze(w_s(:,2,:)), neduc);

    income_cf_old = sum(Moments.l_o_s .* Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s) + Moments.ttau_o .* Moments.rho_o_s .* Moments.w_s .* (1-Moments.l_o_s),1);
    employment_cf_old = squeeze(sum(Moments.l_o_s .* Moments.rho_o_s,1));
    wage_cf_old = squeeze(sum(Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s),1));
    emp_comp_old = (employment_cf_old - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(1,:)./income_data_old(1,:);

    income_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s .* Moments.w_s + Moments.ttau_y .* Moments.rho_y_s .* Moments.w_s  .* (1-Moments.l_y_s),1));
    employment_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s,1));
    wage_cf_young = squeeze(sum(Moments.rho_y_s .* Moments.w_s,1));
    emp_comp_young = (employment_cf_young - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(1,:)./income_data_young(1,:);

    AGIR_educ_2018 = income_cf_old./income_cf_young - AGIR_neutral_2018;

% RETURN TO AGE COUNTERFACTUAL
    Parameters2 = Parameters;
    %Parameters2.g_s = zeros(neduc,ncountries);
    Parameters2.tau_y = squeeze(tau_y(:,1,:));
    Parameters2.tau_o = squeeze(tau_y(:,1,:).*(1+Parameters2.g_s(:,1,:)));
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_o_s(:,1,:));
    Initial_conditions2.relative_exp = squeeze(relative_exp(:,1,:));
    Moments = solve_dynamic_eq_transfer(Parameters2, Initial_conditions2, squeeze(w_s(:,2,:)), neduc,1);

    income_cf_old = sum(Moments.l_o_s .* Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s) + Moments.ttau_o .* Moments.rho_o_s .* Moments.w_s .* (1-Moments.l_o_s),1);
    employment_cf_old = squeeze(sum(Moments.l_o_s .* Moments.rho_o_s,1));
    wage_cf_old = squeeze(sum(Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s),1));
    emp_comp_old = (employment_cf_old - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(1,:)./income_data_old(1,:);

    income_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s .* Moments.w_s + Moments.ttau_y .* Moments.rho_y_s .* Moments.w_s  .* (1-Moments.l_y_s),1));
    employment_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s,1));
    wage_cf_young = squeeze(sum(Moments.rho_y_s .* Moments.w_s,1));
    emp_comp_young = (employment_cf_young - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(1,:)./income_data_young(1,:);

    AGIR_g_2004 = income_cf_old./income_cf_young - AGIR_neutral_2004;

    Parameters2 = Parameters_origin;
    %Parameters2.g_s = zeros(neduc,ncountries);
    Parameters2.tau_y = squeeze(tau_y(:,2,:));
    Parameters2.tau_o = squeeze(tau_y(:,2,:).*(1+Parameters2.g_s(:,1,:)));
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_o_s(:,2,:));
    Initial_conditions2.relative_exp = squeeze(relative_exp(:,2,:));
    Moments = solve_dynamic_eq_transfer(Parameters2, Initial_conditions2, squeeze(w_s(:,2,:)), neduc,1);

    income_cf_old = sum(Moments.l_o_s .* Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s) + Moments.ttau_o .* Moments.rho_o_s .* Moments.w_s .* (1-Moments.l_o_s),1);
    employment_cf_old = squeeze(sum(Moments.l_o_s .* Moments.rho_o_s,1));
    wage_cf_old = squeeze(sum(Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s),1));
    emp_comp_old = (employment_cf_old - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(1,:)./income_data_old(1,:);

    income_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s .* Moments.w_s + Moments.ttau_y .* Moments.rho_y_s .* Moments.w_s  .* (1-Moments.l_y_s),1));
    employment_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s,1));
    wage_cf_young = squeeze(sum(Moments.rho_y_s .* Moments.w_s,1));
    emp_comp_young = (employment_cf_young - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(1,:)./income_data_young(1,:);

    AGIR_g_2018 = income_cf_old./income_cf_young - AGIR_neutral_2018;

% TRANSFER COUNTERFACTUAL
    Parameters2 = Parameters;
    Parameters2.g_s = zeros(neduc,ncountries);
    Parameters2.tau_y = squeeze(tau_y(:,1,:));
    Parameters2.tau_o = squeeze(tau_o(:,1,:)./(1+g_s(:,1,:)));
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_o_s(:,1,:));
    Initial_conditions2.relative_exp = squeeze(relative_exp(:,1,:));
    Moments = solve_dynamic_eq_transfer(Parameters2, Initial_conditions2, squeeze(w_s(:,2,:)), neduc,1);

    income_cf_old = sum(Moments.l_o_s .* Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s) + Moments.ttau_o .* Moments.rho_o_s .* Moments.w_s .* (1-Moments.l_o_s),1);
    employment_cf_old = squeeze(sum(Moments.l_o_s .* Moments.rho_o_s,1));
    wage_cf_old = squeeze(sum(Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s),1));
    emp_comp_old = (employment_cf_old - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(1,:)./income_data_old(1,:);

    income_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s .* Moments.w_s + Moments.ttau_y .* Moments.rho_y_s .* Moments.w_s  .* (1-Moments.l_y_s),1));
    employment_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s,1));
    wage_cf_young = squeeze(sum(Moments.rho_y_s .* Moments.w_s,1));
    emp_comp_young = (employment_cf_young - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(1,:)./income_data_young(1,:);

    AGIR_trf_2004 = income_cf_old./income_cf_young - AGIR_neutral_2004;

    Parameters2 = Parameters_origin;
    Parameters2.g_s = zeros(neduc,ncountries);
    Parameters2.tau_y = squeeze(tau_y(:,2,:));
    Parameters2.tau_o = squeeze(tau_y(:,2,:)./(1+g_s(:,2,:)));
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_o_s(:,2,:));
    Initial_conditions2.relative_exp = squeeze(relative_exp(:,2,:));
    Moments = solve_dynamic_eq_transfer(Parameters2, Initial_conditions2, squeeze(w_s(:,2,:)), neduc,1);

    income_cf_old = sum(Moments.l_o_s .* Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s) + Moments.ttau_o .* Moments.rho_o_s .* Moments.w_s .* (1-Moments.l_o_s),1);
    employment_cf_old = squeeze(sum(Moments.l_o_s .* Moments.rho_o_s,1));
    wage_cf_old = squeeze(sum(Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s),1));
    emp_comp_old = (employment_cf_old - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(1,:)./income_data_old(1,:);

    income_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s .* Moments.w_s + Moments.ttau_y .* Moments.rho_y_s .* Moments.w_s  .* (1-Moments.l_y_s),1));
    employment_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s,1));
    wage_cf_young = squeeze(sum(Moments.rho_y_s .* Moments.w_s,1));
    emp_comp_young = (employment_cf_young - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(1,:)./income_data_young(1,:);

    AGIR_trf_2018 = income_cf_old./income_cf_young - AGIR_neutral_2018;

% TOTAL COUNTERFACTUAL
    Parameters2 = Parameters;
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_o_s(:,1,:));
    Initial_conditions2.relative_exp = squeeze(relative_exp(:,1,:));
    Moments = solve_dynamic_eq_transfer(Parameters2, Initial_conditions2, squeeze(w_s(:,2,:)), neduc);

    income_cf_old = sum(Moments.l_o_s .* Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s) + Moments.ttau_o .* Moments.rho_o_s .* Moments.w_s .* (1-Moments.l_o_s),1);
    employment_cf_old = squeeze(sum(Moments.l_o_s .* Moments.rho_o_s,1));
    wage_cf_old = squeeze(sum(Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s),1));
    emp_comp_old = (employment_cf_old - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(1,:)./income_data_old(1,:);

    income_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s .* Moments.w_s + Moments.ttau_y .* Moments.rho_y_s .* Moments.w_s  .* (1-Moments.l_y_s),1));
    employment_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s,1));
    wage_cf_young = squeeze(sum(Moments.rho_y_s .* Moments.w_s,1));
    emp_comp_young = (employment_cf_young - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(1,:)./income_data_young(1,:);

    AGIR_tot_2004 = income_cf_old./income_cf_young - AGIR_neutral_2004;

    Parameters2 = Parameters_origin;
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_o_s(:,2,:));
    Initial_conditions2.relative_exp = squeeze(relative_exp(:,2,:));
    Moments = solve_dynamic_eq_transfer(Parameters2, Initial_conditions2, squeeze(w_s(:,2,:)), neduc);

    income_cf_old = sum(Moments.l_o_s .* Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s) + Moments.ttau_o .* Moments.rho_o_s .* Moments.w_s .* (1-Moments.l_o_s),1);
    employment_cf_old = squeeze(sum(Moments.l_o_s .* Moments.rho_o_s,1));
    wage_cf_old = squeeze(sum(Moments.rho_o_s .* Moments.w_s .* (1+Parameters2.g_s),1));
    emp_comp_old = (employment_cf_old - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(1,:)./income_data_old(1,:);

    income_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s .* Moments.w_s + Moments.ttau_y .* Moments.rho_y_s .* Moments.w_s  .* (1-Moments.l_y_s),1));
    employment_cf_young = squeeze(sum(Moments.l_y_s .* Moments.rho_y_s,1));
    wage_cf_young = squeeze(sum(Moments.rho_y_s .* Moments.w_s,1));
    emp_comp_young = (employment_cf_young - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(1,:)./income_data_young(1,:);

    AGIR_tot_2018 = income_cf_old./income_cf_young - AGIR_neutral_2018;

fid = fopen( '../../Output/Tables/AGIR_decomp_model.tex', 'wt' );
fprintf( fid, '\\begin{tabular}{lcccc}\n');
fprintf(fid, '\\toprule\n');
fprintf(fid, '  & \\multicolumn{2}{c}{Poor} & \\multicolumn{2}{c}{Rich}  \\\\ \n');
fprintf(fid, ' & 2004 & 2018 & 2004 & 2018 \\\\ \n');
fprintf(fid, '\\midrule\n');
fprintf(fid, ' Neutral AGIR & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round([AGIR_neutral_2004(1) AGIR_neutral_2018(1) AGIR_neutral_2004(2) AGIR_neutral_2018(2) ],3,"decimals") );
fprintf(fid, '\\midrule\n');
fprintf(fid, ' Education gap effect & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round([AGIR_educ_2004(1) AGIR_educ_2018(1) AGIR_educ_2004(2) AGIR_educ_2018(2) ],3,"decimals") );
fprintf(fid, ' Return to age effect & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round([AGIR_g_2004(1) AGIR_g_2018(1) AGIR_g_2004(2) AGIR_g_2018(2) ],3,"decimals") );
fprintf(fid, ' Transfer gap effect & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round([AGIR_trf_2004(1) AGIR_trf_2018(1) AGIR_trf_2004(2) AGIR_trf_2018(2) ],3,"decimals") );
fprintf(fid, '\\midrule\n');
fprintf(fid, ' Total & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round([AGIR_tot_2004(1) AGIR_tot_2018(1) AGIR_tot_2004(2) AGIR_tot_2018(2) ],3,"decimals") );
fprintf(fid, '\\bottomrule\n');
fprintf(fid, '\\end{tabular}');
fclose(fid);