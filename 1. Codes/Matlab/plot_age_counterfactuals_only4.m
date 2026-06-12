%% Plot Income, Wage, and Employment Profiles for Age-Increasing Counterfactuals
% Counterfactuals 4, 7, 8: Age-related mechanisms
% Creates 3 subplots: Income, Wage, and Employment profiles
% Data dimensions: (age_groups, counterfactuals, countries)
% Using only Rich Countries (country_idx = 2)
% Using first 4 age groups only

close all

FontSize_labels= 8; 

% Define age group labels - FIRST 4 ONLY
age_groups = 1:4;
age_labels = {'25-34', '35-44', '45-54', '55-64'};

% Counterfactual indices and names - ADDED CF2 (2018-Data)
cf_indices = [1, 2, 3, 4, 7, 8];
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


% Focus on Rich Countries only
country_idx = 2;
country_name = 'Rich Countries';
filename_suffix = 'rich';

% Create figure
%figure('Position', [100, 100, 1400, 500])
clear figure
figure = figure('PaperUnits','centimeters','PaperType','<custom>',...
        'PaperSize',[20 9],...
        'Color',[1 1 1]);
    set(figure,'Units','centimeters','OuterPosition',[0,0,17,7],'Resize','off')
%% Subplot 1: INCOME PROFILES
subplot(1,3,1)
hold on

% Plot each counterfactual
for i = 1:length(cf_indices)
    cf_idx = cf_indices(i);
    % income_profile dimensions: (age, counterfactual, country)
    % Extract first 4 age groups only
    income_cf = income_profile(1:4, cf_idx, country_idx);
    
    plot(age_groups, income_cf, 'Color', colors{i}, 'LineWidth', line_widths(i), ...
         'LineStyle', line_styles{i}, 'Marker',markers{i} , 'MarkerSize', 2, ...
         'MarkerFaceColor', colors{i}, 'DisplayName', cf_names{i});
end

hold off
set(gca, 'XTick', age_groups, 'XTickLabel', age_labels, 'FontSize', FontSize_labels)
xlabel('Age Group', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
ylabel('Income', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
title('(a) Income Profile', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
%legend('Location', 'northwest', 'FontSize', 3)
grid on
box on

%% Subplot 2: WAGE PROFILES
subplot(1,3,2)
hold on

% Plot each counterfactual
for i = 1:length(cf_indices)
    cf_idx = cf_indices(i);
    % wage_profile dimensions: (age, counterfactual, country)
    % Extract first 4 age groups only
    wage_cf = wage_profile(1:4, cf_idx, country_idx);
    
    plot(age_groups, wage_cf, 'Color', colors{i}, 'LineWidth', line_widths(i), ...
         'LineStyle', line_styles{i}, 'Marker',markers{i}', 'MarkerSize', 2, ...
         'MarkerFaceColor', colors{i}, 'DisplayName', cf_names{i});
end

hold off
set(gca, 'XTick', age_groups, 'XTickLabel', age_labels, 'FontSize', FontSize_labels)
xlabel('Age Group', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
ylabel('Wage', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
title('(b) Wage Profile', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
%legend('Location', 'northwest', 'FontSize', 3)
grid on
box on

%% Subplot 3: EMPLOYMENT PROFILES
subplot(1,3,3)
hold on

% Plot each counterfactual
for i = 1:length(cf_indices)
    cf_idx = cf_indices(i);
    % employment_profile dimensions: (age, counterfactual, country)
    % Extract first 4 age groups only
    empl_cf = employment_profile(1:4, cf_idx, country_idx);
    
    plot(age_groups, empl_cf, 'Color', colors{i}, 'LineWidth', line_widths(i), ...
         'LineStyle', line_styles{i}, 'Marker',markers{i}, 'MarkerSize', 2, ...
         'MarkerFaceColor', colors{i}, 'DisplayName', cf_names{i});
end

hold off
set(gca, 'XTick', age_groups, 'XTickLabel', age_labels, 'FontSize', FontSize_labels)
xlabel('Age Group', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
ylabel('Employment Rate', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
title('(c) Employment Profile', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
legend('Location', 'southwest', 'FontSize', 4)
grid on
box on

%% Add overall title
%sgtitle(sprintf('Lifecycle Profiles: Age-Increasing Counterfactuals - %s', country_name),    'FontSize', 15, 'FontWeight', 'bold')

%% Save figure
saveas(gcf, sprintf('../../Output/Figures/age_counterfactuals_profiles_%s.pdf', filename_suffix))
system(sprintf('pdfcrop ../../Output/Figures/age_counterfactuals_profiles_%s.pdf ../../Output/Figures/age_counterfactuals_profiles_%s.pdf', filename_suffix, filename_suffix));

fprintf('Created age counterfactual profiles figure for %s\n', country_name);

disp('Age counterfactual profile figure created successfully!')


%% Plot AGIR, Average Lifetime Income, and Std Dev Lifetime Income
%% Calculate metrics for each counterfactual - FIRST 4 AGE GROUPS ONLY

% Preallocate arrays
AGIR_values = zeros(length(cf_indices), 2);
avg_lifetime_income = zeros(length(cf_indices), 2);
std_lifetime_income = zeros(length(cf_indices), 2);

for i = 1:length(cf_indices)
    cf_idx = cf_indices(i);
    
    % Get income profile for this counterfactual - FIRST 4 AGE GROUPS ONLY
    income_cf = income_profile(1:5, cf_idx, country_idx);
    
    % AGIR: Ratio of oldest (55-64) to youngest (25-34) income
    AGIR_values(i,1) = income_cf(4) / income_cf(1);
    
    % Average lifetime income (mean across first 4 age groups)
    avg_lifetime_income(i,1) = mean(income_cf);
    
    % Standard deviation of lifetime income (across first 4 age groups)
    std_lifetime_income(i,1) = std(income_cf);
end

cf_short_names=cf_names;
%% Create three-panel figure

clear figure
figure = figure('PaperUnits','centimeters','PaperType','<custom>',...
        'PaperSize',[20 9],...
        'Color',[1 1 1]);
    set(figure,'Units','centimeters','OuterPosition',[0,0,17,7],'Resize','off')


% Panel 1: AGIR
subplot(1,3,1)
hold on

x_pos = 1:length(cf_indices);
bars = bar(x_pos, AGIR_values(:,1), 'FaceColor', 'flat');

% Color each bar
for i = 1:length(cf_indices)
    bars.CData(i,:) = colors{i};
end

hold off
set(gca, 'XTick', x_pos, 'XTickLabel', cf_short_names, 'FontSize', FontSize_labels)
ylabel('Old-to-Young Income Ratio', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
title('(a) Age-Gap Income Ratio (AGIR)', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
grid on
box on
ylim([0.8, max(AGIR_values(:,1))*1.15])

% Add value labels on bars
for i = 1:length(cf_indices)
    text(x_pos(i), AGIR_values(i,1)*1.05, sprintf('%.3f', AGIR_values(i,1)), ...
        'HorizontalAlignment', 'center', 'FontSize', 5, 'FontWeight', 'bold')
end

% Add horizontal line at 1.0 (parity)
%yline(1, '--k', 'LineWidth', 1.5, 'Alpha', 0.5);

% Panel 2: Average Lifetime Income
subplot(1,3,2)
hold on

bars = bar(x_pos, avg_lifetime_income(:,1), 'FaceColor', 'flat');

% Color each bar
for i = 1:length(cf_indices)
    bars.CData(i,:) = colors{i};
end

hold off
set(gca, 'XTick', x_pos, 'XTickLabel', cf_short_names, 'FontSize', FontSize_labels)
ylabel('Average Income', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
title('(b) Average Lifetime Income', 'FontSize',FontSize_labels, 'FontWeight', 'bold')
grid on
box on
ylim([0.8, max(avg_lifetime_income(:,1))*1.15])

% Add value labels on bars
for i = 1:length(cf_indices)
    text(x_pos(i), avg_lifetime_income(i,1)*1.05, sprintf('%.2f', avg_lifetime_income(i,1)), ...
        'HorizontalAlignment', 'center', 'FontSize', 4, 'FontWeight', 'bold')
end

% Panel 3: Standard Deviation of Lifetime Income
subplot(1,3,3)
hold on

bars = bar(x_pos, std_lifetime_income(:,1), 'FaceColor', 'flat');

% Color each bar
for i = 1:length(cf_indices)
    bars.CData(i,:) = colors{i};
end

hold off
set(gca, 'XTick', x_pos, 'XTickLabel', cf_short_names, 'FontSize', FontSize_labels)
ylabel('Standard Deviation', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
title('(c) Std Dev of Lifetime Income', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
grid on
box on
ylim([0, max(std_lifetime_income(:,1))*1.15])

% Add value labels on bars
for i = 1:length(cf_indices)
    text(x_pos(i), std_lifetime_income(i,1)*1.05, sprintf('%.2f', std_lifetime_income(i,1)), ...
        'HorizontalAlignment', 'center', 'FontSize', 4, 'FontWeight', 'bold')
end

% Add overall title
%sgtitle('Income Inequality Metrics: Age-Increasing Counterfactuals - Rich Countries (Ages 25-64)',   'FontSize', 15, 'FontWeight', 'bold')

% Save figure
saveas(gcf, '../../Output/Figures/age_counterfactuals_inequality_metrics_rich.pdf')
system('pdfcrop ../../Output/Figures/age_counterfactuals_inequality_metrics_rich.pdf ../../Output/Figures/age_counterfactuals_inequality_metrics_rich.pdf');

fprintf('\nIncome Inequality Metrics for Age-Increasing Counterfactuals (Ages 25-64):\n')
fprintf('------------------------------------------------------------\n')
for i = 1:length(cf_indices)
    fprintf('%s:\n', cf_names{i})
    fprintf('  AGIR (55-64 / 25-34): %.4f\n', AGIR_values(i))
    fprintf('  Avg Lifetime Income: %.4f\n', avg_lifetime_income(i))
    fprintf('  Std Dev Lifetime Income: %.4f\n\n', std_lifetime_income(i))
end

disp('Age counterfactual inequality metrics figure created successfully!')



%% POOR



% Focus on Poor Countries only
country_idx = 1;
country_name = 'Poor Countries';
filename_suffix = 'poor';

clear figure
figure = figure('PaperUnits','centimeters','PaperType','<custom>',...
        'PaperSize',[20 9],...
        'Color',[1 1 1]);
    set(figure,'Units','centimeters','OuterPosition',[0,0,17,7],'Resize','off')

%% Subplot 1: INCOME PROFILES
subplot(1,3,1)
hold on

% Plot each counterfactual
for i = 1:length(cf_indices)
    cf_idx = cf_indices(i);
    % income_profile dimensions: (age, counterfactual, country)
    % Extract first 4 age groups only
    income_cf = income_profile(1:4, cf_idx, country_idx);
    
    plot(age_groups, income_cf, 'Color', colors{i}, 'LineWidth', line_widths(i), ...
         'LineStyle', line_styles{i}, 'Marker',markers{i}, 'MarkerSize', 2, ...
         'MarkerFaceColor', colors{i}, 'DisplayName', cf_names{i});
end

hold off
set(gca, 'XTick', age_groups, 'XTickLabel', age_labels, 'FontSize', FontSize_labels)
xlabel('Age Group', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
ylabel('Income', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
title('(a) Income Profile', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
%legend('Location', 'northwest', 'FontSize', 3)
grid on
box on

%% Subplot 2: WAGE PROFILES
subplot(1,3,2)
hold on

% Plot each counterfactual
for i = 1:length(cf_indices)
    cf_idx = cf_indices(i);
    % wage_profile dimensions: (age, counterfactual, country)
    % Extract first 4 age groups only
    wage_cf = wage_profile(1:4, cf_idx, country_idx);
    
    plot(age_groups, wage_cf, 'Color', colors{i}, 'LineWidth', line_widths(i), ...
         'LineStyle', line_styles{i}, 'Marker',markers{i}, 'MarkerSize', 2, ...
         'MarkerFaceColor', colors{i}, 'DisplayName', cf_names{i});
end

hold off
set(gca, 'XTick', age_groups, 'XTickLabel', age_labels, 'FontSize', FontSize_labels)
xlabel('Age Group', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
ylabel('Wage', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
title('(b) Wage Profile', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
%legend('Location', 'northwest', 'FontSize', 3)
grid on
box on

%% Subplot 3: EMPLOYMENT PROFILES
subplot(1,3,3)
hold on

% Plot each counterfactual
for i = 1:length(cf_indices)
    cf_idx = cf_indices(i);
    % employment_profile dimensions: (age, counterfactual, country)
    % Extract first 4 age groups only
    empl_cf = employment_profile(1:4, cf_idx, country_idx);
    
    plot(age_groups, empl_cf, 'Color', colors{i}, 'LineWidth', line_widths(i), ...
         'LineStyle', line_styles{i}, 'Marker',markers{i}, 'MarkerSize', 2, ...
         'MarkerFaceColor', colors{i}, 'DisplayName', cf_names{i});
end

hold off
set(gca, 'XTick', age_groups, 'XTickLabel', age_labels, 'FontSize', FontSize_labels)
xlabel('Age Group', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
ylabel('Employment Rate', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
title('(c) Employment Profile', 'FontSize', FontSize_labels, 'FontWeight', 'bold')
legend('Location', 'southwest', 'FontSize', 4)
grid on
box on

%% Add overall title
%sgtitle(sprintf('Lifecycle Profiles: Age-Increasing Counterfactuals - %s', country_name), 'FontSize', 15, 'FontWeight', 'bold')

%% Save figure
saveas(gcf, sprintf('../../Output/Figures/age_counterfactuals_profiles_%s.pdf', filename_suffix))
system(sprintf('pdfcrop ../../Output/Figures/age_counterfactuals_profiles_%s.pdf ../../Output/Figures/age_counterfactuals_profiles_%s.pdf', filename_suffix, filename_suffix));

fprintf('Created age counterfactual profiles figure for %s\n', country_name);

disp('Age counterfactual profile figure created successfully!')


%% Plot AGIR, Average Lifetime Income, and Std Dev Lifetime Income
%% Calculate metrics for each counterfactual - FIRST 4 AGE GROUPS ONLY


for i = 1:length(cf_indices)
    cf_idx = cf_indices(i);
    
    % Get income profile for this counterfactual - FIRST 4 AGE GROUPS ONLY
    income_cf = income_profile(1:5, cf_idx, country_idx);
    
    % AGIR: Ratio of oldest (55-64) to youngest (25-34) income
    AGIR_values(i,2) = income_cf(4) / income_cf(1);
    
    % Average lifetime income (mean across first 4 age groups)
    avg_lifetime_income(i,2) = mean(income_cf);
    
    % Standard deviation of lifetime income (across first 4 age groups)
    std_lifetime_income(i,2) = std(income_cf);
end

cf_short_names=cf_names;
%% Create three-panel figure

clear figure
figure = figure('PaperUnits','centimeters','PaperType','<custom>',...
        'PaperSize',[20 9],...
        'Color',[1 1 1]);
    set(figure,'Units','centimeters','OuterPosition',[0,0,17,7],'Resize','off')


% Panel 1: AGIR
subplot(1,3,1)
hold on

x_pos = 1:length(cf_indices);
bars = bar(x_pos, AGIR_values(:,2), 'FaceColor', 'flat');

% Color each bar
for i = 1:length(cf_indices)
    bars.CData(i,:) = colors{i};
end

hold off
set(gca, 'XTick', x_pos, 'XTickLabel', cf_short_names, 'FontSize', 3)
ylabel('Old-to-Young Income Ratio', 'FontSize', 3, 'FontWeight', 'bold')
title('(a) Age-Gap Income Ratio (AGIR)', 'FontSize', 3, 'FontWeight', 'bold')
grid on
box on
ylim([0.8, max(AGIR_values(:,2))*1.15])

% Add value labels on bars
for i = 1:length(cf_indices)
    text(x_pos(i), AGIR_values(i,2)*1.05, sprintf('%.3f', AGIR_values(i,2)), ...
        'HorizontalAlignment', 'center', 'FontSize', 3, 'FontWeight', 'bold')
end

% Add horizontal line at 1.0 (parity)
%yline(1, '--k', 'LineWidth', 1.5, 'Alpha', 0.5);

% Panel 2: Average Lifetime Income
subplot(1,3,2)
hold on

bars = bar(x_pos, avg_lifetime_income(:,2), 'FaceColor', 'flat');

% Color each bar
for i = 1:length(cf_indices)
    bars.CData(i,:) = colors{i};
end

hold off
set(gca, 'XTick', x_pos, 'XTickLabel', cf_short_names, 'FontSize', 3)
ylabel('Average Income', 'FontSize', 3, 'FontWeight', 'bold')
title('(b) Average Lifetime Income', 'FontSize', 3, 'FontWeight', 'bold')
grid on
box on
ylim([0.8, max(avg_lifetime_income(:,2))*1.15])

% Add value labels on bars
for i = 1:length(cf_indices)
    text(x_pos(i), avg_lifetime_income(i,2)*1.05, sprintf('%.2f', avg_lifetime_income(i,2)), ...
        'HorizontalAlignment', 'center', 'FontSize', 3, 'FontWeight', 'bold')
end

% Panel 3: Standard Deviation of Lifetime Income
subplot(1,3,3)
hold on

bars = bar(x_pos, std_lifetime_income(:,2), 'FaceColor', 'flat');

% Color each bar
for i = 1:length(cf_indices)
    bars.CData(i,:) = colors{i};
end

hold off
set(gca, 'XTick', x_pos, 'XTickLabel', cf_short_names, 'FontSize', 3)
ylabel('Standard Deviation', 'FontSize', 3, 'FontWeight', 'bold')
title('(c) Std Dev of Lifetime Income', 'FontSize', 3, 'FontWeight', 'bold')
grid on
box on
ylim([0, max(std_lifetime_income(:,2))*1.15])

% Add value labels on bars
for i = 1:length(cf_indices)
    text(x_pos(i), std_lifetime_income(i,2)*1.05, sprintf('%.2f', std_lifetime_income(i,2)), ...
        'HorizontalAlignment', 'center', 'FontSize', 3, 'FontWeight', 'bold')
end

% Add overall title
%sgtitle('Income Inequality Metrics: Age-Increasing Counterfactuals - Poor Countries (Ages 25-64)',    'FontSize', 15, 'FontWeight', 'bold')

% Save figure
saveas(gcf, '../../Output/Figures/age_counterfactuals_inequality_metrics_poor.pdf')
system('pdfcrop ../../Output/Figures/age_counterfactuals_inequality_metrics_rich.pdf ../../Output/Figures/age_counterfactuals_inequality_metrics_rich.pdf');

fprintf('\nIncome Inequality Metrics for Age-Increasing Counterfactuals (Ages 25-64):\n')
fprintf('------------------------------------------------------------\n')
for i = 1:length(cf_indices)
    fprintf('%s:\n', cf_names{i})
    fprintf('  AGIR (55-64 / 25-34): %.4f\n', AGIR_values(i,2))
    fprintf('  Avg Lifetime Income: %.4f\n', avg_lifetime_income(i,2))
    fprintf('  Std Dev Lifetime Income: %.4f\n\n', std_lifetime_income(i,2))
end

disp('Age counterfactual inequality metrics figure created successfully!')

%% Write custom LaTeX table
fid = fopen('..//..//Tables//lifetime_incomes.tex', 'w');


fprintf(fid, '\\begin{tabular}{l ccc ccc}\n');
fprintf(fid, '\\toprule\n');
fprintf(fid, '& \\multicolumn{3}{c}{\\textbf{Rich Countries}} & \\multicolumn{3}{c}{\\textbf{Poor Countries}} \\\\\n');
fprintf(fid, '\\cmidrule(lr){2-4} \\cmidrule(lr){5-7}\n');
fprintf(fid, '& AGIR & Avg Lifetime & Std Dev  & AGIR & Avg Lifetime & Std Dev   \\\\\n');
fprintf(fid, '& & Income & Lifetime Income &  & Income & Lifetime Income  \\\\\n');
fprintf(fid, '\\midrule\n');


% Write data rows
for i = 1:length(cf_indices)
    fprintf(fid, '%s', cf_names{i});
    fprintf(fid, ' & %.2f', AGIR_values(i,1));
    fprintf(fid, ' & %.2f', avg_lifetime_income(i,1));
    fprintf(fid, ' & %.2f', std_lifetime_income(i,1));
    fprintf(fid, ' & %.2f', AGIR_values(i,2));
    fprintf(fid, ' & %.2f', avg_lifetime_income(i,2));
    fprintf(fid, ' & %.2f', std_lifetime_income(i,2));
    fprintf(fid, ' \\\\\n');
    
    % Add midrule after first row and before last row
    if i == 2
        fprintf(fid, '\\midrule\n');
    end
end


fprintf(fid, '\\bottomrule\n');
fprintf(fid, '\\end{tabular}\n');


fclose(fid);


disp('Table saved to ../../Output/Tables/lifetime_incomes.tex');
