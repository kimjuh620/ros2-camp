%% Clear workspace, close all figures, and clear command window
clear; close all; clc;
pkg load statistics;

%% --- Configuration ---
% Set the directory where your CSV files are located
data_dir = 'data/';

% List of estimation files to process
est_files = {
  'raw_output.csv',
  'clahe_output.csv'
};

% Define plot styles and legends for better visualization
plot_styles = {'-ko', '-rx'};
plot_legends = {'Raw', 'CLAHE'};

% Define plot styles for Figure 1 (no lines, only markers)
plot_styles_figure1 = {'ko', 'rx'};

%% --- Load Data ---

% Load all estimation data files (timestamp, x, y, yaw)
est_data = {};
for i = 1:length(est_files)
  file_path = fullfile(data_dir, est_files{i});
  if (exist(file_path, 'file'))
    printf("Loading estimation data from: %s\n", file_path);
    est_data{i} = dlmread(file_path, ',', 1, 0);
  else
    printf('Warning: Estimation file not found: %s\n', file_path);
    est_data{i} = []; % Use an empty matrix as a placeholder
  end
end

%% --- Calculate Standard Deviations and Means ---
printf('\n--- Statistics (Mean and Standard Deviation) ---\n');

for i = 1:length(est_data)
  if (~isempty(est_data{i}))
    current_data = est_data{i};

    x_mean = mean(current_data(:,2));
    y_mean = mean(current_data(:,3));
    yaw_mean = mean(current_data(:,4));

    x_std = std(current_data(:,2));
    y_std = std(current_data(:,3));
    yaw_std = std(current_data(:,4));

    printf('Dataset: %s\n', plot_legends{i});
    printf('  X Mean: %.6f, X Std Dev: %.6f\n', x_mean, x_std);
    printf('  Y Mean: %.6f, Y Std Dev: %.6f\n', y_mean, y_std);
    printf('  Yaw Mean: %.6f, Yaw Std Dev: %.6f\n', rad2deg(yaw_mean), rad2deg(yaw_std));
    printf('\n');
  else
    printf('Dataset: %s - No data available for statistics calculation.\n\n', plot_legends{i});
  end
end

%% --- Plotting Combined Results ---
figure('Name', 'Raw vs. CLAHE Result');

% --- Plot 1: 2D Trajectory (Left Half) ---
subplot('Position', [0.05, 0.1, 0.5, 0.8]);
hold on;
for i = 1:length(est_data)
    if (~isempty(est_data{i}))
        plot(est_data{i}(:,2), est_data{i}(:,3), plot_styles_figure1{i}, 'LineWidth', 1.5);
    end
end
hold off;
title('2D Trajectory', 'FontSize', 40);
xlabel('X Position (m)', 'FontSize', 20);
ylabel('Y Position (m)', 'FontSize', 20);
set(gca, 'FontSize', 20);
legend(plot_legends, 'Location', 'northeast', 'FontSize', 16);
axis equal;
grid on;

% --- Right side plots ---
max_n_points = 0;
for i = 1:length(est_data)
    if ~isempty(est_data{i})
        max_n_points = max(max_n_points, size(est_data{i}, 1));
    end
end

% Plot 2: X Position vs. N (Top Right)
subplot('Position', [0.58, 0.69, 0.38, 0.24]);
hold on;
for i = 1:length(est_data)
    if (~isempty(est_data{i}))
        n_points = size(est_data{i}, 1);
        plot(0:n_points-1, est_data{i}(:,2), plot_styles{i}, 'LineWidth', 1.5);
    end
end
hold off;
ylabel('X Position (m)', 'FontSize', 20);
set(gca, 'FontSize', 20);
xlim([0 300]);
legend(plot_legends, 'FontSize', 16);
grid on;

% Plot 3: Y Position vs. N (Middle Right)
subplot('Position', [0.58, 0.395, 0.38, 0.24]);
hold on;
for i = 1:length(est_data)
    if (~isempty(est_data{i}))
        n_points = size(est_data{i}, 1);
        plot(0:n_points-1, est_data{i}(:,3), plot_styles{i}, 'LineWidth', 1.5);
    end
end
hold off;
ylabel('Y Position (m)', 'FontSize', 20);
set(gca, 'FontSize', 20);
xlim([0 300]);
grid on;

% Plot 4: Yaw vs. N (Bottom Right)
subplot('Position', [0.58, 0.1, 0.38, 0.24]);
hold on;
for i = 1:length(est_data)
    if (~isempty(est_data{i}))
        n_points = size(est_data{i}, 1);
        plot(0:n_points-1, rad2deg(est_data{i}(:,4)), plot_styles{i}, 'LineWidth', 1.5);
    end
end
hold off;
xlabel('Image Frame (N)', 'FontSize', 20);
ylabel('Yaw (degrees)', 'FontSize', 20);
set(gca, 'FontSize', 20);
xlim([0 300]);
grid on;


%% --- Prepare Data for Boxplots ---
max_len = 0;
for i = 1:length(est_data)
    if ~isempty(est_data{i})
        max_len = max(max_len, size(est_data{i}, 1));
    end
end

x_data_for_boxplot = nan(max_len, length(est_data));
y_data_for_boxplot = nan(max_len, length(est_data));
yaw_data_for_boxplot = nan(max_len, length(est_data));

for i = 1:length(est_data)
    if ~isempty(est_data{i})
        len = size(est_data{i}, 1);
        x_data_for_boxplot(1:len, i) = est_data{i}(:, 2);
        y_data_for_boxplot(1:len, i) = est_data{i}(:, 3);
        yaw_data_for_boxplot(1:len, i) = rad2deg(est_data{i}(:, 4));
    end
end

% Reorder data for Figure 5 to display from top to bottom: Raw, CLAHE
plot_order = [2, 1];
x_data_for_boxplot_ordered = x_data_for_boxplot(:, plot_order);
y_data_for_boxplot_ordered = y_data_for_boxplot(:, plot_order);
yaw_data_for_boxplot_ordered = yaw_data_for_boxplot(:, plot_order);
plot_legends_ordered = plot_legends(plot_order);


% Figure 5: Box Plot for X, Y, Yaw with Annotations (Horizontal)
figure('Name', 'Data Distribution Comparison');

plot_positions = [2, 4]; % Define positions for boxplots

% --- Subplot 1: X Position ---
subplot(3,1,1);
h1 = boxplot(x_data_for_boxplot_ordered, 'Labels', plot_legends_ordered, 'whisker', 1000, 'orientation', 'horizontal', 'positions', plot_positions);
hold on;

caps = [h1(3,:), h1(4,:)];
for j = 1:length(caps)
    if ishandle(caps(j))
        set(caps(j), 'Visible', 'off');
    end
end

ylim([0, plot_positions(end) + 2]);
x_lims = xlim;
x_offset = (x_lims(2) - x_lims(1)) * 0.01;
for i = 1:size(x_data_for_boxplot_ordered, 2)
    current_data = x_data_for_boxplot_ordered(~isnan(x_data_for_boxplot_ordered(:, i)), i);
    if ~isempty(current_data)
        min_val = min(current_data);
        med_val = median(current_data);
        max_val = max(current_data);
        text(max_val + x_offset, plot_positions(i), sprintf('%.4f', max_val), 'FontSize', 14, 'VerticalAlignment', 'middle', 'HorizontalAlignment', 'left');
        text(min_val - x_offset, plot_positions(i), sprintf('%.4f', min_val), 'FontSize', 14, 'VerticalAlignment', 'middle', 'HorizontalAlignment', 'right');
        text(med_val, plot_positions(i) + 0.6, sprintf('%.4f', med_val), 'FontSize', 14, 'Color', 'r', 'VerticalAlignment', 'bottom', 'HorizontalAlignment', 'center');

        pos = plot_positions(i);
        line_half_length = 0.5;
        line([max_val, max_val], [pos - line_half_length, pos + line_half_length], 'Color', 'b', 'LineWidth', 1);
        line([min_val, min_val], [pos - line_half_length, pos + line_half_length], 'Color', 'b', 'LineWidth', 1);
    end
end
hold off;
title('X Position Distribution', 'FontSize', 25);
xlabel('X Position (m)', 'FontSize', 16);
ylabel('Dataset', 'FontSize', 16);
set(gca, 'FontSize', 14);
grid on;

% --- Subplot 2: Y Position ---
subplot(3,1,2);
h2 = boxplot(y_data_for_boxplot_ordered, 'Labels', plot_legends_ordered, 'whisker', 1000, 'orientation', 'horizontal', 'positions', plot_positions);
hold on;

caps = [h2(3,:), h2(4,:)];
for j = 1:length(caps)
    if ishandle(caps(j))
        set(caps(j), 'Visible', 'off');
    end
end

ylim([0, plot_positions(end) + 2]);
x_lims = xlim;
x_offset = (x_lims(2) - x_lims(1)) * 0.01;
for i = 1:size(y_data_for_boxplot_ordered, 2)
    current_data = y_data_for_boxplot_ordered(~isnan(y_data_for_boxplot_ordered(:, i)), i);
    if ~isempty(current_data)
        min_val = min(current_data);
        med_val = median(current_data);
        max_val = max(current_data);
        text(max_val + x_offset, plot_positions(i), sprintf('%.4f', max_val), 'FontSize', 14, 'VerticalAlignment', 'middle', 'HorizontalAlignment', 'left');
        text(min_val - x_offset, plot_positions(i), sprintf('%.4f', min_val), 'FontSize', 14, 'VerticalAlignment', 'middle', 'HorizontalAlignment', 'right');
        text(med_val, plot_positions(i) + 0.6, sprintf('%.4f', med_val), 'FontSize', 14, 'Color', 'r', 'VerticalAlignment', 'bottom', 'HorizontalAlignment', 'center');

        pos = plot_positions(i);
        line_half_length = 0.5;
        line([max_val, max_val], [pos - line_half_length, pos + line_half_length], 'Color', 'b', 'LineWidth', 1);
        line([min_val, min_val], [pos - line_half_length, pos + line_half_length], 'Color', 'b', 'LineWidth', 1);
    end
end
hold off;
title('Y Position Distribution', 'FontSize', 25);
xlabel('Y Position (m)', 'FontSize', 16);
ylabel('Dataset', 'FontSize', 16);
set(gca, 'FontSize', 14);
grid on;

% --- Subplot 3: Yaw ---
subplot(3,1,3);
h3 = boxplot(yaw_data_for_boxplot_ordered, 'Labels', plot_legends_ordered, 'whisker', 1000, 'orientation', 'horizontal', 'positions', plot_positions);
hold on;

caps = [h3(3,:), h3(4,:)];
for j = 1:length(caps)
    if ishandle(caps(j))
        set(caps(j), 'Visible', 'off');
    end
end

ylim([0, plot_positions(end) + 2]);
x_lims = xlim;
x_offset = (x_lims(2) - x_lims(1)) * 0.01;
for i = 1:size(yaw_data_for_boxplot_ordered, 2)
    current_data = yaw_data_for_boxplot_ordered(~isnan(yaw_data_for_boxplot_ordered(:, i)), i);
    if ~isempty(current_data)
        min_val = min(current_data);
        med_val = median(current_data);
        max_val = max(current_data);
        text(max_val + x_offset, plot_positions(i), sprintf('%.4f', max_val), 'FontSize', 14, 'VerticalAlignment', 'middle', 'HorizontalAlignment', 'left');
        text(min_val - x_offset, plot_positions(i), sprintf('%.4f', min_val), 'FontSize', 14, 'VerticalAlignment', 'middle', 'HorizontalAlignment', 'right');
        text(med_val, plot_positions(i) + 0.6, sprintf('%.4f', med_val), 'FontSize', 14, 'Color', 'r', 'VerticalAlignment', 'bottom', 'HorizontalAlignment', 'center');

        pos = plot_positions(i);
        line_half_length = 0.5;
        line([max_val, max_val], [pos - line_half_length, pos + line_half_length], 'Color', 'b', 'LineWidth', 1);
        line([min_val, min_val], [pos - line_half_length, pos + line_half_length], 'Color', 'b', 'LineWidth', 1);
    end
end
hold off;
title('Yaw Distribution', 'FontSize', 25);
xlabel('Yaw (degrees)', 'FontSize', 16);
ylabel('Dataset', 'FontSize', 16);
set(gca, 'FontSize', 14);
grid on;

printf('\nPlotting complete.\n');
