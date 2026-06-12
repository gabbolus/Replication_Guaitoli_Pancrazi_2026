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
Nage = 5;


moments = readtable("../../Output/Temp/model_moments_full.csv");


% create vectors that contain the moments
w_s_w_L = zeros(neduc, Nt, ncountries);
g_s = zeros(neduc, Nage, Nt, ncountries);
l_s = zeros(neduc, Nage, Nt, ncountries);
rho_s = zeros(neduc, Nage, Nt, ncountries);
transfer = zeros(neduc, Nage, Nt, ncountries); 
N = zeros(Nage, Nt, ncountries);
w_L = zeros(Nt, ncountries);


% fill the vectors
    w_s_w_L(:,:,1) = moments{1:2,3:5}';
    w_s_w_L(:,:,2) = moments{3:4,3:5}';


    % load return to experience
    for x = 0:(neduc-1)
        for y = 1:Nage
            varName = sprintf('g_%d_%d', x, y+1);
            if ismember(varName, moments.Properties.VariableNames)
                col = moments.(varName);
                g_s(x+1,y,:,1) = col(1:Nt);
                g_s(x+1,y,:,2) = col((Nt+1):end);
            else
                % optional: handle missing variable
                fprintf('Variable %s not found\n', varName);
            end
        end
    end


    % load employment
    for x = 0:(neduc-1)
        for y = 1:Nage
            varName = sprintf('e%d%d', x, y+1);
            if ismember(varName, moments.Properties.VariableNames)
                col = moments.(varName);
                l_s(x+1,y,:,1) = col(1:Nt);
                l_s(x+1,y,:,2) = col((Nt+1):end);
            else
                % optional: handle missing variable
                fprintf('Variable %s not found\n', varName);
            end
        end
    end


    % load education
    for x = 0:(neduc-1)
        for y = 1:Nage
            varName = sprintf('rho_%d_%d', x, y+1);
            if ismember(varName, moments.Properties.VariableNames)
                col = moments.(varName);
                rho_s(x+1,y,:,1) = col(1:Nt);
                rho_s(x+1,y,:,2) = col((Nt+1):end);
            else
                % optional: handle missing variable
                fprintf('Variable %s not found\n', varName);
            end
        end
    end


    % load transfers
    for x = 0:(neduc-1)
        for y = 1:Nage
            varName = sprintf('transfer_%d_%d', x, y+1);
            if ismember(varName, moments.Properties.VariableNames)
                col = moments.(varName);
                transfer(x+1,y,:,1) = col(1:Nt);
                transfer(x+1,y,:,2) = col((Nt+1):end);
            else
                % optional: handle missing variable
                fprintf('Variable %s not found\n', varName);
            end
        end
    end


    % load weights
    for y = 1:Nage
        varName = sprintf('N_%d', y+1);
        if ismember(varName, moments.Properties.VariableNames)
            col = moments.(varName);
            N(y,:,1) = col(1:Nt);
            N(y,:,2) = col((Nt+1):end);
        else
            % optional: handle missing variable
            fprintf('Variable %s not found\n', varName);
        end
    end


    w_L(:,1) = moments{1:Nt,'w_base'};
    w_L(:,2) = moments{(Nt+1):end,'w_base'};


%% derived quantities from data moments


% conform the population vector to the education dimension
N = permute(repmat(N,1,1,1,neduc), [4 1 2 3]);


% calculate total labour supply from each skill
L_s = repmat(sum((1+g_s) .* l_s .* N .* rho_s,2),1,Nage,1,1);


% labour supply in the least productive education level
L_L = repmat(L_s(3,:,:,:),neduc,1,1,1);


% population growth
n_growth = repmat(N(:,1,:,:),1,Nage,1,1)./N - 1;


rho_growth = repmat(rho_s(:,1,:,:),1,Nage,1,1)./rho_s-1;
rho_growth_L = repmat(rho_growth(3,:,:,:), neduc,1,1);


% conform the wage matrix
w_s_w_L = permute(repmat(w_s_w_L,1,1,1,Nage), [1 4 2 3]);


% transfers cannot be larger than wages
idx = transfer > g_s + 1;
transfer(idx) = g_s(idx) + 1 - 0.02;
%% estimate parameters


% find A_s/A_L
logA_s_L = theta/(theta-1)*( log(w_s_w_L) + 1/theta * log(L_s./L_L) );


% find A_L from the firm's problem + market clearing condition
w_L = log(permute(repmat(w_L,1,1,neduc,Nage), [3 4 1 2]));
logA_L = (1-1/theta).*w_L + 1/theta.*(1-1/theta).*log(L_L) - 1/theta.*log(repmat(sum(exp(logA_s_L).*(L_s).^(1-1/theta),1),neduc,1,1,1));


% Find alpha/kappa from the labour supply equation
alpha_kappa = -log(1+g_s-transfer) - log(w_s_w_L) - w_L - log(1+b) + b*log(l_s);


% Derive the actual parameters from the log ratios
A_s = exp(logA_s_L + logA_L);
w_s = w_s_w_L.*exp(w_L);
alpha_kappa = exp(alpha_kappa);


% find kappa by matching the education shares
% recall that kappa_L = 1
% hence, we know that alpha_L = alpha_L/kappa_L
alpha_L = repmat(alpha_kappa(3,:,:,:),neduc,1,1,1);
A_L = repmat(A_s(3,:,:,:),neduc,1,1,1);


%ratio of rho wrt the reference-skill rho
rho_ratio = reshape(rho_s(:,1,:,:)./repmat(rho_s(3,1,:,:),neduc,1,1,1),neduc,Nt, ncountries);


alpha_Ltp1 = repmat(alpha_L(:,:,2,:),1,1,Nt,1);
alpha_stp1 = repmat(alpha_kappa(:,:,2,:),1,1,Nt,1);




dw_s = w_s(:,:,2,:)./w_s(:,:,1,:) -1;
dw_s = repmat(dw_s,1,1,Nt,1);
dw_s(:,:,2,:) = 0;


dw_L = repmat(dw_s(3,:,:,:),neduc,1,1,1);
dw_L(:,:,2,:) = 0;


g_s_tp1 = repmat(g_s(:,:,2,:),1,1,Nt,1);
g_L_tp1 = repmat(g_s_tp1(3,:,:,:),neduc,1,1,1);
g_L = repmat(g_s(3,:,:,:),neduc,1,1);
w_L = repmat(w_s(3,:,:,:),neduc,1,1);


w_s_w_L1 = w_s./w_L;


wage_growth = repmat(w_s(:,:,2,:)./w_s(:,:,1,:),1,1,Nt,1) -1;
wage_growth_L = repmat(wage_growth(3,:,:,:),neduc,1,1,1);


ttau_L = repmat(transfer(3,:,:,:),neduc,1,1,1);
ttau_tp1 = repmat(transfer(:,:,2,:),1,1,Nt,1);
ttau_L_tp1 = repmat(ttau_tp1(3,:,:,:),neduc,1,1,1);


% We find kappa from Equation 19, exploiting the fact that 
% Omega = [k(s)/k(s')]^(1/b) * [sum_a (alpha_s/k(s))^(1/b) * ((1+dw)(1+g-ttau))^(1+1/b) + sum_a (1+dw) ttau/w_s ]/[ ...]
% by collecting k(s)/k(s'), we can derive the expression
% [k(s)/k(s')] = [w_s/w_s']^(1+1/b) Omega_prime
% notice that present-day observed values only pin down the ratio
% (k_s/k_s')^(-1) Omega_prime.
% Hence, identification requires to make an assumption about the value of
% Omega_prime.
% we assume that the alpha/k(s) predicted by the young in 2004-2006 are the
% ones of 2016-2018
% this is a proxy for age 1 (exactly observed in 2004), age 2 (2014-2016),
% while also capturing some of the variation for age 3 (2024-2026) and age
% 4 (2034-2036).


Omega_prime =  (sum((alpha_stp1).^(1/b) .* ( (1+dw_s).*(1+g_s_tp1-ttau_tp1) ).^(1+1/b),2) + sum( (1+dw_s).*ttau_tp1./(w_s).^(1/b),2)) ./ ...
        (sum((alpha_Ltp1).^(1/b) .* ( (1+dw_L).*(1+g_L_tp1-ttau_L_tp1) ).^(1+1/b),2) + sum( (1+dw_L).*ttau_L_tp1./(w_L).^(1/b),2));


% since kappa is fixed over time and we calculate it at the first age, 
% we can restrict our attention to the (:,1,1,:) dimension


kappa_s = reshape((w_s(:,1,1,:)./w_L(:,1,1,:)).^(1+1/b) .* Omega_prime(:,1,1,:),[neduc ncountries]);


% make a conformable kappa_s array
kappa_s = permute(repmat(kappa_s,1,1,Nage, Nt), [1 3 4 2]);


% now that we have kappa, we can recover the alphas
alpha_s = alpha_kappa.*kappa_s;
alpha_L = repmat(alpha_s(3,:,:,:),neduc,1,1,1);


% recover the Omega of the tp1 period, exploiting the fact that we know tp1
% kappa and wages.
% notice that the Nage dimension is useless, since Omega refers to the
% expectation of the young. We keep it for array conformity.
Omega = (kappa_s ./ w_s .* w_L).^(1+1/b);


% good news: the expectation term is fairly stable for rich countries,
% meaning that the assumption that future parameters are the same as the
% 2018 ones appears to be a good one, since 2018 young had a very similar
% expectation term.
% we cannot make the same evaluation for poorer countries. The fact that
% the expectations appear to be different in the two periods suggests that
% the parameter path has changed, but not that the initial assumption was
% bad.


% check that the rho-kappa-omega identity is satisfied
rho_test = squeeze((kappa_s(:,1,:,:)).^(-theta) .* (A_s(:,1,:,:)./A_L(:,1,:,:)).^(theta-1) .* (Omega(:,1,:,:).^((1+b*theta)/(1+b)) )) ...
                    ./ squeeze( ...
                    (  sum((1+g_s).*(1+g_s-transfer).^(1/b) .* (alpha_s).^(1/b) ./ (1+rho_growth) ./ (1+n_growth),2) ) ./ ...
                    ( sum((1+g_L).*(1+g_L-ttau_L).^(1/b) .* (alpha_L).^(1/b) ./ (1+rho_growth_L) ./ (1+n_growth),2)) ...
                    );
rho_test = rho_test ./repmat(sum(rho_test,1),neduc,1,1);


max(abs(rho_test - squeeze(rho_s(:,1,:,:))),[],"all")
%% save parameters
% Put the parameters in the same common object
Parameters.alpha_s = squeeze(alpha_s(:,:,2,:));
Parameters.g_s = squeeze(g_s(:,:,2,:));
Parameters.A_s = squeeze(A_s(:,1,2,:));
Parameters.kappa_s = squeeze(kappa_s(:,1,2,:));
Parameters.b = b;
Parameters.N = squeeze(N(1,:,2,:));
Parameters.n_growth = squeeze(n_growth(1,:,2,:));
Parameters.theta = theta;
Parameters.beta=1;


Initial_conditions.rho = squeeze(rho_s(:,:,2,:));
Initial_conditions.relative_exp = squeeze(Omega(:,1,2,:));
 
% transfer = repmat(sum(transfer .* w_s .* rho_s,1), neduc,1,1,1);


% make a table with the parameters
param_table = zeros(1,10);
param_table(1:3,:) = [squeeze(alpha_s(:,:,1,1)) squeeze(alpha_s(:,:,1,2))];
param_table(4:6,:) = [squeeze(alpha_s(:,:,2,1)) squeeze(alpha_s(:,:,2,2))];
param_table(7:9,:) = [squeeze(g_s(:,:,1,1)) squeeze(g_s(:,:,1,2))];
param_table(10:12,:) = [squeeze(g_s(:,:,2,1)) squeeze(g_s(:,:,2,2))];
param_table(13,:) = [squeeze(n_growth(1,:,1)) squeeze(n_growth(1,:,2))];




fid = fopen( '../../Output/Tables/param_table1.tex', 'wt' );
fprintf( fid, '\\begin{tabular}{llcccccccccc}\n');
fprintf(fid, '\\toprule\n');
fprintf(fid, '\\multicolumn{2}{l}{ } & \\multicolumn{5}{c}{Poor} & \\multicolumn{5}{c}{Rich}  \\\\ \n');
fprintf(fid, ' & Skill & a=1 & a=2 & a=3 & a=4 & a=5 & a=1 & a=2 & a=3 & a=4 & a=5 \\\\ \n');
fprintf(fid, '\\midrule\n');
fprintf(fid, '& High & %0.2f   & %0.2f   & %0.2f   & %0.2f & %0.2f & %0.2f   & %0.2f   & %0.2f   & %0.2f & %0.2f   \\\\ \n', round(param_table(1,:),2,"decimals") );
fprintf(fid, ' $\\alpha_{2004}$ & Mid & %0.2f   & %0.2f   & %0.2f   & %0.2f & %0.2f & %0.2f   & %0.2f   & %0.2f   & %0.2f & %0.2f   \\\\ \n', round(param_table(2,:),2,"decimals") );
fprintf(fid, '& Low & %0.2f   & %0.2f   & %0.2f   & %0.2f & %0.2f & %0.2f   & %0.2f   & %0.2f   & %0.2f & %0.2f   \\\\ \n', round(param_table(3,:),2,"decimals") );
fprintf(fid, '\\midrule\n');
fprintf(fid, '& High & %0.2f   & %0.2f   & %0.2f   & %0.2f & %0.2f & %0.2f   & %0.2f   & %0.2f   & %0.2f & %0.2f   \\\\ \n', round(param_table(4,:),2,"decimals") );
fprintf(fid, ' $\\alpha_{2018}$ & Mid & %0.2f   & %0.2f   & %0.2f   & %0.2f & %0.2f & %0.2f   & %0.2f   & %0.2f   & %0.2f & %0.2f   \\\\ \n', round(param_table(5,:),2,"decimals") );
fprintf(fid, '& Low & %0.2f   & %0.2f   & %0.2f   & %0.2f & %0.2f & %0.2f   & %0.2f   & %0.2f   & %0.2f & %0.2f   \\\\ \n', round(param_table(6,:),2,"decimals") );
fprintf(fid, '\\midrule\n');
fprintf(fid, '& High & %0.2f   & %0.2f   & %0.2f   & %0.2f & %0.2f & %0.2f   & %0.2f   & %0.2f   & %0.2f & %0.2f   \\\\ \n', round(param_table(7,:),2,"decimals") );
fprintf(fid, ' $g_{2004}$ & Mid & %0.2f   & %0.2f   & %0.2f   & %0.2f & %0.2f & %0.2f   & %0.2f   & %0.2f   & %0.2f & %0.2f   \\\\ \n', round(param_table(8,:),2,"decimals") );
fprintf(fid, '& Low & %0.2f   & %0.2f   & %0.2f   & %0.2f & %0.2f & %0.2f   & %0.2f   & %0.2f   & %0.2f & %0.2f   \\\\ \n', round(param_table(9,:),2,"decimals") );
fprintf(fid, '\\midrule\n');
fprintf(fid, '& High & %0.2f   & %0.2f   & %0.2f   & %0.2f & %0.2f & %0.2f   & %0.2f   & %0.2f   & %0.2f & %0.2f   \\\\ \n', round(param_table(10,:),2,"decimals") );
fprintf(fid, ' $g_{2004}$ & Mid & %0.2f   & %0.2f   & %0.2f   & %0.2f & %0.2f & %0.2f   & %0.2f   & %0.2f   & %0.2f & %0.2f   \\\\ \n', round(param_table(11,:),2,"decimals") );
fprintf(fid, '& Low & %0.2f   & %0.2f   & %0.2f   & %0.2f & %0.2f & %0.2f   & %0.2f   & %0.2f   & %0.2f & %0.2f   \\\\ \n', round(param_table(12,:),2,"decimals") );
fprintf(fid, '\\midrule\n');
fprintf(fid, ' $\\Delta n$ & & %0.2f   & %0.2f   & %0.2f   & %0.2f & %0.2f & %0.2f   & %0.2f   & %0.2f   & %0.2f & %0.2f    \\\\ \n', round(param_table(13,:),2,"decimals") );
fprintf(fid, '\\bottomrule\n');
fprintf( fid, '\\end{tabular}');
fclose(fid);


param_table = zeros(1,4);
param_table(1:3,:) = [squeeze(A_s(:,1,:,1)) squeeze(A_s(:,1,:,2))];
param_table(4:6,:) = [squeeze(kappa_s(:,1,:,1)) squeeze(kappa_s(:,1,:,2))];


fid = fopen( '../../Output/Tables/param_table2.tex', 'wt' );
fprintf( fid, '\\begin{tabular}{llcccc}\n');
fprintf(fid, '\\toprule\n');
fprintf(fid, '\\multicolumn{2}{l}{ } & \\multicolumn{2}{c}{Poor} & \\multicolumn{2}{c}{Rich}  \\\\ \n');
fprintf(fid, ' & Skill & 2004 & 2018 & 2004 & 2018 \\\\ \n');
fprintf(fid, '\\midrule\n');
fprintf(fid, '& High & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(1,:),2,"decimals") );
fprintf(fid, ' $A_s$ & Mid & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(2,:),2,"significant") );
fprintf(fid, '& Low & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(3,:),2,"decimals") );
fprintf(fid, '\\midrule\n');
fprintf(fid, '& High & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(4,:),2,"decimals") );
fprintf(fid, ' $\\kappa_s$ & Mid & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(5,:),2,"decimals") );
fprintf(fid, '& Low & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', round(param_table(6,:),2,"decimals") );


fprintf(fid, '\\bottomrule\n');
fprintf( fid, '\\end{tabular}');
fclose(fid);
%% DECOMPOSITION - TURNING ON ONE SHOCK AT A TIME


Parameters_2004.alpha_s = squeeze(alpha_s(:,:,1,:));
Parameters_2004.g_s = squeeze(g_s(:,:,1,:));
Parameters_2004.A_s = squeeze(A_s(:,1,1,:));
Parameters_2004.kappa_s = squeeze(kappa_s(:,1,1,:));
Parameters_2004.b = b;
Parameters_2004.N = squeeze(N(1,:,1,:));
Parameter_2004.n_growth = squeeze(n_growth(1,:,1,:));
Parameters_2004.theta = theta;
Parameters_2004.beta=1;
Parameters_2004.ttau = squeeze(transfer(:,:,1,:));
Parameters_2004.tau = squeeze(transfer(:,:,1,:).*w_s(:,:,1,:));


Initial_conditions_2004.rho = squeeze(rho_s(:,:,1,:));
Initial_conditions_2004.relative_exp = squeeze(Omega(:,1,1,:));


% declare tables
AGIR_table_output = zeros(2,9);
AGIR_growth_table_output = zeros(2,9);
AGIR_emp_growth_table_output = zeros(2,9);
AGIR_wage_growth_table_output = zeros(2,9);
AGIR_transfer_growth_table_output = zeros(2,9);


% calculate data's AGIR
income_data_old = squeeze(sum(rho_s(:,4,:,:) .* l_s(:,4,:,:) .*  w_s(:,4,:,:) .* (1+g_s(:,4,:,:)) ...
                            + rho_s(:,4,:,:) .* (1-l_s(:,4,:,:)) .* w_s(:,4,:,:) .* transfer(:,4,:,:) ,1));
employment_data_old = squeeze(sum(l_s(:,4,:,:) .* rho_s(:,4,:,:),1));
wage_data_old = squeeze(sum(rho_s(:,4,:,:) .* l_s(:,4,:,:) .* w_s(:,4,:,:) .* (1+g_s(:,4,:,:)),1)./sum(rho_s(:,4,:,:) .* l_s(:,4,:,:),1 ));
emp_comp_old = (employment_data_old(2,:) - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
wage_comp_old = (wage_data_old(2,:) - wage_data_old(1,:)).*employment_data_old(2,:)./income_data_old(1,:);
transfer_data_old = squeeze(sum(rho_s(:,4,:,:) .* (1-l_s(:,4,:,:)) .*  w_s(:,4,:,:) .* transfer(:,4,:,:) ,1));
transfer_comp_old = (transfer_data_old(2,:) - transfer_data_old(1,:))./income_data_old(1,:);


income_data_young = squeeze(sum(rho_s(:,1,:,:) .* l_s(:,1,:,:) .* w_s(:,1,:,:) .* (1+g_s(:,1,:,:)) ...
                            + rho_s(:,1,:,:) .* (1-l_s(:,1,:,:)) .* w_s(:,1,:,:) .* transfer(:,1,:,:),1));
employment_data_young = squeeze(sum(l_s(:,1,:,:) .* rho_s(:,1,:,:),1));
wage_data_young = squeeze(sum(rho_s(:,1,:,:) .* l_s(:,1,:,:) .* w_s(:,1,:,:) .* (1+g_s(:,1,:,:)),1)./sum(rho_s(:,1,:,:) .* l_s(:,1,:,:),1 ));
emp_comp_young = (employment_data_young(2,:) - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
wage_comp_young = (wage_data_young(2,:) - wage_data_young(1,:)).*employment_data_young(2,:)./income_data_young(1,:);
transfer_data_young = squeeze(sum(rho_s(:,1,:,:) .* (1-l_s(:,1,:,:)) .*  w_s(:,1,:,:) .* transfer(:,1,:,:) ,1));
transfer_comp_young = (transfer_data_young(2,:) - transfer_data_young(1,:))./income_data_young(1,:);


AGIR_data = income_data_old./income_data_young;


AGIR_table_output(1,1:2) = AGIR_data(:,1);
AGIR_table_output(2,1:2) = AGIR_data(:,2);
AGIR_growth_table_output(:,2) = AGIR_data(2,:) - AGIR_data(1,:);
AGIR_emp_growth_table_output(:,2) = emp_comp_old - emp_comp_young;
AGIR_wage_growth_table_output(:,2) = wage_comp_old - wage_comp_young;
AGIR_transfer_growth_table_output(:,2) = transfer_comp_old - transfer_comp_young;


emp_comp_old - emp_comp_young + wage_comp_old - wage_comp_young + transfer_comp_old - transfer_comp_young


income_data_old./repmat(income_data_old(1,:),2,1) - income_data_young./repmat(income_data_young(1,:),2,1)


%INCOME PROFILE
for j = 1: 5 
    income_profile(j,1:2,:)=squeeze(sum(rho_s(:,1,:,:) .* l_s(:,j,:,:) .*  w_s(:,j,:,:) .* (1+g_s(:,j,:,:)) ...
                            + rho_s(:,1,:,:) .* (1-l_s(:,j,:,:)) .*  w_s(:,j,:,:) .* transfer(:,j,:,:) ,1));
    employment_profile(j,1:2,:) = squeeze(sum(l_s(:,j,:,:) .* rho_s(:,1,:,:),1));
    wage_profile(j,1:2,:)= squeeze(sum(rho_s(:,1,:,:) .* w_s(:,j,:,:) .* (1+g_s(:,j,:,:)),1));
end 




% check that model reproduces correct agir
Parameters_2018.alpha_s = squeeze(alpha_s(:,:,2,:));
Parameters_2018.g_s = squeeze(g_s(:,:,2,:));
Parameters_2018.A_s = squeeze(A_s(:,1,2,:));
Parameters_2018.kappa_s = squeeze(kappa_s(:,1,2,:));
Parameters_2018.b = b;
Parameters_2018.N = squeeze(N(1,:,2,:));
Parameters_2018.n_growth = squeeze(n_growth(1,:,2,:));
Parameters_2018.theta = theta;
Parameters_2018.beta=1;
Parameters_2018.ttau = squeeze(transfer(:,:,2,:));
Parameters_2018.tau = squeeze(transfer(:,:,2,:).*w_s(:,:,2,:));


Initial_conditions_2018.rho = squeeze(rho_s(:,:,2,:));
Initial_conditions_2018.relative_exp = squeeze(Omega(:,1,2,:));




% MODEL CHECK: 2018
    Moments = solve_dynamic_eq_transfer_full(Parameters_2018, Initial_conditions_2018, squeeze(w_s(:,1,2,:)), neduc, Nage);
    AGIR_model2018 = sum(squeeze(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) .* (1+Parameters_2018.g_s(:,4,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1) ...
                            ./sum(squeeze(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:).* (1+Parameters_2018.g_s(:,1,:)))  .* Moments.w_s  ...
                                    + squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1)


% MODEL CHECK: 2004
Moments = solve_dynamic_eq_transfer_full(Parameters_2004, Initial_conditions_2004, squeeze(w_s(:,1,1,:)), neduc, Nage);
AGIR_model2004 = sum(squeeze(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) .* (1+Parameters_2004.g_s(:,4,:))) .* Moments.w_s  ...
                        + squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1) ...
                        ./sum(squeeze(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:).* (1+Parameters_2004.g_s(:,1,:)))  .* Moments.w_s  ...
                                + squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1)




% CHANGE PRODUCTIVITY ONLY
    Parameters2 = Parameters_2004;
    Parameters2.A_s = squeeze(A_s(:,1,2,:));
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_s(:,:,1,:));
    Initial_conditions2.relative_exp = squeeze(Omega(:,1,1,:));
    
    Moments = solve_dynamic_eq_transfer_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,2,:)), neduc,Nage);


    income_cf_old = sum(squeeze(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1);
    employment_cf_old = squeeze(sum(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) ,1));
    wage_cf_old = squeeze(sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s,1) ./ sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:)),1));
    emp_comp_old = (employment_cf_old' - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(2,:)./income_data_old(1,:);
    transfer_comp_old = (sum(squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1) - ...
                            transfer_data_old(1,:))./income_data_old(1,:);
   
    income_cf_young = sum(squeeze(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1);
    employment_cf_young = squeeze(sum(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) ,1));
    wage_cf_young = squeeze(sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s,1)  ./ sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:)),1));
    emp_comp_young = (employment_cf_young' - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(2,:)./income_data_young(1,:);
    transfer_comp_young = (sum(squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1) - ...
                            transfer_data_young(1,:))./income_data_young(1,:);


    AGIR_cf = income_cf_old./income_cf_young


    AGIR_table_output(:,3) = AGIR_cf;
    AGIR_growth_table_output(:,3) = AGIR_cf - AGIR_data(1,:);
    AGIR_emp_growth_table_output(:,3) = emp_comp_old - emp_comp_young;
    AGIR_wage_growth_table_output(:,3) = wage_comp_old - wage_comp_young;
    AGIR_transfer_growth_table_output(:,3) = transfer_comp_old - transfer_comp_young;




    %INCOME PROFILE
    for j = 1: 5 
        income_profile(j,3,:)= sum(squeeze(Moments.l_s(:,j,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,j,:))) .* Moments.w_s  ...
                                + squeeze((1-Moments.l_s(:,j,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,j,:)) .* Moments.w_s,1);
        employment_profile(j,3,:) = squeeze(sum(Moments.l_s(:,j,:) .* Moments.rho_s(:,1,:) ,1));
        wage_profile(j,3,:)= squeeze(sum(squeeze(Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,j,:))) .* Moments.w_s,1));
    end 


    


 % CHANGE EXPERIENCE PREMIUM ONLY
    Parameters2 = Parameters_2004;
    Parameters2.g_s = squeeze(g_s(:,:,2,:));
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_s(:,:,1,:));
    Initial_conditions2.relative_exp = squeeze(Omega(:,1,1,:));
    
    Moments = solve_dynamic_eq_transfer_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,2,:)), neduc,Nage);


    income_cf_old = sum(squeeze(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1);
    employment_cf_old = squeeze(sum(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) ,1));
    wage_cf_old = squeeze(sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s,1) ./ sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:)),1));
    emp_comp_old = (employment_cf_old' - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(2,:)./income_data_old(1,:);
    transfer_comp_old = (sum(squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1) - ...
                            transfer_data_old(1,:))./income_data_old(1,:);
   
    income_cf_young = sum(squeeze(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1);
    employment_cf_young = squeeze(sum(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) ,1));
    wage_cf_young = squeeze(sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s,1)  ./ sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:)),1));
    emp_comp_young = (employment_cf_young' - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(2,:)./income_data_young(1,:);
    transfer_comp_young = (sum(squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1) - ...
                            transfer_data_young(1,:))./income_data_young(1,:);


    AGIR_cf = income_cf_old./income_cf_young


    AGIR_table_output(:,4) = AGIR_cf;
    AGIR_growth_table_output(:,4) = AGIR_cf - AGIR_data(1,:);
    AGIR_emp_growth_table_output(:,4) = emp_comp_old - emp_comp_young;
    AGIR_wage_growth_table_output(:,4) = wage_comp_old - wage_comp_young;
    AGIR_transfer_growth_table_output(:,4) = transfer_comp_old - transfer_comp_young;




        %INCOME PROFILE
    for j = 1: 5 
        income_profile(j,4,:)= sum(squeeze(Moments.l_s(:,j,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,j,:))) .* Moments.w_s  ...
                                + squeeze((1-Moments.l_s(:,j,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,j,:)) .* Moments.w_s,1);
        employment_profile(j,4,:) = squeeze(sum(Moments.l_s(:,j,:) .* Moments.rho_s(:,1,:) ,1));
        wage_profile(j,4,:)= squeeze(sum(squeeze(Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,j,:))) .* Moments.w_s,1));
    end 






 % CHANGE TRANSFERS ONLY
    Parameters2 = Parameters_2004;
    Parameters2.ttau = squeeze(transfer(:,:,2,:));
    Parameters2.tau = squeeze(transfer(:,:,2,:).*w_s(:,:,2,:));
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_s(:,:,1,:));
    Initial_conditions2.relative_exp = squeeze(Omega(:,1,1,:));
    
    Moments = solve_dynamic_eq_transfer_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,2,:)), neduc,Nage);


    income_cf_old = sum(squeeze(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1);
    employment_cf_old = squeeze(sum(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) ,1));
    wage_cf_old = squeeze(sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s,1) ./ sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:)),1));
    emp_comp_old = (employment_cf_old' - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(2,:)./income_data_old(1,:);
    transfer_comp_old = (sum(squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1) - ...
                            transfer_data_old(1,:))./income_data_old(1,:);
   
    income_cf_young = sum(squeeze(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1);
    employment_cf_young = squeeze(sum(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) ,1));
    wage_cf_young = squeeze(sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s,1)  ./ sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:)),1));
    emp_comp_young = (employment_cf_young' - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(2,:)./income_data_young(1,:);
    transfer_comp_young = (sum(squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1) - ...
                            transfer_data_young(1,:))./income_data_young(1,:);


    AGIR_cf = income_cf_old./income_cf_young


    AGIR_table_output(:,5) = AGIR_cf;
    AGIR_growth_table_output(:,5) = AGIR_cf - AGIR_data(1,:);
    AGIR_emp_growth_table_output(:,5) = emp_comp_old - emp_comp_young;
    AGIR_wage_growth_table_output(:,5) = wage_comp_old - wage_comp_young;
    AGIR_transfer_growth_table_output(:,5) = transfer_comp_old - transfer_comp_young;


        %INCOME PROFILE
    for j = 1: 5 
        income_profile(j,5,:)= sum(squeeze(Moments.l_s(:,j,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,j,:))) .* Moments.w_s  ...
                                + squeeze((1-Moments.l_s(:,j,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,j,:)) .* Moments.w_s,1);
        employment_profile(j,5,:) = squeeze(sum(Moments.l_s(:,j,:) .* Moments.rho_s(:,1,:) ,1));
        wage_profile(j,5,:)= squeeze(sum(squeeze(Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,j,:))) .* Moments.w_s,1));
    end 




 % CHANGE AGEING ONLY
    Parameters2 = Parameters_2004;
    Parameters2.N = squeeze(N(1,:,2,:));
    Parameters2.n_growth = squeeze(n_growth(1,:,2,:));
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_s(:,:,1,:));
    Initial_conditions2.relative_exp = squeeze(Omega(:,1,1,:));
    
    Moments = solve_dynamic_eq_transfer_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,2,:)), neduc,Nage);


    income_cf_old = sum(squeeze(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1);
    employment_cf_old = squeeze(sum(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) ,1));
    wage_cf_old = squeeze(sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s,1) ./ sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:)),1));
    emp_comp_old = (employment_cf_old' - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(2,:)./income_data_old(1,:);
    transfer_comp_old = (sum(squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1) - ...
                            transfer_data_old(1,:))./income_data_old(1,:);
   
    income_cf_young = sum(squeeze(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1);
    employment_cf_young = squeeze(sum(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) ,1));
    wage_cf_young = squeeze(sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s,1)  ./ sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:)),1));
    emp_comp_young = (employment_cf_young' - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(2,:)./income_data_young(1,:);
    transfer_comp_young = (sum(squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1) - ...
                            transfer_data_young(1,:))./income_data_young(1,:);


    AGIR_cf = income_cf_old./income_cf_young


    AGIR_table_output(:,6) = AGIR_cf;
    AGIR_growth_table_output(:,6) = AGIR_cf - AGIR_data(1,:);
    AGIR_emp_growth_table_output(:,6) = emp_comp_old - emp_comp_young;
    AGIR_wage_growth_table_output(:,6) = wage_comp_old - wage_comp_young;
    AGIR_transfer_growth_table_output(:,6) = transfer_comp_old - transfer_comp_young;


        %INCOME PROFILE
    for j = 1: 5 
        income_profile(j,6,:)= sum(squeeze(Moments.l_s(:,j,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,j,:))) .* Moments.w_s  ...
                                + squeeze((1-Moments.l_s(:,j,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,j,:)) .* Moments.w_s,1);
        employment_profile(j,6,:) = squeeze(sum(Moments.l_s(:,j,:) .* Moments.rho_s(:,1,:) ,1));
        wage_profile(j,6,:)= squeeze(sum(squeeze(Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,j,:))) .* Moments.w_s,1));
    end 




    % CHANGE INITIAL EDUCATION OLD
    Parameters2 = Parameters_2004;
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_s(:,:,2,:));
    Initial_conditions2.relative_exp = squeeze(Omega(:,1,2,:));


    Moments = solve_dynamic_eq_transfer_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,2,:)), neduc,Nage);


    income_cf_old = sum(squeeze(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1);
    employment_cf_old = squeeze(sum(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) ,1));
    wage_cf_old = squeeze(sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s,1) ./ sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:)),1));
    emp_comp_old = (employment_cf_old' - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(2,:)./income_data_old(1,:);
    transfer_comp_old = (sum(squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1) - ...
                            transfer_data_old(1,:))./income_data_old(1,:);
   
    income_cf_young = sum(squeeze(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1);
    employment_cf_young = squeeze(sum(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) ,1));
    wage_cf_young = squeeze(sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s,1)  ./ sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:)),1));
    emp_comp_young = (employment_cf_young' - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(2,:)./income_data_young(1,:);
    transfer_comp_young = (sum(squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1) - ...
                            transfer_data_young(1,:))./income_data_young(1,:);


    AGIR_cf = income_cf_old./income_cf_young


    AGIR_table_output(:,7) = AGIR_cf;
    AGIR_growth_table_output(:,7) = AGIR_cf - AGIR_data(1,:);
    AGIR_emp_growth_table_output(:,7) = emp_comp_old - emp_comp_young;
    AGIR_wage_growth_table_output(:,7) = wage_comp_old - wage_comp_young;
    AGIR_transfer_growth_table_output(:,7) = transfer_comp_old - transfer_comp_young;




        %INCOME PROFILE
    for j = 1: 5 
        income_profile(j,7,:)= sum(squeeze(Moments.l_s(:,j,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,j,:))) .* Moments.w_s  ...
                                + squeeze((1-Moments.l_s(:,j,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,j,:)) .* Moments.w_s,1);
        employment_profile(j,7,:) = squeeze(sum(Moments.l_s(:,j,:) .* Moments.rho_s(:,1,:) ,1));
        wage_profile(j,7,:)= squeeze(sum(squeeze(Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,j,:))) .* Moments.w_s,1));
    end 








 % CHANGE LABOR PREFERENCE (alpha) ONLY
    Parameters2 = Parameters_2004;
    Parameters2.alpha_s = squeeze(alpha_s(:,:,2,:));
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_s(:,:,1,:));
    Initial_conditions2.relative_exp = squeeze(Omega(:,1,1,:));
    
    Moments = solve_dynamic_eq_transfer_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,2,:)), neduc,Nage);


    income_cf_old = sum(squeeze(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1);
    employment_cf_old = squeeze(sum(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) ,1));
    wage_cf_old = squeeze(sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s,1) ./ sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:)),1));
    emp_comp_old = (employment_cf_old' - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(2,:)./income_data_old(1,:);
    transfer_comp_old = (sum(squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1) - ...
                            transfer_data_old(1,:))./income_data_old(1,:);
   
    income_cf_young = sum(squeeze(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1);
    employment_cf_young = squeeze(sum(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) ,1));
    wage_cf_young = squeeze(sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s,1)  ./ sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:)),1));
    emp_comp_young = (employment_cf_young' - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(2,:)./income_data_young(1,:);
    transfer_comp_young = (sum(squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1) - ...
                            transfer_data_young(1,:))./income_data_young(1,:);


    AGIR_cf = income_cf_old./income_cf_young


    AGIR_table_output(:,8) = AGIR_cf;
    AGIR_growth_table_output(:,8) = AGIR_cf - AGIR_data(1,:);
    AGIR_emp_growth_table_output(:,8) = emp_comp_old - emp_comp_young;
    AGIR_wage_growth_table_output(:,8) = wage_comp_old - wage_comp_young;
    AGIR_transfer_growth_table_output(:,8) = transfer_comp_old - transfer_comp_young;


        %INCOME PROFILE
    for j = 1: 5 
        income_profile(j,8,:)= sum(squeeze(Moments.l_s(:,j,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,j,:))) .* Moments.w_s  ...
                                + squeeze((1-Moments.l_s(:,j,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,j,:)) .* Moments.w_s,1);
        employment_profile(j,8,:) = squeeze(sum(Moments.l_s(:,j,:) .* Moments.rho_s(:,1,:) ,1));
        wage_profile(j,8,:)= squeeze(sum(squeeze(Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,j,:))) .* Moments.w_s,1));
    end 






  % CHANGE ALL TOGETHER (all mechanisms)
    Parameters2 = Parameters_2004;
    Parameters2.A_s = squeeze(A_s(:,1,2,:));
    Parameters2.g_s = squeeze(g_s(:,:,2,:));
    Parameters2.ttau = squeeze(transfer(:,:,2,:));
    Parameters2.tau = squeeze(transfer(:,:,2,:).*w_s(:,:,2,:));
    Parameters2.N = squeeze(N(1,:,2,:));
    Parameters2.n_growth = squeeze(n_growth(1,:,2,:));
    Parameters2.alpha_s = squeeze(alpha_s(:,:,2,:));
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_s(:,:,2,:));
    Initial_conditions2.relative_exp = squeeze(Omega(:,1,2,:));


Initial_conditions_2018.rho = squeeze(rho_s(:,:,2,:));
Initial_conditions_2018.relative_exp = squeeze(Omega(:,1,2,:));
    
    Moments = solve_dynamic_eq_transfer_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,2,:)), neduc,Nage);


    income_cf_old = sum(squeeze(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1);
    employment_cf_old = squeeze(sum(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) ,1));
    wage_cf_old = squeeze(sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s,1) ./ sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:)),1));
    emp_comp_old = (employment_cf_old' - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(2,:)./income_data_old(1,:);
    transfer_comp_old = (sum(squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1) - ...
                            transfer_data_old(1,:))./income_data_old(1,:);
   
    income_cf_young = sum(squeeze(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1);
    employment_cf_young = squeeze(sum(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) ,1));
    wage_cf_young = squeeze(sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s,1)  ./ sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:)),1));
    emp_comp_young = (employment_cf_young' - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(2,:)./income_data_young(1,:);
    transfer_comp_young = (sum(squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1) - ...
                            transfer_data_young(1,:))./income_data_young(1,:);


    AGIR_cf = income_cf_old./income_cf_young


    AGIR_table_output(:,9) = AGIR_cf;
    AGIR_growth_table_output(:,9) = AGIR_cf - AGIR_data(1,:);
    AGIR_emp_growth_table_output(:,9) = emp_comp_old - emp_comp_young;
    AGIR_wage_growth_table_output(:,9) = wage_comp_old - wage_comp_young;
    AGIR_transfer_growth_table_output(:,9) = transfer_comp_old - transfer_comp_young;


AGIR_table_output_tab = array2table(AGIR_table_output,...
    'VariableNames',{'2004','2018','CF - A','CF - g', 'CF - \tau',  'CF - ageing', 'CF - old educ', 'CF - \alpha', 'CF - all'},...
    'RowNames',{'Poor' 'Rich'});
AGIR_growth_table_output_tab = array2table(AGIR_growth_table_output,...
    'VariableNames',{'2004','2018','CF - A','CF - g', 'CF - \tau',  'CF - ageing', 'CF - old educ', 'CF - \alpha', 'CF - all'},...
    'RowNames',{'Poor' 'Rich'});
AGIR_emp_growth_table_output_tab = array2table(AGIR_emp_growth_table_output,...
    'VariableNames',{'2004','2018','CF - A','CF - g', 'CF - \tau',  'CF - ageing', 'CF - old educ', 'CF - \alpha', 'CF - all'},...
    'RowNames',{'Poor' 'Rich'});
AGIR_wage_growth_table_output_tab = array2table(AGIR_wage_growth_table_output,...
    'VariableNames',{'2004','2018','CF - A','CF - g', 'CF - \tau',  'CF - ageing', 'CF - old educ', 'CF - \alpha', 'CF - all'},...
    'RowNames',{'Poor' 'Rich'});
AGIR_transfer_growth_table_output_tab = array2table(AGIR_transfer_growth_table_output,...
    'VariableNames',{'2004','2018','CF - A','CF - g', 'CF - \tau',  'CF - ageing', 'CF - old educ', 'CF - \alpha', 'CF - all'},...
    'RowNames',{'Poor' 'Rich'});




display(AGIR_table_output_tab)
display(AGIR_growth_table_output_tab)
display(AGIR_emp_growth_table_output_tab)
display(AGIR_wage_growth_table_output_tab)
display(AGIR_transfer_growth_table_output_tab)


%% PLOT


AGIR_table_output_array = table2array(AGIR_table_output_tab);
AGIR_table_output_array = AGIR_table_output_array(:,[2 3 4 5 6 7 8 9]);
AGIR_growth_table_output_array = table2array(AGIR_growth_table_output_tab);
AGIR_growth_table_output_array = AGIR_growth_table_output_array(:,[2 3 4 5 6 7 8 9]);
AGIR_emp_growth_table_output_array = table2array(AGIR_emp_growth_table_output_tab);
AGIR_emp_growth_table_output_array = AGIR_emp_growth_table_output_array(:,[2 3 4 5 6 7 8 9]);
AGIR_wage_growth_table_output_array = table2array(AGIR_wage_growth_table_output_tab);
AGIR_wage_growth_table_output_array = AGIR_wage_growth_table_output_array(:,[2 3 4 5 6 7 8 9]);
AGIR_transfer_growth_table_output_array = table2array(AGIR_transfer_growth_table_output_tab);
AGIR_transfer_growth_table_output_array = AGIR_transfer_growth_table_output_array(:,[2 3 4 5 6 7 8 9]);


label_CF ={'Data','Only TFP','Only ret. to age', 'Only transfer', 'Only Ageing', 'Only skill cong.', 'Only \alpha', 'All'}';


% All growth
figure2 = figure('PaperUnits','centimeters','PaperType','<custom>',...
        'PaperSize',[20 9],...
        'Color',[1 1 1]);
    set(figure2,'Units','centimeters','OuterPosition',[0,0,17,7],'Resize','off')
    axes1 = axes('Parent',figure2);
    bb = bar(AGIR_growth_table_output_array(2,:)*100);
    colors = lines(8); % Generate 8 distinct colors
    for i = 1:length(AGIR_growth_table_output_array(2,:))
        bb.FaceColor = 'flat';
        bb.CData(i, :) = colors(i, :);
    end
    xticks(1:8); % Set x-ticks to align with bars
    xticklabels(label_CF); % Assign custom labels
    %xlabel('Categories'); % X-axis label
    ylabel('AGIR change'); % Y-axis label
    ylim([-20,40]);
    grid on;
    box on;
    set(gca,'FontSize',8)


saveas(figure2,'../../Output/Figures/model_cf_growth_trf.pdf')
system('pdfcrop ../../Output/Figures/model_cf_growth_trf.pdf ../../Output/Figures/model_cf_growth_trf.pdf');


%EMP GROWTH
figure3 = figure('PaperUnits','centimeters','PaperType','<custom>',...
        'PaperSize',[20 9],...
        'Color',[1 1 1]);
    set(figure3,'Units','centimeters','OuterPosition',[0,0,17,7],'Resize','off')
    axes1 = axes('Parent',figure3);
bb = bar(AGIR_emp_growth_table_output_array(2,:)*100);
    colors = lines(8); % Generate 8 distinct colors
    for i = 1:length(AGIR_growth_table_output_array(2,:))
        bb.FaceColor = 'flat';
        bb.CData(i, :) = colors(i, :);
    end
    xticks(1:8); % Set x-ticks to align with bars
    xticklabels(label_CF); % Assign custom labels
    %xlabel('Categories'); % X-axis label
    ylabel('Employment margin - growth'); % Y-axis label
    ylim([-20,40]);
    grid on;
    box on;
    set(gca,'FontSize',8)


saveas(figure3,'../../Output/Figures/model_cf_employment_growth_trf.pdf')
system('pdfcrop ../../Output/Figures/model_cf_employment_growth_trf.pdf ../../Output/Figures/model_cf_employment_growth_trf.pdf');


figure4 = figure('PaperUnits','centimeters','PaperType','<custom>',...
        'PaperSize',[20 9],...
        'Color',[1 1 1]);
    set(figure4,'Units','centimeters','OuterPosition',[0,0,17,7],'Resize','off')
    axes1 = axes('Parent',figure4);
bb = bar(AGIR_wage_growth_table_output_array(2,:)*100);
    colors = lines(8); % Generate 8 distinct colors
    for i = 1:length(AGIR_growth_table_output_array(2,:))
        bb.FaceColor = 'flat';
        bb.CData(i, :) = colors(i, :);
    end
    xticks(1:8); % Set x-ticks to align with bars
    xticklabels(label_CF); % Assign custom labels
    %xlabel('Categories'); % X-axis label
    ylabel('Wage margin - growth'); % Y-axis label
    ylim([-20,40]);
    grid on;
    box on;
    set(gca,'FontSize',8)


saveas(figure4,'../../Output/Figures/model_cf_wage_growth_trf.pdf')
system('pdfcrop ../../Output/Figures/model_cf_wage_growth_trf.pdf ../../Output/Figures/model_cf_wage_growth_trf.pdf');


%% PLOT POOR COUNTRIES


% All growth
figure5 = figure('PaperUnits','centimeters','PaperType','<custom>',...
        'PaperSize',[20 9],...
        'Color',[1 1 1]);
    set(figure5,'Units','centimeters','OuterPosition',[0,0,17,7],'Resize','off')
    axes1 = axes('Parent',figure5);
    bb = bar(AGIR_growth_table_output_array(1,:)*100);
    colors = lines(8); % Generate 8 distinct colors
    for i = 1:length(AGIR_growth_table_output_array(1,:))
        bb.FaceColor = 'flat';
        bb.CData(i, :) = colors(i, :);
    end
    xticks(1:8); % Set x-ticks to align with bars
    xticklabels(label_CF); % Assign custom labels
    %xlabel('Categories'); % X-axis label
    ylabel('AGIR change'); % Y-axis label
    ylim([-20,40]);
    grid on;
    box on;
    set(gca,'FontSize',8)


saveas(figure5,'../../Output/Figures/model_cf_growth_poor_trf.pdf')
system('pdfcrop ../../Output/Figures/model_cf_growth_poor_trf.pdf ../../Output/Figures/model_cf_growth_poor_trf.pdf');


%EMP GROWTH
figure6 = figure('PaperUnits','centimeters','PaperType','<custom>',...
        'PaperSize',[20 9],...
        'Color',[1 1 1]);
    set(figure6,'Units','centimeters','OuterPosition',[0,0,17,7],'Resize','off')
    axes1 = axes('Parent',figure6);
bb = bar(AGIR_emp_growth_table_output_array(1,:)*100);
    colors = lines(8); % Generate 8 distinct colors
    for i = 1:length(AGIR_growth_table_output_array(1,:))
        bb.FaceColor = 'flat';
        bb.CData(i, :) = colors(i, :);
    end
    xticks(1:8); % Set x-ticks to align with bars
    xticklabels(label_CF); % Assign custom labels
    %xlabel('Categories'); % X-axis label
    ylabel('Employment margin - growth'); % Y-axis label
    ylim([-20,40]);
    grid on;
    box on;
    set(gca,'FontSize',8)


saveas(figure6,'../../Output/Figures/model_cf_employment_growth_poor_trf.pdf')
system('pdfcrop ../../Output/Figures/model_cf_employment_growth_poor_trf.pdf ../../Output/Figures/model_cf_employment_growth_poor_trf.pdf');


figure7 = figure('PaperUnits','centimeters','PaperType','<custom>',...
        'PaperSize',[20 9],...
        'Color',[1 1 1]);
    set(figure7,'Units','centimeters','OuterPosition',[0,0,17,7],'Resize','off')
    axes1 = axes('Parent',figure7);
bb = bar(AGIR_wage_growth_table_output_array(1,:)*100);
    colors = lines(8); % Generate 8 distinct colors
    for i = 1:length(AGIR_growth_table_output_array(1,:))
        bb.FaceColor = 'flat';
        bb.CData(i, :) = colors(i, :);
    end
    xticks(1:8); % Set x-ticks to align with bars
    xticklabels(label_CF); % Assign custom labels
    %xlabel('Categories'); % X-axis label
    ylabel('Wage margin - growth'); % Y-axis label
    ylim([-20,40]);
    grid on;
    box on;
    set(gca,'FontSize',8)


saveas(figure7,'../../Output/Figures/model_cf_wage_growth_poor_trf.pdf')
system('pdfcrop ../../Output/Figures/model_cf_wage_growth_poor_trf.pdf ../../Output/Figures/model_cf_wage_growth_poor_trf.pdf');








%% LIFECYCLE PARAMETERS


%% Lifecycle Profile Visualization - IMPROVED VERSION
% Combines lifecycle profiles (g_s, alpha_s) with bar charts for age-invariant A_s


close all

FontSize_labels = 8;

% Define age group labels
age_groups = 1:5;
age_labels = {'1 (25-34)', '2 (35-44)', '3 (45-54)', '4 (55-64)', '5 (65-74)'};


% Color scheme
color_high_2004 = [0, 0.4470, 0.7410];      % Blue
color_low_2004 = [0.8500, 0.3250, 0.0980];  % Orange
color_high_2018 = [0.4940, 0.1840, 0.5560]; % Purple
color_low_2018 = [0.4660, 0.6740, 0.1880];  % Green


%% RICH COUNTRIES - Combined Figure
%figure('Position', [100, 100, 1400, 500])
clear figure
figure = figure('PaperUnits','centimeters','PaperType','<custom>',...
        'PaperSize',[20 9],...
        'Color',[1 1 1]);
    set(figure,'Units','centimeters','OuterPosition',[0,0,17,7],'Resize','off')


country_idx = 2; % Rich countries


% Panel 1: Productivity (Bar Chart - age-invariant)
subplot(1,3,1)
skill_labels = {'High', 'Low'};
A_2004 = [A_s(1,1,1,country_idx); A_s(3,1,1,country_idx)];
A_2018 = [A_s(1,1,2,country_idx); A_s(3,1,2,country_idx)];


x = 1:2;
width = 0.35;
b1 = bar(x - width/2, A_2004, width, 'FaceColor', [0.3, 0.3, 0.3], 'EdgeColor', 'k', 'LineWidth', 1.0);
hold on
b2 = bar(x + width/2, A_2018, width, 'FaceColor', [0.7, 0.7, 0.7], 'EdgeColor', 'k', 'LineWidth', 1.0);
hold off


set(gca, 'XTick', x, 'XTickLabel', skill_labels, 'FontSize', FontSize_labels)
ylabel('Productivity (A_s)', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
title('(a) Skill-Specific Productivity', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
legend([b1, b2], {'2004', '2018'}, 'Location', 'northwest', 'FontSize', 8)
xlabel('Skill', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
grid on
box on
ylim([0, max(A_s(:))*1.15])


% Add text labels on bars
text(1-width/2, A_2004(1)*1.05, sprintf('%.2f', A_2004(1)), ...
    'HorizontalAlignment', 'center', 'FontSize', 6, 'FontWeight', 'bold')
text(1+width/2, A_2018(1)*1.05, sprintf('%.2f', A_2018(1)), ...
    'HorizontalAlignment', 'center', 'FontSize', 6, 'FontWeight', 'bold')
text(2-width/2, A_2004(2)*1.35, sprintf('%.2f', A_2004(2)), ...
    'HorizontalAlignment', 'center', 'FontSize', 6, 'FontWeight', 'bold')
text(2+width/2, A_2018(2)*1.35, sprintf('%.2f', A_2018(2)), ...
    'HorizontalAlignment', 'center', 'FontSize', 6, 'FontWeight', 'bold')

% Panel 2: Returns to Experience (Lifecycle Profile)
subplot(1,3,2)
hold on
p1 = plot(age_groups, squeeze(g_s(1,:,1,country_idx)), '-o', 'Color', color_high_2004, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_high_2004, ...
    'DisplayName', 'High Skill, 2004');
p2 = plot(age_groups, squeeze(g_s(3,:,1,country_idx)), '-s', 'Color', color_low_2004, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_low_2004, ...
    'DisplayName', 'Low Skill, 2004');
p3 = plot(age_groups, squeeze(g_s(1,:,2,country_idx)), '--o', 'Color', color_high_2018, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_high_2018, ...
    'DisplayName', 'High Skill, 2018');
p4 = plot(age_groups, squeeze(g_s(3,:,2,country_idx)), '--s', 'Color', color_low_2018, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_low_2018, ...
    'DisplayName', 'Low Skill, 2018');
hold off
set(gca, 'XTick', age_groups, 'XTickLabel', age_labels, 'FontSize', FontSize_labels-2)
xlabel('Age', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
ylabel('Return to Experience (g_s)', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
title('(b) Returns to Experience', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
legend([p1, p2, p3, p4], 'Location', 'southwest', 'FontSize', 6)
grid on
box on
ylim([min(g_s(:))*1.1, max(g_s(:))*1.1])


% Panel 3: Labor Preferences (Lifecycle Profile)
subplot(1,3,3)
hold on
plot(age_groups, squeeze(alpha_s(1,:,1,country_idx)), '-o', 'Color', color_high_2004, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_high_2004, ...
    'DisplayName', 'High Skill, 2004')
plot(age_groups, squeeze(alpha_s(3,:,1,country_idx)), '-s', 'Color', color_low_2004, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_low_2004, ...
    'DisplayName', 'Low Skill, 2004')
plot(age_groups, squeeze(alpha_s(1,:,2,country_idx)), '--o', 'Color', color_high_2018, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_high_2018, ...
    'DisplayName', 'High Skill, 2018')
plot(age_groups, squeeze(alpha_s(3,:,2,country_idx)), '--s', 'Color', color_low_2018, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_low_2018, ...
    'DisplayName', 'Low Skill, 2018')
hold off
set(gca, 'XTick', age_groups, 'XTickLabel', age_labels, 'FontSize', FontSize_labels-2)
xlabel('Age', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
ylabel('Labor Preference (\alpha_s)', 'FontSize',FontSize_labels, 'FontWeight', 'bold')
title('(c) Labor Supply Preferences', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
%legend('Location', 'best', 'FontSize', 4)
grid on
box on


%sgtitle('Lifecycle Profiles of Estimated Parameters: Rich Countries', 'FontSize', 15, 'FontWeight', 'bold')


% Save
saveas(gcf, '../../Output/Figures/Figure_7a.pdf')
system('pdfcrop ../../Output/Figures/Figure_7a.pdf ../../Output/Figures/Figure_7a.pdf');


%% POOR COUNTRIES - Combined Figure
%figure('Position', [100, 100, 1400, 500])
clear figure
figure = figure('PaperUnits','centimeters','PaperType','<custom>',...
        'PaperSize',[20 9],...
        'Color',[1 1 1]);
    set(figure,'Units','centimeters','OuterPosition',[0,0,17,7],'Resize','off')




country_idx = 1; % Poor countries


% Panel 1: Productivity (Bar Chart - age-invariant)
subplot(1,3,1)
A_2004 = [A_s(1,1,1,country_idx); A_s(3,1,1,country_idx)];
A_2018 = [A_s(1,1,2,country_idx); A_s(3,1,2,country_idx)];


x = 1:2;
width = 0.35;
b1 = bar(x - width/2, A_2004, width, 'FaceColor', [0.3, 0.3, 0.3], 'EdgeColor', 'k', 'LineWidth', 1);
hold on
b2 = bar(x + width/2, A_2018, width, 'FaceColor', [0.7, 0.7, 0.7], 'EdgeColor', 'k', 'LineWidth', 1);
hold off


set(gca, 'XTick', x, 'XTickLabel', skill_labels, 'FontSize', FontSize_labels)
ylabel('Productivity (A_s)', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
title('(a) Skill-Specific Productivity', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
%legend([b1, b2], {'2004', '2018'}, 'Location', 'northeast', 'FontSize', 8)
xlabel('Skill', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
grid on
box on
ylim([0, max(A_s(:))*1.15])


% Add text labels on bars
text(1-width/2, A_2004(1)*1.10, sprintf('%.2f', A_2004(1)), ...
    'HorizontalAlignment', 'center', 'FontSize', 6, 'FontWeight', 'bold')
text(1+width/2, A_2018(1)*1.10, sprintf('%.2f', A_2018(1)), ...
    'HorizontalAlignment', 'center', 'FontSize', 6, 'FontWeight', 'bold')
text(2-width/2, A_2004(2)*1.35, sprintf('%.2f', A_2004(2)), ...
    'HorizontalAlignment', 'center', 'FontSize', 6, 'FontWeight', 'bold')
text(2+width/2, A_2018(2)*1.35, sprintf('%.2f', A_2018(2)), ...
    'HorizontalAlignment', 'center', 'FontSize', 6, 'FontWeight', 'bold')


% Panel 2: Returns to Experience (Lifecycle Profile)
subplot(1,3,2)
hold on
plot(age_groups, squeeze(g_s(1,:,1,country_idx)), '-o', 'Color', color_high_2004, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_high_2004, ...
    'DisplayName', 'High Skill, 2004')
plot(age_groups, squeeze(g_s(3,:,1,country_idx)), '-s', 'Color', color_low_2004, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_low_2004, ...
    'DisplayName', 'Low Skill, 2004')
plot(age_groups, squeeze(g_s(1,:,2,country_idx)), '--o', 'Color', color_high_2018, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_high_2018, ...
    'DisplayName', 'High Skill, 2018')
plot(age_groups, squeeze(g_s(3,:,2,country_idx)), '--s', 'Color', color_low_2018, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_low_2018, ...
    'DisplayName', 'Low Skill, 2018')
hold off
set(gca, 'XTick', age_groups, 'XTickLabel', age_labels, 'FontSize', FontSize_labels-2)
xlabel('Age', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
ylabel('Return to Experience (g_s)', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
title('(b) Returns to Experience', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
%legend('Location', 'east','FontSize', 4)
grid on
box on
ylim([min(g_s(:))*1.1, max(g_s(:))*1.1])


% Panel 3: Labor Preferences (Lifecycle Profile)
subplot(1,3,3)
hold on
plot(age_groups, squeeze(alpha_s(1,:,1,country_idx)), '-o', 'Color', color_high_2004, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_high_2004, ...
    'DisplayName', 'High Skill, 2004')
plot(age_groups, squeeze(alpha_s(3,:,1,country_idx)), '-s', 'Color', color_low_2004, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_low_2004, ...
    'DisplayName', 'Low Skill, 2004')
plot(age_groups, squeeze(alpha_s(1,:,2,country_idx)), '--o', 'Color', color_high_2018, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_high_2018, ...
    'DisplayName', 'High Skill, 2018')
plot(age_groups, squeeze(alpha_s(3,:,2,country_idx)), '--s', 'Color', color_low_2018, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_low_2018, ...
    'DisplayName', 'Low Skill, 2018')
hold off
set(gca, 'XTick', age_groups, 'XTickLabel', age_labels, 'FontSize', FontSize_labels-2)
xlabel('Age', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
ylabel('Labor Preference (\alpha_s)', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
title('(c) Labor Supply Preferences', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
%legend('Location', 'northeast', 'FontSize', 4)
grid on
box on


%sgtitle('Lifecycle Profiles of Estimated Parameters: Poor Countries', FontSize', 15, 'FontWeight', 'bold')


% Save
saveas(gcf, '../../Output/Figures/Figure_7b.pdf')
system('pdfcrop ../../Output/Figures/Figure_7b.pdf ../../Output/Figures/Figure_7b.pdf');


disp('Lifecycle profile figures with improved layout created successfully!')


%% GENERAL VS PARTIAL EQUILIBRIUM EFFECTS


% PE effect: Do each counterfactual, but keep wages constant
% GE effect: Difference between full GE model and PE one 


% declare tables
AGIR_table_output_pe = zeros(2,9);
AGIR_growth_table_output_pe = zeros(2,9);
AGIR_emp_growth_table_output_pe = zeros(2,9);
AGIR_wage_growth_table_output_pe = zeros(2,9);
AGIR_transfer_growth_table_output_pe = zeros(2,9);


% CHANGE PRODUCTIVITY ONLY
    Parameters2 = Parameters_2004;
    Parameters2.A_s = squeeze(A_s(:,1,2,:));
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_s(:,:,1,:));
    Initial_conditions2.relative_exp = squeeze(Omega(:,1,1,:));
    
    Moments = solve_dynamic_partial_eq_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,1,:)), neduc,Nage);


    income_cf_old = sum(squeeze(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1);
    employment_cf_old = squeeze(sum(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) ,1));
    wage_cf_old = squeeze(sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s,1) ./ sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:)),1));
    emp_comp_old = (employment_cf_old' - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(2,:)./income_data_old(1,:);
    transfer_comp_old = (sum(squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1) - ...
                            transfer_data_old(1,:))./income_data_old(1,:);
   
    income_cf_young = sum(squeeze(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1);
    employment_cf_young = squeeze(sum(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) ,1));
    wage_cf_young = squeeze(sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s,1)  ./ sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:)),1));
    emp_comp_young = (employment_cf_young' - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(2,:)./income_data_young(1,:);
    transfer_comp_young = (sum(squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1) - ...
                            transfer_data_young(1,:))./income_data_young(1,:);


    AGIR_cf = income_cf_old./income_cf_young


    AGIR_table_output_pe(:,3) = AGIR_cf;
    AGIR_growth_table_output_pe(:,3) = AGIR_cf - AGIR_data(1,:);
    AGIR_emp_growth_table_output_pe(:,3) = emp_comp_old - emp_comp_young;
    AGIR_wage_growth_table_output_pe(:,3) = wage_comp_old - wage_comp_young;
    AGIR_transfer_growth_table_output_pe(:,3) = transfer_comp_old - transfer_comp_young;
    


 % CHANGE EXPERIENCE PREMIUM ONLY
    Parameters2 = Parameters_2004;
    Parameters2.g_s = squeeze(g_s(:,:,2,:));
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_s(:,:,1,:));
    Initial_conditions2.relative_exp = squeeze(Omega(:,1,1,:));
    
    Moments = solve_dynamic_partial_eq_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,1,:)), neduc,Nage);


    income_cf_old = sum(squeeze(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1);
    employment_cf_old = squeeze(sum(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) ,1));
    wage_cf_old = squeeze(sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s,1) ./ sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:)),1));
    emp_comp_old = (employment_cf_old' - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(2,:)./income_data_old(1,:);
    transfer_comp_old = (sum(squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1) - ...
                            transfer_data_old(1,:))./income_data_old(1,:);
   
    income_cf_young = sum(squeeze(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1);
    employment_cf_young = squeeze(sum(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) ,1));
    wage_cf_young = squeeze(sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s,1)  ./ sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:)),1));
    emp_comp_young = (employment_cf_young' - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(2,:)./income_data_young(1,:);
    transfer_comp_young = (sum(squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1) - ...
                            transfer_data_young(1,:))./income_data_young(1,:);


    AGIR_cf = income_cf_old./income_cf_young


    AGIR_table_output_pe(:,4) = AGIR_cf;
    AGIR_growth_table_output_pe(:,4) = AGIR_cf - AGIR_data(1,:);
    AGIR_emp_growth_table_output_pe(:,4) = emp_comp_old - emp_comp_young;
    AGIR_wage_growth_table_output_pe(:,4) = wage_comp_old - wage_comp_young;
    AGIR_transfer_growth_table_output_pe(:,4) = transfer_comp_old - transfer_comp_young;




 % CHANGE TRANSFERS ONLY
    Parameters2 = Parameters_2004;
    Parameters2.ttau = squeeze(transfer(:,:,2,:));
    Parameters2.tau = squeeze(transfer(:,:,2,:).*w_s(:,:,2,:));
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_s(:,:,1,:));
    Initial_conditions2.relative_exp = squeeze(Omega(:,1,1,:));
    
    Moments = solve_dynamic_partial_eq_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,1,:)), neduc,Nage);


    income_cf_old = sum(squeeze(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1);
    employment_cf_old = squeeze(sum(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) ,1));
    wage_cf_old = squeeze(sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s,1) ./ sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:)),1));
    emp_comp_old = (employment_cf_old' - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(2,:)./income_data_old(1,:);
    transfer_comp_old = (sum(squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1) - ...
                            transfer_data_old(1,:))./income_data_old(1,:);
   
    income_cf_young = sum(squeeze(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1);
    employment_cf_young = squeeze(sum(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) ,1));
    wage_cf_young = squeeze(sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s,1)  ./ sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:)),1));
    emp_comp_young = (employment_cf_young' - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(2,:)./income_data_young(1,:);
    transfer_comp_young = (sum(squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1) - ...
                            transfer_data_young(1,:))./income_data_young(1,:);


    AGIR_cf = income_cf_old./income_cf_young


    AGIR_table_output_pe(:,5) = AGIR_cf;
    AGIR_growth_table_output_pe(:,5) = AGIR_cf - AGIR_data(1,:);
    AGIR_emp_growth_table_output_pe(:,5) = emp_comp_old - emp_comp_young;
    AGIR_wage_growth_table_output_pe(:,5) = wage_comp_old - wage_comp_young;
    AGIR_transfer_growth_table_output_pe(:,5) = transfer_comp_old - transfer_comp_young;


 % CHANGE AGEING ONLY
    Parameters2 = Parameters_2004;
    Parameters2.N = squeeze(N(1,:,2,:));
    Parameters2.n_growth = squeeze(n_growth(1,:,2,:));
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_s(:,:,1,:));
    Initial_conditions2.relative_exp = squeeze(Omega(:,1,1,:));
    
    Moments = solve_dynamic_partial_eq_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,1,:)), neduc,Nage);


    income_cf_old = sum(squeeze(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1);
    employment_cf_old = squeeze(sum(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) ,1));
    wage_cf_old = squeeze(sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s,1) ./ sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:)),1));
    emp_comp_old = (employment_cf_old' - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(2,:)./income_data_old(1,:);
    transfer_comp_old = (sum(squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1) - ...
                            transfer_data_old(1,:))./income_data_old(1,:);
   
    income_cf_young = sum(squeeze(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1);
    employment_cf_young = squeeze(sum(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) ,1));
    wage_cf_young = squeeze(sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s,1)  ./ sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:)),1));
    emp_comp_young = (employment_cf_young' - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(2,:)./income_data_young(1,:);
    transfer_comp_young = (sum(squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1) - ...
                            transfer_data_young(1,:))./income_data_young(1,:);


    AGIR_cf = income_cf_old./income_cf_young


    AGIR_table_output_pe(:,6) = AGIR_cf;
    AGIR_growth_table_output_pe(:,6) = AGIR_cf - AGIR_data(1,:);
    AGIR_emp_growth_table_output_pe(:,6) = emp_comp_old - emp_comp_young;
    AGIR_wage_growth_table_output_pe(:,6) = wage_comp_old - wage_comp_young;
    AGIR_transfer_growth_table_output_pe(:,6) = transfer_comp_old - transfer_comp_young;




    % CHANGE INITIAL EDUCATION OLD
    Parameters2 = Parameters_2004;
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_s(:,:,2,:));
    Initial_conditions2.relative_exp = squeeze(Omega(:,1,2,:));


    Moments = solve_dynamic_partial_eq_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,1,:)), neduc,Nage);


    income_cf_old = sum(squeeze(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1);
    employment_cf_old = squeeze(sum(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) ,1));
    wage_cf_old = squeeze(sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s,1) ./ sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:)),1));
    emp_comp_old = (employment_cf_old' - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(2,:)./income_data_old(1,:);
    transfer_comp_old = (sum(squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1) - ...
                            transfer_data_old(1,:))./income_data_old(1,:);
   
    income_cf_young = sum(squeeze(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1);
    employment_cf_young = squeeze(sum(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) ,1));
    wage_cf_young = squeeze(sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s,1)  ./ sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:)),1));
    emp_comp_young = (employment_cf_young' - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(2,:)./income_data_young(1,:);
    transfer_comp_young = (sum(squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1) - ...
                            transfer_data_young(1,:))./income_data_young(1,:);


    AGIR_cf = income_cf_old./income_cf_young


    AGIR_table_output_pe(:,7) = AGIR_cf;
    AGIR_growth_table_output_pe(:,7) = AGIR_cf - AGIR_data(1,:);
    AGIR_emp_growth_table_output_pe(:,7) = emp_comp_old - emp_comp_young;
    AGIR_wage_growth_table_output_pe(:,7) = wage_comp_old - wage_comp_young;
    AGIR_transfer_growth_table_output_pe(:,7) = transfer_comp_old - transfer_comp_young;


 % CHANGE LABOR PREFERENCE (alpha) ONLY
    Parameters2 = Parameters_2004;
    Parameters2.alpha_s = squeeze(alpha_s(:,:,2,:));
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_s(:,:,1,:));
    Initial_conditions2.relative_exp = squeeze(Omega(:,1,1,:));
    
    Moments = solve_dynamic_partial_eq_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,1,:)), neduc,Nage);


    income_cf_old = sum(squeeze(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1);
    employment_cf_old = squeeze(sum(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) ,1));
    wage_cf_old = squeeze(sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s,1) ./ sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:)),1));
    emp_comp_old = (employment_cf_old' - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(2,:)./income_data_old(1,:);
    transfer_comp_old = (sum(squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1) - ...
                            transfer_data_old(1,:))./income_data_old(1,:);
   
    income_cf_young = sum(squeeze(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1);
    employment_cf_young = squeeze(sum(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) ,1));
    wage_cf_young = squeeze(sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s,1)  ./ sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:)),1));
    emp_comp_young = (employment_cf_young' - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(2,:)./income_data_young(1,:);
    transfer_comp_young = (sum(squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1) - ...
                            transfer_data_young(1,:))./income_data_young(1,:);


    AGIR_cf = income_cf_old./income_cf_young


    AGIR_table_output_pe(:,8) = AGIR_cf;
    AGIR_growth_table_output_pe(:,8) = AGIR_cf - AGIR_data(1,:);
    AGIR_emp_growth_table_output_pe(:,8) = emp_comp_old - emp_comp_young;
    AGIR_wage_growth_table_output_pe(:,8) = wage_comp_old - wage_comp_young;
    AGIR_transfer_growth_table_output_pe(:,8) = transfer_comp_old - transfer_comp_young;


  % CHANGE ALL TOGETHER (all mechanisms)
    Parameters2 = Parameters_2004;
    Parameters2.A_s = squeeze(A_s(:,1,2,:));
    Parameters2.g_s = squeeze(g_s(:,:,2,:));
    Parameters2.ttau = squeeze(transfer(:,:,2,:));
    Parameters2.tau = squeeze(transfer(:,:,2,:).*w_s(:,:,2,:));
    Parameters2.N = squeeze(N(1,:,2,:));
    Parameters2.n_growth = squeeze(n_growth(1,:,2,:));
    Parameters2.alpha_s = squeeze(alpha_s(:,:,2,:));
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_s(:,:,2,:));
    Initial_conditions2.relative_exp = squeeze(Omega(:,1,2,:));
    
    Moments = solve_dynamic_partial_eq_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,1,:)), neduc,Nage);


    income_cf_old = sum(squeeze(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1);
    employment_cf_old = squeeze(sum(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) ,1));
    wage_cf_old = squeeze(sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s,1) ./ sum(squeeze(Moments.rho_s(:,4,:) .* Moments.l_s(:,4,:)),1));
    emp_comp_old = (employment_cf_old' - employment_data_old(1,:)).*wage_data_old(1,:)./income_data_old(1,:);
    wage_comp_old = (wage_cf_old - wage_data_old(1,:)).*employment_data_old(2,:)./income_data_old(1,:);
    transfer_comp_old = (sum(squeeze((1-Moments.l_s(:,4,:)).* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s,1) - ...
                            transfer_data_old(1,:))./income_data_old(1,:);
   
    income_cf_young = sum(squeeze(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1);
    employment_cf_young = squeeze(sum(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) ,1));
    wage_cf_young = squeeze(sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s,1)  ./ sum(squeeze(Moments.rho_s(:,1,:) .* Moments.l_s(:,1,:)),1));
    emp_comp_young = (employment_cf_young' - employment_data_young(1,:)).*wage_data_young(1,:)./income_data_young(1,:);
    wage_comp_young = (wage_cf_young - wage_data_young(1,:)).*employment_data_young(2,:)./income_data_young(1,:);
    transfer_comp_young = (sum(squeeze((1-Moments.l_s(:,1,:)).* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s,1) - ...
                            transfer_data_young(1,:))./income_data_young(1,:);


    AGIR_cf = income_cf_old./income_cf_young


    AGIR_table_output_pe(:,9) = AGIR_cf;
    AGIR_growth_table_output_pe(:,9) = AGIR_cf - AGIR_data(1,:);
    AGIR_emp_growth_table_output_pe(:,9) = emp_comp_old - emp_comp_young;
    AGIR_wage_growth_table_output_pe(:,9) = wage_comp_old - wage_comp_young;
    AGIR_transfer_growth_table_output_pe(:,9) = transfer_comp_old - transfer_comp_young;


% calculate GE effects


AGIR_table_output_ge = AGIR_table_output - AGIR_table_output_pe;
AGIR_growth_table_output_ge = AGIR_growth_table_output - AGIR_growth_table_output_pe;
AGIR_emp_growth_table_output_ge = AGIR_emp_growth_table_output - AGIR_emp_growth_table_output_pe;
AGIR_wage_growth_table_output_ge = AGIR_wage_growth_table_output - AGIR_wage_growth_table_output_pe;
AGIR_transfer_growth_table_output_ge = AGIR_transfer_growth_table_output - AGIR_transfer_growth_table_output_pe;


% make table
% first row - PE
% second row - GE effect
% third row - Total effect


AGIR_table_1 = zeros(3,7);
AGIR_table_1(1,:) = AGIR_growth_table_output_pe(2,3:9);
AGIR_table_1(2,:) = AGIR_growth_table_output_ge(2,3:9);
AGIR_table_1(3,:) = AGIR_growth_table_output(2,3:9);


AGIR_table_1_ltx = array2table(round(AGIR_table_1,3,'decimals'), "VariableNames",{'CF - A','CF - g', 'CF - $\tau$',  'CF - ageing', 'CF - old educ', 'CF - $\alpha$', 'CF - all'}, RowNames={'Partial EQ', 'GE effect', 'Total'})
table2latex(AGIR_table_1_ltx, '..//..//Output//Tables//table_ge.tex')


AGIR_table_2 = zeros(3,7);
AGIR_table_2(1,:) = AGIR_emp_growth_table_output_pe(2,3:9);
AGIR_table_2(2,:) = AGIR_emp_growth_table_output_ge(2,3:9);
AGIR_table_2(3,:) = AGIR_emp_growth_table_output(2,3:9);


AGIR_table_2_ltx = array2table(round(AGIR_table_2,3,'decimals'), "VariableNames",{'CF - A','CF - g', 'CF - $\tau$',  'CF - ageing', 'CF - old educ', 'CF - $\alpha$', 'CF - all'}, RowNames={'Partial EQ', 'GE effect', 'Total'})
table2latex(AGIR_table_2_ltx, '..//..//Output//Tables//table_ge_emp.tex')


AGIR_table_3 = zeros(3,7);
AGIR_table_3(1,:) = AGIR_wage_growth_table_output_pe(2,3:9);
AGIR_table_3(2,:) = AGIR_wage_growth_table_output_ge(2,3:9);
AGIR_table_3(3,:) = AGIR_wage_growth_table_output(2,3:9);


AGIR_table_3_ltx = array2table(round(AGIR_table_3,3,'decimals'), "VariableNames",{'CF - A','CF - g', 'CF - $\tau$',  'CF - ageing', 'CF - old educ', 'CF - $\alpha$', 'CF - all'}, RowNames={'Partial EQ', 'GE effect', 'Total'})
table2latex(AGIR_table_3_ltx, '..//..//Output//Tables//table_ge_wage.tex')


AGIR_table_4 = zeros(3,7);
AGIR_table_4(1,:) = AGIR_transfer_growth_table_output_pe(2,3:9);
AGIR_table_4(2,:) = AGIR_transfer_growth_table_output_ge(2,3:9);
AGIR_table_4(3,:) = AGIR_transfer_growth_table_output(2,3:9);


AGIR_table_4_ltx = array2table(round(AGIR_table_4,3,'decimals'), "VariableNames",{'CF - A','CF - g', 'CF - $\tau$',  'CF - ageing', 'CF - old educ', 'CF - $\alpha$', 'CF - all'}, RowNames={'Partial EQ', 'GE effect', 'Total'})
table2latex(AGIR_table_3_ltx, '..//..//Output//Tables//table_ge_transfer.tex')


AGIR_table_1 = zeros(3,7);
AGIR_table_1(1,:) = AGIR_growth_table_output_pe(1,3:9);
AGIR_table_1(2,:) = AGIR_growth_table_output_ge(1,3:9);
AGIR_table_1(3,:) = AGIR_growth_table_output(1,3:9);


AGIR_table_1_ltx = array2table(round(AGIR_table_1,3,'decimals'), "VariableNames",{'CF - A','CF - g', 'CF - $\tau$',  'CF - ageing', 'CF - old educ', 'CF - $\alpha$', 'CF - all'}, RowNames={'Partial EQ', 'GE effect', 'Total'})
table2latex(AGIR_table_1_ltx, '..//..//Output//Tables//table_ge_poor.tex')


AGIR_table_2 = zeros(3,7);
AGIR_table_2(1,:) = AGIR_emp_growth_table_output_pe(1,3:9);
AGIR_table_2(2,:) = AGIR_emp_growth_table_output_ge(1,3:9);
AGIR_table_2(3,:) = AGIR_emp_growth_table_output(1,3:9);


AGIR_table_2_ltx = array2table(round(AGIR_table_2,3,'decimals'), "VariableNames",{'CF - A','CF - g', 'CF - $\tau$',  'CF - ageing', 'CF - old educ', 'CF - $\alpha$', 'CF - all'}, RowNames={'Partial EQ', 'GE effect', 'Total'})
table2latex(AGIR_table_2_ltx, '..//..//Output//Tables//table_ge_emp_poor.tex')


AGIR_table_3 = zeros(3,7);
AGIR_table_3(1,:) = AGIR_wage_growth_table_output_pe(1,3:9);
AGIR_table_3(2,:) = AGIR_wage_growth_table_output_ge(1,3:9);
AGIR_table_3(3,:) = AGIR_wage_growth_table_output(1,3:9);


AGIR_table_3_ltx = array2table(round(AGIR_table_3,3,'decimals'), "VariableNames",{'CF - A','CF - g', 'CF - $\tau$',  'CF - ageing', 'CF - old educ', 'CF - $\alpha$', 'CF - all'}, RowNames={'Partial EQ', 'GE effect', 'Total'})
table2latex(AGIR_table_3_ltx, '..//..//Output//Tables//table_ge_wage_poor.tex')


AGIR_table_4 = zeros(3,7);
AGIR_table_4(1,:) = AGIR_transfer_growth_table_output_pe(1,3:9);
AGIR_table_4(2,:) = AGIR_transfer_growth_table_output_ge(1,3:9);
AGIR_table_4(3,:) = AGIR_transfer_growth_table_output(1,3:9);


AGIR_table_4_ltx = array2table(round(AGIR_table_4,3,'decimals'), "VariableNames",{'CF - A','CF - g', 'CF - $\tau$',  'CF - ageing', 'CF - old educ', 'CF - $\alpha$', 'CF - all'}, RowNames={'Partial EQ', 'GE effect', 'Total'})
table2latex(AGIR_table_3_ltx, '..//..//Output//Tables//table_ge_transfer_poor.tex')












%%
% Prepare the data matrix: Rows are mechanisms, Columns are [Rich_Total, Rich_Empl, Rich_Wage, Poor_Total, Poor_Empl, Poor_Wage]
decomp_table = zeros(8, 8);


% Row 1: Data (2004-2018) - from column 2 ('2018') of each table
decomp_table(1, 1) = AGIR_growth_table_output(2, strcmp(AGIR_growth_table_output_tab.Properties.VariableNames, '2018')); % Rich Total
decomp_table(1, 2) = AGIR_emp_growth_table_output(2, strcmp(AGIR_emp_growth_table_output_tab.Properties.VariableNames, '2018')); % Rich Empl
decomp_table(1, 3) = AGIR_wage_growth_table_output(2, strcmp(AGIR_wage_growth_table_output_tab.Properties.VariableNames, '2018')); % Rich Wage
decomp_table(1, 4) = AGIR_transfer_growth_table_output(2, strcmp(AGIR_transfer_growth_table_output_tab.Properties.VariableNames, '2018')); % Rich Transfer
decomp_table(1, 5) = AGIR_growth_table_output(1, strcmp(AGIR_growth_table_output_tab.Properties.VariableNames, '2018')); % Poor Total
decomp_table(1, 6) = AGIR_emp_growth_table_output(1, strcmp(AGIR_emp_growth_table_output_tab.Properties.VariableNames, '2018')); % Poor Empl
decomp_table(1, 7) = AGIR_wage_growth_table_output(1, strcmp(AGIR_wage_growth_table_output_tab.Properties.VariableNames, '2018')); % Poor Wage
decomp_table(1, 8) = AGIR_transfer_growth_table_output(1, strcmp(AGIR_transfer_growth_table_output_tab.Properties.VariableNames, '2018')); % Rich Transfer


% Row 2: (i) Productivity - CF - A
decomp_table(2, 1) = AGIR_growth_table_output(2, strcmp(AGIR_growth_table_output_tab.Properties.VariableNames, 'CF - A'));
decomp_table(2, 2) = AGIR_emp_growth_table_output(2, strcmp(AGIR_emp_growth_table_output_tab.Properties.VariableNames, 'CF - A'));
decomp_table(2, 3) = AGIR_wage_growth_table_output(2, strcmp(AGIR_wage_growth_table_output_tab.Properties.VariableNames, 'CF - A'));
decomp_table(2, 4) = AGIR_transfer_growth_table_output(2, strcmp(AGIR_transfer_growth_table_output_tab.Properties.VariableNames, 'CF - A'));
decomp_table(2, 5) = AGIR_growth_table_output(1, strcmp(AGIR_growth_table_output_tab.Properties.VariableNames, 'CF - A'));
decomp_table(2, 6) = AGIR_emp_growth_table_output(1, strcmp(AGIR_emp_growth_table_output_tab.Properties.VariableNames, 'CF - A'));
decomp_table(2, 7) = AGIR_wage_growth_table_output(1, strcmp(AGIR_wage_growth_table_output_tab.Properties.VariableNames, 'CF - A'));
decomp_table(2, 8) = AGIR_transfer_growth_table_output(1, strcmp(AGIR_transfer_growth_table_output_tab.Properties.VariableNames, 'CF - A'));


% Row 3: (ii) Returns to exp. - CF - g
decomp_table(3, 1) = AGIR_growth_table_output(2, strcmp(AGIR_growth_table_output_tab.Properties.VariableNames, 'CF - g'));
decomp_table(3, 2) = AGIR_emp_growth_table_output(2, strcmp(AGIR_emp_growth_table_output_tab.Properties.VariableNames, 'CF - g'));
decomp_table(3, 3) = AGIR_wage_growth_table_output(2, strcmp(AGIR_wage_growth_table_output_tab.Properties.VariableNames, 'CF - g'));
decomp_table(3, 4) = AGIR_transfer_growth_table_output(2, strcmp(AGIR_transfer_growth_table_output_tab.Properties.VariableNames, 'CF - g'));
decomp_table(3, 5) = AGIR_growth_table_output(1, strcmp(AGIR_growth_table_output_tab.Properties.VariableNames, 'CF - g'));
decomp_table(3, 6) = AGIR_emp_growth_table_output(1, strcmp(AGIR_emp_growth_table_output_tab.Properties.VariableNames, 'CF - g'));
decomp_table(3, 7) = AGIR_wage_growth_table_output(1, strcmp(AGIR_wage_growth_table_output_tab.Properties.VariableNames, 'CF - g'));
decomp_table(3, 8) = AGIR_transfer_growth_table_output(1, strcmp(AGIR_transfer_growth_table_output_tab.Properties.VariableNames, 'CF - g'));


% Row 4: (iii) Transfers - CF - \tau
decomp_table(4, 1) = AGIR_growth_table_output(2, strcmp(AGIR_growth_table_output_tab.Properties.VariableNames, 'CF - \tau'));
decomp_table(4, 2) = AGIR_emp_growth_table_output(2, strcmp(AGIR_emp_growth_table_output_tab.Properties.VariableNames, 'CF - \tau'));
decomp_table(4, 3) = AGIR_wage_growth_table_output(2, strcmp(AGIR_wage_growth_table_output_tab.Properties.VariableNames, 'CF - \tau'));
decomp_table(4, 4) = AGIR_transfer_growth_table_output(2, strcmp(AGIR_transfer_growth_table_output_tab.Properties.VariableNames, 'CF - \tau'));
decomp_table(4, 5) = AGIR_growth_table_output(1, strcmp(AGIR_growth_table_output_tab.Properties.VariableNames, 'CF - \tau'));
decomp_table(4, 6) = AGIR_emp_growth_table_output(1, strcmp(AGIR_emp_growth_table_output_tab.Properties.VariableNames, 'CF - \tau'));
decomp_table(4, 7) = AGIR_wage_growth_table_output(1, strcmp(AGIR_wage_growth_table_output_tab.Properties.VariableNames, 'CF - \tau'));
decomp_table(4, 8) = AGIR_transfer_growth_table_output(1, strcmp(AGIR_transfer_growth_table_output_tab.Properties.VariableNames, 'CF - \tau'));


% Row 5: (iv) Aging - CF - ageing
decomp_table(5, 1) = AGIR_growth_table_output(2, strcmp(AGIR_growth_table_output_tab.Properties.VariableNames, 'CF - ageing'));
decomp_table(5, 2) = AGIR_emp_growth_table_output(2, strcmp(AGIR_emp_growth_table_output_tab.Properties.VariableNames, 'CF - ageing'));
decomp_table(5, 3) = AGIR_wage_growth_table_output(2, strcmp(AGIR_wage_growth_table_output_tab.Properties.VariableNames, 'CF - ageing'));
decomp_table(5, 4) = AGIR_transfer_growth_table_output(2, strcmp(AGIR_transfer_growth_table_output_tab.Properties.VariableNames, 'CF - ageing'));
decomp_table(5, 5) = AGIR_growth_table_output(1, strcmp(AGIR_growth_table_output_tab.Properties.VariableNames, 'CF - ageing'));
decomp_table(5, 6) = AGIR_emp_growth_table_output(1, strcmp(AGIR_emp_growth_table_output_tab.Properties.VariableNames, 'CF - ageing'));
decomp_table(5, 7) = AGIR_wage_growth_table_output(1, strcmp(AGIR_wage_growth_table_output_tab.Properties.VariableNames, 'CF - ageing'));
decomp_table(5, 8) = AGIR_transfer_growth_table_output(1, strcmp(AGIR_transfer_growth_table_output_tab.Properties.VariableNames, 'CF - ageing'));


% Row 6: (v) Skill congestion - CF - old educ
decomp_table(6, 1) = AGIR_growth_table_output(2, strcmp(AGIR_growth_table_output_tab.Properties.VariableNames, 'CF - old educ'));
decomp_table(6, 2) = AGIR_emp_growth_table_output(2, strcmp(AGIR_emp_growth_table_output_tab.Properties.VariableNames, 'CF - old educ'));
decomp_table(6, 3) = AGIR_wage_growth_table_output(2, strcmp(AGIR_wage_growth_table_output_tab.Properties.VariableNames, 'CF - old educ'));
decomp_table(6, 4) = AGIR_transfer_growth_table_output(2, strcmp(AGIR_transfer_growth_table_output_tab.Properties.VariableNames, 'CF - old educ'));
decomp_table(6, 5) = AGIR_growth_table_output(1, strcmp(AGIR_growth_table_output_tab.Properties.VariableNames, 'CF - old educ'));
decomp_table(6, 6) = AGIR_emp_growth_table_output(1, strcmp(AGIR_emp_growth_table_output_tab.Properties.VariableNames, 'CF - old educ'));
decomp_table(6, 7) = AGIR_wage_growth_table_output(1, strcmp(AGIR_wage_growth_table_output_tab.Properties.VariableNames, 'CF - old educ'));
decomp_table(6, 8) = AGIR_transfer_growth_table_output(1, strcmp(AGIR_transfer_growth_table_output_tab.Properties.VariableNames, 'CF - old educ'));


% Row 7: (vi) Preferences - CF - \alpha
decomp_table(7, 1) = AGIR_growth_table_output(2, strcmp(AGIR_growth_table_output_tab.Properties.VariableNames, 'CF - \alpha'));
decomp_table(7, 2) = AGIR_emp_growth_table_output(2, strcmp(AGIR_emp_growth_table_output_tab.Properties.VariableNames, 'CF - \alpha'));
decomp_table(7, 3) = AGIR_wage_growth_table_output(2, strcmp(AGIR_wage_growth_table_output_tab.Properties.VariableNames, 'CF - \alpha'));
decomp_table(7, 4) = AGIR_transfer_growth_table_output(2, strcmp(AGIR_transfer_growth_table_output_tab.Properties.VariableNames, 'CF - \alpha'));
decomp_table(7, 5) = AGIR_growth_table_output(1, strcmp(AGIR_growth_table_output_tab.Properties.VariableNames, 'CF - \alpha'));
decomp_table(7, 6) = AGIR_emp_growth_table_output(1, strcmp(AGIR_emp_growth_table_output_tab.Properties.VariableNames, 'CF - \alpha'));
decomp_table(7, 7) = AGIR_wage_growth_table_output(1, strcmp(AGIR_wage_growth_table_output_tab.Properties.VariableNames, 'CF - \alpha'));
decomp_table(7, 8) = AGIR_transfer_growth_table_output(1, strcmp(AGIR_transfer_growth_table_output_tab.Properties.VariableNames, 'CF - \alpha'));


% Row 8: All channels - CF - all
decomp_table(8, 1) = AGIR_growth_table_output(2, strcmp(AGIR_growth_table_output_tab.Properties.VariableNames, 'CF - all'));
decomp_table(8, 2) = AGIR_emp_growth_table_output(2, strcmp(AGIR_emp_growth_table_output_tab.Properties.VariableNames, 'CF - all'));
decomp_table(8, 3) = AGIR_wage_growth_table_output(2, strcmp(AGIR_wage_growth_table_output_tab.Properties.VariableNames, 'CF - all'));
decomp_table(8, 4) = AGIR_transfer_growth_table_output(2, strcmp(AGIR_transfer_growth_table_output_tab.Properties.VariableNames, 'CF - all'));
decomp_table(8, 5) = AGIR_growth_table_output(1, strcmp(AGIR_growth_table_output_tab.Properties.VariableNames, 'CF - all'));
decomp_table(8, 6) = AGIR_emp_growth_table_output(1, strcmp(AGIR_emp_growth_table_output_tab.Properties.VariableNames, 'CF - all'));
decomp_table(8, 7) = AGIR_wage_growth_table_output(1, strcmp(AGIR_wage_growth_table_output_tab.Properties.VariableNames, 'CF - all'));
decomp_table(8, 8) = AGIR_transfer_growth_table_output(1, strcmp(AGIR_transfer_growth_table_output_tab.Properties.VariableNames, 'CF - all'));


% Multiply by 100 to convert to percentage points
decomp_table = decomp_table * 100;


% Row names
row_names = {'Data (2004-2018)', '(i) Productivity', '(ii) Returns to exp.', '(iii) Transfers', ...
             '(iv) Aging', '(v) Skill congestion', '(vi) Preferences', 'All channels'};


% Write custom LaTeX table
fid = fopen('..//..//Output//Tables//Table_3.tex', 'w');


fprintf(fid, '\\begin{tabular}{lcccc|cccc}\n');
fprintf(fid, '\\toprule\n');
fprintf(fid, '& \\multicolumn{4}{c|}{Rich Countries} & \\multicolumn{4}{c}{Poor Countries} \\\\\n');
fprintf(fid, '& Total & Empl & Wage & Transfer & Total & Empl & Wage & Transfer \\\\\n');
fprintf(fid, '\\midrule\n');


% Write data rows
for i = 1:length(row_names)
    fprintf(fid, '%s', row_names{i});
    for j = 1:8
        val = decomp_table(i, j);
        if val >= 0
            fprintf(fid, ' & +%.1f', val);
        else
            fprintf(fid, ' & %.1f', val);
        end
    end
    fprintf(fid, ' \\\\\n');
    
    % Add midrule after first row and before last row
    if i == 1 || i == 7
        fprintf(fid, '\\midrule\n');
    end
end


fprintf(fid, '\\bottomrule\n');
fprintf(fid, '\\end{tabular}\n');


fclose(fid);


disp('Table saved to ../../Output/Tables/Table_3.tex');




%% Table GE/PE seconda versione 
% Prepare the data matrix: 7 scenarios x 9 columns
% Columns: [Total_PE, Total_GE, Total_Tot, Empl_PE, Empl_GE, Empl_Tot, Wage_PE, Wage_GE, Wage_Tot]
ge_table_rich = zeros(7, 9);


% For each scenario (columns 3:9 in your original tables correspond to the 7 counterfactuals)
for i = 1:7
    % Total component
    ge_table_rich(i, 1) = AGIR_growth_table_output_pe(2, i+2);      % PE
    ge_table_rich(i, 2) = AGIR_growth_table_output_ge(2, i+2);      % GE effect
    ge_table_rich(i, 3) = AGIR_growth_table_output(2, i+2);         % Total
    
    % Employment component
    ge_table_rich(i, 4) = AGIR_emp_growth_table_output_pe(2, i+2);  % PE
    ge_table_rich(i, 5) = AGIR_emp_growth_table_output_ge(2, i+2);  % GE effect
    ge_table_rich(i, 6) = AGIR_emp_growth_table_output(2, i+2);     % Total
    
    % Wage component
    ge_table_rich(i, 7) = AGIR_wage_growth_table_output_pe(2, i+2); % PE
    ge_table_rich(i, 8) = AGIR_wage_growth_table_output_ge(2, i+2); % GE effect
    ge_table_rich(i, 9) = AGIR_wage_growth_table_output(2, i+2);    % Total
end


% Multiply by 100 for percentage points
ge_table_rich = ge_table_rich * 100;


% Scenario names
scenario_names = {'(i) Productivity', '(ii) Returns to exp.', '(iii) Transfers', ...
                  '(iv) Aging', '(v) Skill congestion', '(vi) Preferences', 'All channels'};


% Write custom LaTeX table for RICH countries
fid = fopen('..//..//Output//Tables//Table_4.tex', 'w');


fprintf(fid, '\\begin{tabular}{lccc|ccc|ccc}\n');
fprintf(fid, '\\toprule\n');
fprintf(fid, '& \\multicolumn{3}{c|}{Total} & \\multicolumn{3}{c|}{Employment} & \\multicolumn{3}{c}{Wage} \\\\\n');
fprintf(fid, '& PE & GE & Total & PE & GE & Total & PE & GE & Total \\\\\n');
fprintf(fid, '\\midrule\n');


% Write data rows
for i = 1:length(scenario_names)
    fprintf(fid, '%s', scenario_names{i});
    for j = 1:9
        val = ge_table_rich(i, j);
        if val >= 0
            fprintf(fid, ' & +%.1f', val);
        else
            fprintf(fid, ' & %.1f', val);
        end
    end
    fprintf(fid, ' \\\\\n');
    
    % Add midrule before last row
    if i == 6
        fprintf(fid, '\\midrule\n');
    end
end


fprintf(fid, '\\bottomrule\n');
fprintf(fid, '\\end{tabular}\n');


fclose(fid);


disp('Rich countries table saved to ../../Output/Tables/Table_4.tex');


% ========== REPEAT FOR POOR COUNTRIES ==========


ge_table_poor = zeros(7, 9);


for i = 1:7
    % Total component
    ge_table_poor(i, 1) = AGIR_growth_table_output_pe(1, i+2);      % PE
    ge_table_poor(i, 2) = AGIR_growth_table_output_ge(1, i+2);      % GE effect
    ge_table_poor(i, 3) = AGIR_growth_table_output(1, i+2);         % Total
    
    % Employment component
    ge_table_poor(i, 4) = AGIR_emp_growth_table_output_pe(1, i+2);  % PE
    ge_table_poor(i, 5) = AGIR_emp_growth_table_output_ge(1, i+2);  % GE effect
    ge_table_poor(i, 6) = AGIR_emp_growth_table_output(1, i+2);     % Total
    
    % Wage component
    ge_table_poor(i, 7) = AGIR_wage_growth_table_output_pe(1, i+2); % PE
    ge_table_poor(i, 8) = AGIR_wage_growth_table_output_ge(1, i+2); % GE effect
    ge_table_poor(i, 9) = AGIR_wage_growth_table_output(1, i+2);    % Total
end


% Multiply by 100 for percentage points
ge_table_poor = ge_table_poor * 100;


% Write custom LaTeX table for POOR countries
fid = fopen('..//..//Output//Tables//table_ge_poor.tex', 'w');


fprintf(fid, '\\begin{tabular}{lccc|ccc|ccc}\n');
fprintf(fid, '\\toprule\n');
fprintf(fid, '& \\multicolumn{3}{c|}{Total} & \\multicolumn{3}{c|}{Employment} & \\multicolumn{3}{c}{Wage} \\\\\n');
fprintf(fid, '& PE & GE & Total & PE & GE & Total & PE & GE & Total \\\\\n');
fprintf(fid, '\\midrule\n');


% Write data rows
for i = 1:length(scenario_names)
    fprintf(fid, '%s', scenario_names{i});
    for j = 1:9
        val = ge_table_poor(i, j);
        if val >= 0
            fprintf(fid, ' & +%.1f', val);
        else
            fprintf(fid, ' & %.1f', val);
        end
    end
    fprintf(fid, ' \\\\\n');
    
    % Add midrule before last row
    if i == 6
        fprintf(fid, '\\midrule\n');
    end
end


fprintf(fid, '\\bottomrule\n');
fprintf(fid, '\\end{tabular}\n');


fclose(fid);


disp('Poor countries table saved to ../../Output/Tables/table_ge_poor.tex');

%% LIFETIME INCOME COUNTERFACTUALS

% To calculate lifetime income, we assume education stays fixed at the
% level of the young generation but prices change according to supply and
% demand. The reason is that current generations acquired specific levels
% of education with expectations over future parameters we do not observe.
% Hence, a full-GE approach to calculate the young's lifetime income
% correctly would need to account for changes in incomes and parameters
% that may not necessarily be consistent with the initial expectations of
% the agents.

income_profile = zeros(Nage, 6, ncountries,Nage);
employment_profile = zeros(Nage, 6, ncountries,Nage);
wage_profile = zeros(Nage, 6, ncountries,Nage);

% DATA - 2004

for j=1:5
    Parameters2 = Parameters_2004;
    Initial_conditions2 = Initial_conditions;
    if(j==1)
        Initial_conditions2.rho = squeeze(rho_s(:,:,1,:));
        educ_fix=0;
    else
        old_rho = Moments.rho_s;
        Initial_conditions2.rho(:,2:5,:) = old_rho(:,1:4,:);
        Initial_conditions2.rho(:,1,:) = old_rho(:,1,:);
        educ_fix=1;
    end
    Initial_conditions2.relative_exp = squeeze(Omega(:,1,1,:));
    
    Moments = solve_dynamic_eq_transfer_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,1,:)), neduc,Nage,educ_fix);

    Initial_conditions2.rho = Moments.rho_s;

    for i=1:5
        income_profile(i,1,:,j) = sum(squeeze(Moments.l_s(:,i,:) .* Moments.rho_s(:,i,:) .* (1+Parameters2.g_s(:,i,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,i,:)).* Moments.rho_s(:,i,:) .* Moments.ttau(:,i,:)) .* Moments.w_s,1);
        employment_profile(i,1,:,j) = squeeze(sum(Moments.l_s(:,i,:) .* Moments.rho_s(:,i,:) ,1));
        wage_profile(i,1,:,j)= squeeze(sum(squeeze(Moments.rho_s(:,i,:) .* (1+Parameters2.g_s(:,i,:))) .* Moments.w_s,1));
    end
end

% DATA - 2018

for j=1:5
    Parameters2 = Parameters_2018;
    Initial_conditions2 = Initial_conditions_2018;
    if(j==1)
        Initial_conditions2.rho = squeeze(rho_s(:,:,2,:));
        educ_fix=0;
    else
        old_rho = Moments.rho_s;
        Initial_conditions2.rho(:,2:5,:) = old_rho(:,1:4,:);
        Initial_conditions2.rho(:,1,:) = old_rho(:,1,:);
        educ_fix=1;
    end
    Initial_conditions2.relative_exp = squeeze(Omega(:,1,2,:));
    
    Moments = solve_dynamic_eq_transfer_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,2,:)), neduc,Nage,educ_fix);

    Initial_conditions2.rho = Moments.rho_s;

    for i=1:5
        income_profile(i,2,:,j) = sum(squeeze(Moments.l_s(:,i,:) .* Moments.rho_s(:,i,:) .* (1+Parameters2.g_s(:,i,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,i,:)).* Moments.rho_s(:,i,:) .* Moments.ttau(:,i,:)) .* Moments.w_s,1);
        employment_profile(i,2,:,j) = squeeze(sum(Moments.l_s(:,i,:) .* Moments.rho_s(:,i,:) ,1));
        wage_profile(i,2,:,j)= squeeze(sum(squeeze(Moments.rho_s(:,i,:) .* (1+Parameters2.g_s(:,i,:))) .* Moments.w_s,1));
    end
end


% COUNTERFACTUAL - TFP

for j=1:5
    Parameters2 = Parameters_2004;
    Parameters2.A_s = squeeze(A_s(:,1,2,:));
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.relative_exp = squeeze(Omega(:,1,1,:));

    if(j==1)
        Initial_conditions2.rho = squeeze(rho_s(:,:,1,:));
        educ_fix=0;
    else
        old_rho = Moments.rho_s;
        Initial_conditions2.rho(:,2:5,:) = old_rho(:,1:4,:);
        Initial_conditions2.rho(:,1,:) = old_rho(:,1,:);
        educ_fix=1;
    end
    
    Moments = solve_dynamic_eq_transfer_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,2,:)), neduc,Nage,educ_fix);

    Initial_conditions2.rho = Moments.rho_s;

    for i=1:5
        income_profile(i,3,:,j) = sum(squeeze(Moments.l_s(:,i,:) .* Moments.rho_s(:,i,:) .* (1+Parameters2.g_s(:,i,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,i,:)).* Moments.rho_s(:,i,:) .* Moments.ttau(:,i,:)) .* Moments.w_s,1);
        employment_profile(i,3,:,j) = squeeze(sum(Moments.l_s(:,i,:) .* Moments.rho_s(:,i,:) ,1));
        wage_profile(i,3,:,j)= squeeze(sum(squeeze(Moments.rho_s(:,i,:) .* (1+Parameters2.g_s(:,i,:))) .* Moments.w_s,1));
    end
end


% COUNTERFACTUAL - RETURN TO EXPERIENCE

for j=1:5
    Parameters2 = Parameters_2004;
    Parameters2.g_s = squeeze(g_s(:,:,2,:));
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.relative_exp = squeeze(Omega(:,1,1,:));

    if(j==1)
        Initial_conditions2.rho = squeeze(rho_s(:,:,1,:));
        educ_fix=0;
    else
        old_rho = Moments.rho_s;
        Initial_conditions2.rho(:,2:5,:) = old_rho(:,1:4,:);
        Initial_conditions2.rho(:,1,:) = old_rho(:,1,:);
        educ_fix=1;
    end
    
    
    Moments = solve_dynamic_eq_transfer_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,2,:)), neduc,Nage,educ_fix);

    Initial_conditions2.rho = Moments.rho_s;

    for i=1:5
        income_profile(i,4,:,j) = sum(squeeze(Moments.l_s(:,i,:) .* Moments.rho_s(:,i,:) .* (1+Parameters2.g_s(:,i,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,i,:)).* Moments.rho_s(:,i,:) .* Moments.ttau(:,i,:)) .* Moments.w_s,1);
        employment_profile(i,4,:,j) = squeeze(sum(Moments.l_s(:,i,:) .* Moments.rho_s(:,i,:) ,1));
        wage_profile(i,4,:,j)= squeeze(sum(squeeze(Moments.rho_s(:,i,:) .* (1+Parameters2.g_s(:,i,:))) .* Moments.w_s,1));
    end
end


% COUNTERFACTUAL - SKILL CONGESTION

for j=1:5
    Parameters2 = Parameters_2004;
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_s(:,:,2,:));
    Initial_conditions2.relative_exp = squeeze(Omega(:,1,2,:));

    if(j==1)
        Initial_conditions2.rho = squeeze(rho_s(:,:,2,:));
        educ_fix=0;
    else
        old_rho = Moments.rho_s;
        Initial_conditions2.rho(:,2:5,:) = old_rho(:,1:4,:);
        Initial_conditions2.rho(:,1,:) = old_rho(:,1,:);
        educ_fix=1;
    end
    
    Moments = solve_dynamic_eq_transfer_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,2,:)), neduc,Nage,educ_fix);

    Initial_conditions2.rho = Moments.rho_s;

    for i=1:5
        income_profile(i,5,:,j) = sum(squeeze(Moments.l_s(:,i,:) .* Moments.rho_s(:,i,:) .* (1+Parameters2.g_s(:,i,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,i,:)).* Moments.rho_s(:,i,:) .* Moments.ttau(:,i,:)) .* Moments.w_s,1);
        employment_profile(i,5,:,j) = squeeze(sum(Moments.l_s(:,i,:) .* Moments.rho_s(:,i,:) ,1));
        wage_profile(i,5,:,j)= squeeze(sum(squeeze(Moments.rho_s(:,i,:) .* (1+Parameters2.g_s(:,i,:))) .* Moments.w_s,1));
    end
end

% COUNTERFACTUAL - PREFERENCES

for j=1:5
    Parameters2 = Parameters_2004;
    Parameters2.alpha_s = squeeze(alpha_s(:,:,2,:));
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.relative_exp = squeeze(Omega(:,1,1,:));

    if(j==1)
        Initial_conditions2.rho = squeeze(rho_s(:,:,1,:));
        educ_fix=0;
    else
        old_rho = Initial_conditions2.rho;
        Initial_conditions2.rho(:,2:5,:) = old_rho(:,1:4,:);
        educ_fix=1;
    end
    
    Moments = solve_dynamic_eq_transfer_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,2,:)), neduc,Nage,educ_fix);

    Initial_conditions2.rho = Moments.rho_s;

    for i=1:5
        income_profile(i,6,:,j) = sum(squeeze(Moments.l_s(:,i,:) .* Moments.rho_s(:,i,:) .* (1+Parameters2.g_s(:,i,:))) .* Moments.w_s  ...
                            + squeeze((1-Moments.l_s(:,i,:)).* Moments.rho_s(:,i,:) .* Moments.ttau(:,i,:)) .* Moments.w_s,1);
        employment_profile(i,6,:,j) = squeeze(sum(Moments.l_s(:,i,:) .* Moments.rho_s(:,i,:) ,1));
        wage_profile(i,6,:,j)= squeeze(sum(squeeze(Moments.rho_s(:,i,:) .* (1+Parameters2.g_s(:,i,:))) .* Moments.w_s,1));
    end
end

%% Calculate metrics for each counterfactual - FIRST 4 AGE GROUPS ONLY

cf_names = {
    '2004 - Data'
    '2018 - Data';
    'TFP'
    'Return to Experience';
    'Skill Congestion';
    'Preference'
};

cf_indices = size(income_profile,2);
% Preallocate arrays
AGIR_values = zeros(length(cf_indices), 2);
avg_lifetime_income = zeros(length(cf_indices), 2);
avg_lifetime_wage = zeros(length(cf_indices), 2);
avg_lifetime_employment = zeros(length(cf_indices), 2);
std_lifetime_income = zeros(length(cf_indices), 2);
income_cf = zeros(Nage,1);
wage_cf = zeros(Nage,1);
employment_cf = zeros(Nage,1);

cf_short_names=cf_names;

for country_idx = 1:ncountries
    for i = 1:cf_indices
        cf_idx = i;
        
        % Get income profile for this counterfactual - FIRST 4 AGE GROUPS ONLY
        for j=1:Nage
            income_cf(j) = income_profile(j, cf_idx, country_idx,j);
            wage_cf(j) = wage_profile(j, cf_idx, country_idx,j);
            employment_cf(j) = employment_profile(j, cf_idx, country_idx,j);
        end
        
        % AGIR: Ratio of oldest (55-64) to youngest (25-34) income
        AGIR_values(i,country_idx) = income_profile(4, cf_idx, country_idx,1)/income_profile(1, cf_idx, country_idx,1);
        
        % Average lifetime income (mean across first 4 age groups)
        avg_lifetime_income(i,country_idx) = mean(income_cf);
        
        % Average lifetime wage
        avg_lifetime_wage(i,country_idx) = mean(wage_cf);
    
        % Average lifetime employment
        avg_lifetime_employment(i,country_idx) = mean(employment_cf);
    end
end

%% Write custom LaTeX table
fid = fopen('..//..//Output//Tables//Table_5.tex', 'w');


fprintf(fid, '\\begin{tabular}{l cccc cccc}\n');
fprintf(fid, '\\toprule\n');
fprintf(fid, '& \\multicolumn{4}{c}{\\textbf{Rich Countries}} & \\multicolumn{4}{c}{\\textbf{Poor Countries}} \\\\\n');
fprintf(fid, '\\cmidrule(lr){2-5} \\cmidrule(lr){6-9}\n');
fprintf(fid, '& AGIR & Lifetime & Lifetime & Lifetime & AGIR & Lifetime & Lifetime & Lifetime   \\\\\n');
fprintf(fid, '& & Income & Wage & Employment &  & Income & Wage & Employment  \\\\\n');
fprintf(fid, '\\midrule\n');


% Write data rows
for i = 1:cf_indices
    fprintf(fid, '%s', cf_names{i});
    fprintf(fid, ' & %.2f', AGIR_values(i,2));
    fprintf(fid, ' & %.2f', avg_lifetime_income(i,2));
    fprintf(fid, ' & %.2f', avg_lifetime_wage(i,2));
    fprintf(fid, ' & %.2f', avg_lifetime_employment(i,2));
    fprintf(fid, ' & %.2f', AGIR_values(i,1));
    fprintf(fid, ' & %.2f', avg_lifetime_income(i,1));
    fprintf(fid, ' & %.2f', avg_lifetime_wage(i,1));
    fprintf(fid, ' & %.2f', avg_lifetime_employment(i,1));
    fprintf(fid, ' \\\\\n');
    
    % Add midrule after first row and before last row
    if i == 2
        fprintf(fid, '\\midrule\n');
    end
end


fprintf(fid, '\\bottomrule\n');
fprintf(fid, '\\end{tabular}\n');


fclose(fid);


disp('Table saved to ../../Output/Tables/Table_5.tex');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% FIGURES


close all

FontSize_labels= 8; 

% Define age group labels - FIRST 4 ONLY
age_groups = 1:5;
% age_labels = {'25-34', '35-44', '45-54', '55-64','65+'};
age_labels = {'1 (25-34)', '2 (35-44)', '3 (45-54)', '4 (55-64)','5 (65-74)'};

% Counterfactual indices and names - ADDED CF2 (2018-Data)
cf_names = {
    '2004 - Data'
    '2018 - Data';
    'TFP'
    'Return to Experience';
    'Skill Congestion';
    'Preference'
};

% Color scheme for the five counterfactuals
colors = {
    [0, 0, 0];                % black - 2004 data
    [0.5, 0.5, 0.5];         % gray - 2018 data
    [0, 0.4470, 0.7410];      % Blue - CF4
    [0, 0.4470, 0.7410];      % Blue - CF4
    [0.8500, 0.3250, 0.0980]; % Orange - CF7
    [0.4660, 0.6740, 0.1880]  % Green - CF8
};


colors = num2cell(lines(6), 2);
colors{1} = [0 0 0];       % Force black
colors{2} = [0.5 0.5 0.5]; % Force gray


% Line styles
line_styles = {'-', '-', '--', ':', '-.'};

line_styles = {'-', '--', ':', '-.', '-', '--'};
markers     = {'none', 'none', 'd', 'x', 'o', 's'};
line_widths = [2, 2, 2, 2, 2, 2];


%% Lifecycle income profiles

% Create figure
%figure('Position', [100, 100, 1400, 500])
clear figure
figure = figure('PaperUnits','centimeters','PaperType','<custom>',...
        'PaperSize',[20 12],...
        'Color',[1 1 1]);
    set(figure,'Units','centimeters','OuterPosition',[0,0,17,9],'Resize','off')

% Plot for the rich
country_idx = 2;
subplot(1,2,1)
hold on


for i = 1:cf_indices
    cf_idx = i;
    % income_profile dimensions: (age, counterfactual, country)
    % Extract first 4 age groups only
    for j=1:Nage
        income_cf(j) = income_profile(j, cf_idx, country_idx,j);
    end
    
    plot(age_groups, income_cf(1:5), 'Color', colors{i}, 'LineWidth', line_widths(i), ...
         'LineStyle', line_styles{i}, 'Marker',markers{i} , 'MarkerSize', 2, ...
         'MarkerFaceColor', colors{i}, 'DisplayName', cf_names{i});
end

hold off
set(gca, 'XTick', age_groups, 'XTickLabel', age_labels, 'FontSize', FontSize_labels)
xlabel('Age', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
ylabel('Income', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
title('(a) Rich Countries', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
ylim([min(income_profile(:, :, country_idx,:),[],'all')*0.95,max(income_profile(:, :, country_idx,:),[],'all')*1.05])
%legend('Location', 'northwest', 'FontSize', 3)
grid on
box on

% Subplot 2: incomes
subplot(1,2,2)
hold on

% Plot for the poor
country_idx=1;
for i = 1:cf_indices
    cf_idx = i;
    % wage_profile dimensions: (age, counterfactual, country)
    % Extract first 4 age groups only
    for j=1:Nage
        income_cf(j) = income_profile(j, cf_idx, country_idx,j);
    end
    
    plot(age_groups, income_cf(1:5), 'Color', colors{i}, 'LineWidth', line_widths(i), ...
         'LineStyle', line_styles{i}, 'Marker',markers{i}', 'MarkerSize', 2, ...
         'MarkerFaceColor', colors{i}, 'DisplayName', cf_names{i});
end

hold off
set(gca, 'XTick', age_groups, 'XTickLabel', age_labels, 'FontSize', FontSize_labels)
xlabel('Age', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
ylabel('Wage', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
title('(b) Poorer countries', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
legend('Location', 'southeast', 'FontSize', 6)
ylim([min(income_profile(:, :, country_idx,:),[],'all')*0.5,max(income_profile(:, :, country_idx,:),[],'all')*1.05])
grid on
box on

saveas(gcf, '../../Output/Figures/Figure_8.pdf')
system('pdfcrop ../../Output/Figures/Figure_8.pdf ../../Output/Figures/Figure_8.pdf');


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% RE-ESTIMATE MODEL WITH PREFERENCES SET TO EQUAL THE 2004 VALUE OF THE YOUNG. COMPARE WITH BASELINE WAGES, EMPLOYMENT, AGIR, ...

alpha_counter = repmat(alpha_s(:,1,1,:), 1,Nage,1,1);

Parameters_2004.alpha_s = squeeze(alpha_s(:,:,1,:));
Parameters_2004.g_s = squeeze(g_s(:,:,1,:));
Parameters_2004.A_s = squeeze(A_s(:,1,1,:));
Parameters_2004.kappa_s = squeeze(kappa_s(:,1,1,:));
Parameters_2004.b = b;
Parameters_2004.N = squeeze(N(1,:,1,:));
Parameter_2004.n_growth = squeeze(n_growth(1,:,1,:));
Parameters_2004.theta = theta;
Parameters_2004.beta=1;
Parameters_2004.ttau = squeeze(transfer(:,:,1,:));
Parameters_2004.tau = squeeze(transfer(:,:,1,:).*w_s(:,:,1,:));


Initial_conditions_2004.rho = squeeze(rho_s(:,:,1,:));
Initial_conditions_2004.relative_exp = squeeze(Omega(:,1,1,:));


% declare tables
AGIR_table_output = zeros(2,9);
AGIR_growth_table_output = zeros(2,9);
AGIR_emp_growth_table_output = zeros(2,9);
AGIR_wage_growth_table_output = zeros(2,9);
AGIR_transfer_growth_table_output = zeros(2,9);

income_data = squeeze(sum(rho_s .* l_s .*  w_s .* (1+g_s) ...
                            + rho_s .* (1-l_s) .* w_s .* transfer,1));
employment_data = squeeze(sum(l_s .* rho_s,1));
wage_data = squeeze(sum(rho_s .* l_s .* w_s .* (1+g_s),1)./sum(rho_s .* l_s,1));
emp_comp = squeeze((employment_data(:,2,:) - employment_data(:,1,:)).*wage_data(:,1,:)./income_data(:,1,:));
wage_comp = squeeze((wage_data(:,2,:) - wage_data(:,1,:)).*employment_data(:,2,:)./income_data(:,1,:));
transfer_data = squeeze(sum(rho_s .* (1-l_s) .*  w_s .* transfer ,1));
transfer_comp = squeeze((transfer_data(:,2,:) - transfer_data(:,1,:))./income_data(:,1,:));


 % CHANGE LABOR PREFERENCE (alpha) ONLY
    Parameters2 = Parameters_2004;
    Parameters2.alpha_s = squeeze(alpha_counter);
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_s(:,:,1,:));
    Initial_conditions2.relative_exp = squeeze(Omega(:,1,1,:));
    
    Moments = solve_dynamic_eq_transfer_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,1,:)), neduc,Nage);

    wages = permute(repmat(Moments.w_s,1,1,Nage), [1 3 2]);

    income_cf = squeeze(sum(Moments.rho_s .* Moments.l_s .*  wages .* (1+Parameters2.g_s) ...
                            + Moments.rho_s .* (1-Moments.l_s) .* wages .* Moments.ttau,1));
    employment_cf = squeeze(sum(Moments.l_s .* Moments.rho_s,1));

    Parameters2 = Parameters_2018;
    Parameters2.alpha_s = squeeze(alpha_counter);
    Initial_conditions2 = Initial_conditions;
    Initial_conditions2.rho = squeeze(rho_s(:,:,2,:));
    Initial_conditions2.relative_exp = squeeze(Omega(:,1,2,:));
    
    Moments = solve_dynamic_eq_transfer_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,2,:)), neduc,Nage);

    wages = permute(repmat(Moments.w_s,1,1,Nage), [1 3 2]);

    income_cf2018 = squeeze(sum(Moments.rho_s .* Moments.l_s .*  wages .* (1+Parameters2.g_s) ...
                            + Moments.rho_s .* (1-Moments.l_s) .* wages .* Moments.ttau,1));
    employment_cf2018 = squeeze(sum(Moments.l_s .* Moments.rho_s,1));

    % now plot relative incomes and employment


%% RICH COUNTRIES - Combined Figure
%figure('Position', [100, 100, 1400, 500])
clear figure
figure = figure('PaperUnits','centimeters','PaperType','<custom>',...
        'PaperSize',[20 9],...
        'Color',[1 1 1]);
    set(figure,'Units','centimeters','OuterPosition',[0,0,17,7],'Resize','off')


country_idx = 2; % Rich countries

% Panel 1: Incomes
subplot(1,2,1)
hold on
p1 = plot(age_groups, squeeze(income_data(:,1,country_idx)/income_data(1,1,country_idx)), '-o', 'Color', color_high_2004, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_high_2004, ...
    'DisplayName', 'Data, 2004');
p2 = plot(age_groups, squeeze(income_cf(:,country_idx)/income_data(1,1,country_idx)), '-s', 'Color', color_low_2004, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_low_2004, ...
    'DisplayName', 'Counterfactual, 2004');
p3 = plot(age_groups, squeeze(squeeze(income_data(:,2,country_idx)/income_data(1,2,country_idx))), '--o', 'Color', color_high_2018, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_high_2018, ...
    'DisplayName', 'Data, 2018');
p4 = plot(age_groups, squeeze(income_cf2018(:,country_idx)/income_data(1,2,country_idx)), '--s', 'Color', color_low_2018, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_low_2018, ...
    'DisplayName', 'Counterfactual, 2018');
hold off
set(gca, 'XTick', age_groups, 'XTickLabel', age_labels, 'FontSize', FontSize_labels-2)
xlabel('Age', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
ylabel('Income (relative to age 1)', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
title('(a) Income', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
legend([p1, p2, p3, p4], 'Location', 'southwest', 'FontSize', 6)
grid on
box on


% Panel 2: Employment
subplot(1,2,2)
hold on
plot(age_groups, squeeze(employment_data(:,1,country_idx)), '-o', 'Color', color_high_2004, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_high_2004, ...
    'DisplayName', 'Data, 2004')
plot(age_groups, squeeze(employment_cf(:,country_idx)), '-s', 'Color', color_low_2004, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_low_2004, ...
    'DisplayName', 'Counterfactual, 2004')
plot(age_groups, squeeze(employment_data(:,2,country_idx)), '--o', 'Color', color_high_2018, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_high_2018, ...
    'DisplayName', 'Data, 2018')
plot(age_groups, squeeze(employment_cf2018(:,country_idx)), '--s', 'Color', color_low_2018, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_low_2018, ...
    'DisplayName', 'Counterfactual, 2018')
hold off
set(gca, 'XTick', age_groups, 'XTickLabel', age_labels, 'FontSize', FontSize_labels-2)
xlabel('Age', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
ylabel('Employment rate', 'FontSize',FontSize_labels, 'FontWeight', 'bold')
title('(b) Employment', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
%legend('Location', 'best', 'FontSize', 4)
grid on
box on


%sgtitle('Lifecycle Profiles of Estimated Parameters: Rich Countries', 'FontSize', 15, 'FontWeight', 'bold')


% Save
saveas(gcf, '../../Output/Figures/validation.pdf')
system('pdfcrop ../../Output/Figures/validation.pdf ../../Output/Figures/validation.pdf');

%% POOR COUNTRIES - Combined Figure
%figure('Position', [100, 100, 1400, 500])
clear figure
figure = figure('PaperUnits','centimeters','PaperType','<custom>',...
        'PaperSize',[20 9],...
        'Color',[1 1 1]);
    set(figure,'Units','centimeters','OuterPosition',[0,0,17,7],'Resize','off')


country_idx = 1; % Poor countries

% Panel 1: Incomes
subplot(1,2,1)
hold on
p1 = plot(age_groups, squeeze(income_data(:,1,country_idx)/income_data(1,1,country_idx)), '-o', 'Color', color_high_2004, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_high_2004, ...
    'DisplayName', 'Data, 2004');
p2 = plot(age_groups, squeeze(income_cf(:,country_idx)/income_data(1,1,country_idx)), '-s', 'Color', color_low_2004, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_low_2004, ...
    'DisplayName', 'Counterfactual, 2004');
p3 = plot(age_groups, squeeze(squeeze(income_data(:,2,country_idx)/income_data(1,2,country_idx))), '--o', 'Color', color_high_2018, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_high_2018, ...
    'DisplayName', 'Data, 2018');
p4 = plot(age_groups, squeeze(income_cf2018(:,country_idx)/income_data(1,2,country_idx)), '--s', 'Color', color_low_2018, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_low_2018, ...
    'DisplayName', 'Counterfactual, 2018');
hold off
set(gca, 'XTick', age_groups, 'XTickLabel', age_labels, 'FontSize', FontSize_labels-2)
xlabel('Age', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
ylabel('Income (relative to age 1)', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
title('(a) Income', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
legend([p1, p2, p3, p4], 'Location', 'southwest', 'FontSize', 6)
grid on
box on


% Panel 2: Employment
subplot(1,2,2)
hold on
plot(age_groups, squeeze(employment_data(:,1,country_idx)), '-o', 'Color', color_high_2004, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_high_2004, ...
    'DisplayName', 'Data, 2004')
plot(age_groups, squeeze(employment_cf(:,country_idx)), '-s', 'Color', color_low_2004, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_low_2004, ...
    'DisplayName', 'Counterfactual, 2004')
plot(age_groups, squeeze(employment_data(:,2,country_idx)), '--o', 'Color', color_high_2018, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_high_2018, ...
    'DisplayName', 'Data, 2018')
plot(age_groups, squeeze(employment_cf2018(:,country_idx)), '--s', 'Color', color_low_2018, ...
    'LineWidth', 1, 'MarkerSize', 5, 'MarkerFaceColor', color_low_2018, ...
    'DisplayName', 'Counterfactual, 2018')
hold off
set(gca, 'XTick', age_groups, 'XTickLabel', age_labels, 'FontSize', FontSize_labels-2)
xlabel('Age', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
ylabel('Employment rate', 'FontSize',FontSize_labels, 'FontWeight', 'bold')
title('(b) Employment', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
%legend('Location', 'best', 'FontSize', 4)
grid on
box on


%sgtitle('Lifecycle Profiles of Estimated Parameters: Rich Countries', 'FontSize', 15, 'FontWeight', 'bold')


% Save
saveas(gcf, '../../Output/Figures/validation2.pdf')
system('pdfcrop ../../Output/Figures/validation2.pdf ../../Output/Figures/validation2.pdf');

% =========================================================================
% AGIR DECOMPOSITION TABLE  ->  Output/Tables/AGIR_decomp_model.tex
%
% Decomposes the AGIR (in levels, per period) into:
%   Neutral AGIR   - g_s = 0, transfers equalized to youngest age group,
%                    education distribution uniform (= age-group-1, 2004)
%   Education gap  - adds back age-varying education distributions
%   Return to age  - adds back actual g_s (seniority premium)
%   Transfer gap   - adds back actual age-varying ttau (net of seniority)
%   Total          - all channels active simultaneously
%
% Conventions: country 1 = poor, country 2 = rich (matches paper).
% Young = age group 1 (25-34), Old = age group 4 (55-64).
% All counterfactuals evaluate at 2018 wages (squeeze(w_s(:,1,2,:))).
% =========================================================================

% Reference distributions (age-group-1, 2004) used as neutral baseline
rho_neutral  = permute(repmat(squeeze(rho_s(:,1,1,:)),  1, 1, Nage), [1 3 2]);  % (neduc,Nage,ncountries)
ttau_neut_04 = permute(repmat(squeeze(transfer(:,1,1,:)), 1, 1, Nage), [1 3 2]); % (neduc,Nage,ncountries)
ttau_neut_18 = permute(repmat(squeeze(transfer(:,1,2,:)), 1, 1, Nage), [1 3 2]); % (neduc,Nage,ncountries)

% ----- NEUTRAL, 2004 -------------------------------------------------------
Parameters2              = Parameters_2004;
Parameters2.g_s          = zeros(neduc, Nage, ncountries);
Parameters2.ttau         = ttau_neut_04;
Parameters2.tau          = ttau_neut_04 .* squeeze(w_s(:,:,1,:));
Initial_conditions2      = Initial_conditions;
Initial_conditions2.rho  = rho_neutral;
Initial_conditions2.relative_exp = squeeze(Omega(:,1,1,:));
Moments = solve_dynamic_eq_transfer_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,2,:)), neduc, Nage);
income_cf_old   = sum(squeeze(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s ...
                    + squeeze((1-Moments.l_s(:,4,:)) .* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s, 1);
income_cf_young = sum(squeeze(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s ...
                    + squeeze((1-Moments.l_s(:,1,:)) .* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s, 1);
AGIR_neutral_2004 = income_cf_old ./ income_cf_young;

% ----- NEUTRAL, 2018 -------------------------------------------------------
Parameters2              = Parameters_2018;
Parameters2.g_s          = zeros(neduc, Nage, ncountries);
Parameters2.ttau         = ttau_neut_18;
Parameters2.tau          = ttau_neut_18 .* squeeze(w_s(:,:,2,:));
Initial_conditions2      = Initial_conditions;
Initial_conditions2.rho  = rho_neutral;
Initial_conditions2.relative_exp = squeeze(Omega(:,1,2,:));
Moments = solve_dynamic_eq_transfer_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,2,:)), neduc, Nage);
income_cf_old   = sum(squeeze(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s ...
                    + squeeze((1-Moments.l_s(:,4,:)) .* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s, 1);
income_cf_young = sum(squeeze(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s ...
                    + squeeze((1-Moments.l_s(:,1,:)) .* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s, 1);
AGIR_neutral_2018 = income_cf_old ./ income_cf_young;

% ----- EDUCATION GAP, 2004 ------------------------------------------------
Parameters2              = Parameters_2004;
Parameters2.g_s          = zeros(neduc, Nage, ncountries);
Parameters2.ttau         = ttau_neut_04;
Parameters2.tau          = ttau_neut_04 .* squeeze(w_s(:,:,1,:));
Initial_conditions2      = Initial_conditions;
Initial_conditions2.rho  = squeeze(rho_s(:,:,1,:));
Initial_conditions2.relative_exp = squeeze(Omega(:,1,1,:));
Moments = solve_dynamic_eq_transfer_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,2,:)), neduc, Nage);
income_cf_old   = sum(squeeze(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s ...
                    + squeeze((1-Moments.l_s(:,4,:)) .* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s, 1);
income_cf_young = sum(squeeze(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s ...
                    + squeeze((1-Moments.l_s(:,1,:)) .* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s, 1);
AGIR_educ_2004 = income_cf_old ./ income_cf_young - AGIR_neutral_2004;

% ----- EDUCATION GAP, 2018 ------------------------------------------------
Parameters2              = Parameters_2018;
Parameters2.g_s          = zeros(neduc, Nage, ncountries);
Parameters2.ttau         = ttau_neut_18;
Parameters2.tau          = ttau_neut_18 .* squeeze(w_s(:,:,2,:));
Initial_conditions2      = Initial_conditions;
Initial_conditions2.rho  = squeeze(rho_s(:,:,2,:));
Initial_conditions2.relative_exp = squeeze(Omega(:,1,2,:));
Moments = solve_dynamic_eq_transfer_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,2,:)), neduc, Nage);
income_cf_old   = sum(squeeze(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s ...
                    + squeeze((1-Moments.l_s(:,4,:)) .* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s, 1);
income_cf_young = sum(squeeze(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s ...
                    + squeeze((1-Moments.l_s(:,1,:)) .* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s, 1);
AGIR_educ_2018 = income_cf_old ./ income_cf_young - AGIR_neutral_2018;

% ----- RETURN TO AGE, 2004 ------------------------------------------------
Parameters2              = Parameters_2004;
Parameters2.ttau         = ttau_neut_04;
Parameters2.tau          = ttau_neut_04 .* squeeze(w_s(:,:,1,:));
Initial_conditions2      = Initial_conditions;
Initial_conditions2.rho  = rho_neutral;
Initial_conditions2.relative_exp = squeeze(Omega(:,1,1,:));
Moments = solve_dynamic_eq_transfer_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,2,:)), neduc, Nage);
income_cf_old   = sum(squeeze(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s ...
                    + squeeze((1-Moments.l_s(:,4,:)) .* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s, 1);
income_cf_young = sum(squeeze(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s ...
                    + squeeze((1-Moments.l_s(:,1,:)) .* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s, 1);
AGIR_g_2004 = income_cf_old ./ income_cf_young - AGIR_neutral_2004;

% ----- RETURN TO AGE, 2018 ------------------------------------------------
Parameters2              = Parameters_2018;
Parameters2.ttau         = ttau_neut_18;
Parameters2.tau          = ttau_neut_18 .* squeeze(w_s(:,:,2,:));
Initial_conditions2      = Initial_conditions;
Initial_conditions2.rho  = rho_neutral;
Initial_conditions2.relative_exp = squeeze(Omega(:,1,2,:));
Moments = solve_dynamic_eq_transfer_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,2,:)), neduc, Nage);
income_cf_old   = sum(squeeze(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s ...
                    + squeeze((1-Moments.l_s(:,4,:)) .* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s, 1);
income_cf_young = sum(squeeze(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s ...
                    + squeeze((1-Moments.l_s(:,1,:)) .* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s, 1);
AGIR_g_2018 = income_cf_old ./ income_cf_young - AGIR_neutral_2018;

% ----- TRANSFER GAP, 2004 -------------------------------------------------
Parameters2              = Parameters_2004;
Parameters2.g_s          = zeros(neduc, Nage, ncountries);
Initial_conditions2      = Initial_conditions;
Initial_conditions2.rho  = rho_neutral;
Initial_conditions2.relative_exp = squeeze(Omega(:,1,1,:));
Moments = solve_dynamic_eq_transfer_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,2,:)), neduc, Nage);
income_cf_old   = sum(squeeze(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s ...
                    + squeeze((1-Moments.l_s(:,4,:)) .* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s, 1);
income_cf_young = sum(squeeze(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s ...
                    + squeeze((1-Moments.l_s(:,1,:)) .* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s, 1);
AGIR_trf_2004 = income_cf_old ./ income_cf_young - AGIR_neutral_2004;

% ----- TRANSFER GAP, 2018 -------------------------------------------------
Parameters2              = Parameters_2018;
Parameters2.g_s          = zeros(neduc, Nage, ncountries);
Initial_conditions2      = Initial_conditions;
Initial_conditions2.rho  = rho_neutral;
Initial_conditions2.relative_exp = squeeze(Omega(:,1,2,:));
Moments = solve_dynamic_eq_transfer_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,2,:)), neduc, Nage);
income_cf_old   = sum(squeeze(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s ...
                    + squeeze((1-Moments.l_s(:,4,:)) .* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s, 1);
income_cf_young = sum(squeeze(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s ...
                    + squeeze((1-Moments.l_s(:,1,:)) .* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s, 1);
AGIR_trf_2018 = income_cf_old ./ income_cf_young - AGIR_neutral_2018;

% ----- TOTAL, 2004 --------------------------------------------------------
Parameters2              = Parameters_2004;
Initial_conditions2      = Initial_conditions;
Initial_conditions2.rho  = squeeze(rho_s(:,:,1,:));
Initial_conditions2.relative_exp = squeeze(Omega(:,1,1,:));
Moments = solve_dynamic_eq_transfer_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,2,:)), neduc, Nage);
income_cf_old   = sum(squeeze(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s ...
                    + squeeze((1-Moments.l_s(:,4,:)) .* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s, 1);
income_cf_young = sum(squeeze(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s ...
                    + squeeze((1-Moments.l_s(:,1,:)) .* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s, 1);
AGIR_tot_2004 = income_cf_old ./ income_cf_young - AGIR_neutral_2004;

% ----- TOTAL, 2018 --------------------------------------------------------
Parameters2              = Parameters_2018;
Initial_conditions2      = Initial_conditions;
Initial_conditions2.rho  = squeeze(rho_s(:,:,2,:));
Initial_conditions2.relative_exp = squeeze(Omega(:,1,2,:));
Moments = solve_dynamic_eq_transfer_full(Parameters2, Initial_conditions2, squeeze(w_s(:,1,2,:)), neduc, Nage);
income_cf_old   = sum(squeeze(Moments.l_s(:,4,:) .* Moments.rho_s(:,4,:) .* (1+Parameters2.g_s(:,4,:))) .* Moments.w_s ...
                    + squeeze((1-Moments.l_s(:,4,:)) .* Moments.rho_s(:,4,:) .* Moments.ttau(:,4,:)) .* Moments.w_s, 1);
income_cf_young = sum(squeeze(Moments.l_s(:,1,:) .* Moments.rho_s(:,1,:) .* (1+Parameters2.g_s(:,1,:))) .* Moments.w_s ...
                    + squeeze((1-Moments.l_s(:,1,:)) .* Moments.rho_s(:,1,:) .* Moments.ttau(:,1,:)) .* Moments.w_s, 1);
AGIR_tot_2018 = income_cf_old ./ income_cf_young - AGIR_neutral_2018;

% ----- Write LaTeX table --------------------------------------------------
fid = fopen('../../Output/Tables/AGIR_decomp_model.tex', 'wt');
fprintf(fid, '\\begin{tabular}{lcccc}\n');
fprintf(fid, '\\toprule\n');
fprintf(fid, '  & \\multicolumn{2}{c}{Poor} & \\multicolumn{2}{c}{Rich}  \\\\ \n');
fprintf(fid, ' & 2004 & 2018 & 2004 & 2018 \\\\ \n');
fprintf(fid, '\\midrule\n');
fprintf(fid, ' Neutral AGIR & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', ...
    round([AGIR_neutral_2004(1) AGIR_neutral_2018(1) AGIR_neutral_2004(2) AGIR_neutral_2018(2)], 3, "decimals"));
fprintf(fid, '\\midrule\n');
fprintf(fid, ' Education gap effect & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', ...
    round([AGIR_educ_2004(1) AGIR_educ_2018(1) AGIR_educ_2004(2) AGIR_educ_2018(2)], 3, "decimals"));
fprintf(fid, ' Return to age effect & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', ...
    round([AGIR_g_2004(1) AGIR_g_2018(1) AGIR_g_2004(2) AGIR_g_2018(2)], 3, "decimals"));
fprintf(fid, ' Transfer gap effect & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', ...
    round([AGIR_trf_2004(1) AGIR_trf_2018(1) AGIR_trf_2004(2) AGIR_trf_2018(2)], 3, "decimals"));
fprintf(fid, '\\midrule\n');
fprintf(fid, ' Total & %0.2f   & %0.2f   & %0.2f   & %0.2f   \\\\ \n', ...
    round([AGIR_tot_2004(1) AGIR_tot_2018(1) AGIR_tot_2004(2) AGIR_tot_2018(2)], 3, "decimals"));
fprintf(fid, '\\bottomrule\n');
fprintf(fid, '\\end{tabular}\n');
fclose(fid);
