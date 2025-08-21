%% Clear workspace, close all figures, and clear command window
clear; close all; clc;
pkg load statistics;

%% --- Configuration ---
% Set the directory where your CSV files are located
data_dir = 'data/';

% List of estimation files to process
est_files = {
  'raw_output.csv',
  'clahe_output.csv',
  'bilateral_output.csv',
  'clahe_bilateral_output.csv'
};

% Define plot styles and legends for better visualization
plot_styles = {'-ko', '-rx', '-g.', '-b*'};
plot_legends = {'Raw', 'CLAHE', 'Bilateral', 'CLAHE+Bilateral'};

% Define plot styles for Figure 1 (no lines, only markers)
plot_styles_figure1 = {'ko', 'rx', 'g.', 'b*'};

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

best_x_std = inf;
best_y_std = inf;
best_yaw_std = inf;
best_x_dataset = '';
best_y_dataset = '';
best_yaw_dataset = '';

% Store means and stds for plotting ellipses
all_x_means = zeros(1, length(est_data));
all_y_means = zeros(1, length(est_data));
all_x_stds = zeros(1, length(est_data));
all_y_stds = zeros(1, length(est_data));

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

    % Store for plotting
    all_x_means(i) = x_mean;
    all_y_means(i) = y_mean;
    all_x_stds(i) = x_std;
    all_y_stds(i) = y_std;

    % Update best precision
    if x_std < best_x_std
      best_x_std = x_std;
      best_x_dataset = plot_legends{i};
    end
    if y_std < best_y_std
      best_y_std = y_std;
      best_y_dataset = plot_legends{i};
    end
    if yaw_std < best_yaw_std
      best_yaw_std = yaw_std;
      best_yaw_dataset = plot_legends{i};
    end

  else
    printf('Dataset: %s - No data available for statistics calculation.\n\n', plot_legends{i});
  end
end

printf('--- Highest Precision (Lowest Standard Deviation) ---');
printf('  X-axis: %s (Std Dev: %.6f)\n', best_x_dataset, best_x_std);
printf('  Y-axis: %s (Std Dev: %.6f)\n', best_y_dataset, best_y_std);
printf('  Yaw: %s (Std Dev: %.6f)\n', best_yaw_dataset, rad2deg(best_yaw_std));
printf('\n');

%% --- Data is NOT Normalized for Plotting ---

%% --- Plotting Results ---


% Plot 1: 2D Trajectory (X-Y Plane)
figure('Name', '2D Trajectory');
hold on;
for i = 1:length(est_data)
  if (~isempty(est_data{i}))
    if i == 3
      plot(est_data{i}(:,2), est_data{i}(:,3), plot_styles_figure1{i}, 'LineWidth', 1.5, 'MarkerSize', 18);
    else
      plot(est_data{i}(:,2), est_data{i}(:,3), plot_styles_figure1{i}, 'LineWidth', 1.5);
    end
  end
end



hold off;
title('2D Trajectory Comparison', 'FontSize', 30);
xlabel('X Position (m)', 'FontSize', 20);
ylabel('Y Position (m)', 'FontSize', 20);
set(gca, 'FontSize', 15);
legend(plot_legends, 'Location', 'northeast');
grid on;

% Plot 2: X Position vs. N
figure('Name', 'X Position vs. Image Frame');
hold on;
for i = 1:length(est_data)
  if (~isempty(est_data{i}))
    n_points = size(est_data{i}, 1);
    if i == 3
      plot(0:n_points-1, est_data{i}(:,2), plot_styles{i}, 'LineWidth', 1.5, 'MarkerSize', 18);
    else
      plot(0:n_points-1, est_data{i}(:,2), plot_styles{i}, 'LineWidth', 1.5);
    end
  end
end
hold off;
title('X Position vs. Image Frame', 'FontSize', 30);
xlabel('Image Frame (N)', 'FontSize', 20);
ylabel('X Position (m)', 'FontSize', 20);
set(gca, 'FontSize', 15);
legend(plot_legends, 'Location', 'northeast');
grid on;

% Plot 3: Y Position vs. N
figure('Name', 'Y Position vs. Image Frame');
hold on;
for i = 1:length(est_data)
  if (~isempty(est_data{i}))
    n_points = size(est_data{i}, 1);
    if i == 3
      plot(0:n_points-1, est_data{i}(:,3), plot_styles{i}, 'LineWidth', 1.5, 'MarkerSize', 18);
    else
      plot(0:n_points-1, est_data{i}(:,3), plot_styles{i}, 'LineWidth', 1.5);
    end
  end
end
hold off;
title('Y Position vs. Image Frame', 'FontSize', 30);
xlabel('Image Frame (N)', 'FontSize', 20);
ylabel('Y Position (m)', 'FontSize', 20);
set(gca, 'FontSize', 15);
legend(plot_legends, 'Location', 'southeast');
grid on;

% Plot 4: Yaw vs. N
figure('Name', 'Yaw vs. Image Frame');
hold on;
for i = 1:length(est_data)
  if (~isempty(est_data{i}))
    n_points = size(est_data{i}, 1);
    if i == 3
      plot(0:n_points-1, rad2deg(est_data{i}(:,4)), plot_styles{i}, 'LineWidth', 1.5, 'MarkerSize', 18);
    else
      plot(0:n_points-1, rad2deg(est_data{i}(:,4)), plot_styles{i}, 'LineWidth', 1.5);
    end
  end
end
hold off;
title('Yaw vs. Image Frame', 'FontSize', 30);
xlabel('Image Frame (N)', 'FontSize', 20);
ylabel('Yaw (rad)', 'FontSize', 20);
set(gca, 'FontSize', 15);
legend(plot_legends, 'Location', 'northeast'); % Now plot_legends only contains the estimation legends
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

% Reorder data for Figure 5 to display from top to bottom: Raw, CLAHE, Bilateral, CLAHE+Bilateral
plot_order = [4, 3, 2, 1];
x_data_for_boxplot = x_data_for_boxplot(:, plot_order);
y_data_for_boxplot = y_data_for_boxplot(:, plot_order);
yaw_data_for_boxplot = yaw_data_for_boxplot(:, plot_order);
plot_legends = plot_legends(plot_order);


% Figure 5: Box Plot for X, Y, Yaw with Annotations (Horizontal)
figure('Name', 'Data Distribution');

plot_positions = [2, 4, 6, 8]; % Define positions for boxplots

% --- Subplot 1: X Position ---
subplot(3,1,1);
h1 = boxplot(x_data_for_boxplot, 'Labels', plot_legends, 'whisker', 1000, 'orientation', 'horizontal', 'positions', plot_positions);
hold on;

##% Add raw data points
##for i = 1:size(x_data_for_boxplot, 2)
##    current_data = x_data_for_boxplot(~isnan(x_data_for_boxplot(:, i)), i);
##    if ~isempty(current_data)
##        plot(current_data, repmat(plot_positions(i), size(current_data, 1), 1), 'bo', 'MarkerSize', 5);
##    end
##end

% --- Hide original caps and draw custom ones ---
caps = [h1(3,:), h1(4,:)];
for j = 1:length(caps)
    if ishandle(caps(j))
        set(caps(j), 'Visible', 'off');
    end
end

ylim([0, plot_positions(end) + 2]); % Adjust ylim to new positions
x_lims = xlim;
x_offset = (x_lims(2) - x_lims(1)) * 0.01; % 3% offset for spacing
for i = 1:size(x_data_for_boxplot, 2)
    current_data = x_data_for_boxplot(~isnan(x_data_for_boxplot(:, i)), i);
    if ~isempty(current_data)
        min_val = min(current_data);
        med_val = median(current_data);
        max_val = max(current_data);
        text(max_val + x_offset, plot_positions(i), sprintf('%.4f', max_val), 'FontSize', 12, 'VerticalAlignment', 'middle', 'HorizontalAlignment', 'left');
        text(min_val - x_offset, plot_positions(i), sprintf('%.4f', min_val), 'FontSize', 12, 'VerticalAlignment', 'middle', 'HorizontalAlignment', 'right');
        text(med_val, plot_positions(i) + 0.6, sprintf('%.4f', med_val), 'FontSize', 12, 'Color', 'r', 'VerticalAlignment', 'bottom', 'HorizontalAlignment', 'center');

        % Draw custom caps
        pos = plot_positions(i);
        line_half_length = 0.5; % Total size = 1.0
        line([max_val, max_val], [pos - line_half_length, pos + line_half_length], 'Color', 'b', 'LineWidth', 1);
        line([min_val, min_val], [pos - line_half_length, pos + line_half_length], 'Color', 'b', 'LineWidth', 1);
    end
end
hold off;
title('X Position Distribution', 'FontSize', 20);
xlabel('X Position (m)', 'FontSize', 15);
ylabel('Dataset', 'FontSize', 15);
set(gca, 'FontSize', 12);
grid on;

% --- Subplot 2: Y Position ---
subplot(3,1,2);
h2 = boxplot(y_data_for_boxplot, 'Labels', plot_legends, 'whisker', 1000, 'orientation', 'horizontal', 'positions', plot_positions);
hold on;

##% Add raw data points
##for i = 1:size(y_data_for_boxplot, 2)
##    current_data = y_data_for_boxplot(~isnan(y_data_for_boxplot(:, i)), i);
##    if ~isempty(current_data)
##        plot(current_data, repmat(plot_positions(i), size(current_data, 1), 1), 'bo', 'MarkerSize', 5);
##    end
##end

% --- Hide original caps and draw custom ones ---
caps = [h2(3,:), h2(4,:)];
for j = 1:length(caps)
    if ishandle(caps(j))
        set(caps(j), 'Visible', 'off');
    end
end

ylim([0, plot_positions(end) + 2]); % Adjust ylim to new positions
x_lims = xlim;
x_offset = (x_lims(2) - x_lims(1)) * 0.01;
for i = 1:size(y_data_for_boxplot, 2)
    current_data = y_data_for_boxplot(~isnan(y_data_for_boxplot(:, i)), i);
    if ~isempty(current_data)
        min_val = min(current_data);
        med_val = median(current_data);
        max_val = max(current_data);
        text(max_val + x_offset, plot_positions(i), sprintf('%.4f', max_val), 'FontSize', 12, 'VerticalAlignment', 'middle', 'HorizontalAlignment', 'left');
        text(min_val - x_offset, plot_positions(i), sprintf('%.4f', min_val), 'FontSize', 12, 'VerticalAlignment', 'middle', 'HorizontalAlignment', 'right');
        text(med_val, plot_positions(i) + 0.6, sprintf('%.4f', med_val), 'FontSize', 12, 'Color', 'r', 'VerticalAlignment', 'bottom', 'HorizontalAlignment', 'center');

        % Draw custom caps
        pos = plot_positions(i);
        line_half_length = 0.5; % Total size = 1.0
        line([max_val, max_val], [pos - line_half_length, pos + line_half_length], 'Color', 'b', 'LineWidth', 1);
        line([min_val, min_val], [pos - line_half_length, pos + line_half_length], 'Color', 'b', 'LineWidth', 1);
    end
end
current_xlim = xlim;
xlim([0.59, current_xlim(2)]);
hold off;
title('Y Position Distribution', 'FontSize', 20);
xlabel('Y Position (m)', 'FontSize', 15);
ylabel('Dataset', 'FontSize', 15);
set(gca, 'FontSize', 12);
grid on;

% --- Subplot 3: Yaw ---
subplot(3,1,3);
h3 = boxplot(yaw_data_for_boxplot, 'Labels', plot_legends, 'whisker', 1000, 'orientation', 'horizontal', 'positions', plot_positions);
hold on;

##% Add raw data points
##for i = 1:size(yaw_data_for_boxplot, 2)
##    current_data = yaw_data_for_boxplot(~isnan(yaw_data_for_boxplot(:, i)), i);
##    if ~isempty(current_data)
##        plot(current_data, repmat(plot_positions(i), size(current_data, 1), 1), 'bo', 'MarkerSize', 5);
##    end
##end

% --- Hide original caps and draw custom ones ---
caps = [h3(3,:), h3(4,:)];
for j = 1:length(caps)
    if ishandle(caps(j))
        set(caps(j), 'Visible', 'off');
    end
end

ylim([0, plot_positions(end) + 2]); % Adjust ylim to new positions
x_lims = xlim;
x_offset = (x_lims(2) - x_lims(1)) * 0.01;
for i = 1:size(yaw_data_for_boxplot, 2)
    current_data = yaw_data_for_boxplot(~isnan(yaw_data_for_boxplot(:, i)), i);
    if ~isempty(current_data)
        min_val = min(current_data);
        med_val = median(current_data);
        max_val = max(current_data);
        text(max_val + x_offset, plot_positions(i), sprintf('%.4f', max_val), 'FontSize', 12, 'VerticalAlignment', 'middle', 'HorizontalAlignment', 'left');
        text(min_val - x_offset, plot_positions(i), sprintf('%.4f', min_val), 'FontSize', 12, 'VerticalAlignment', 'middle', 'HorizontalAlignment', 'right');
        text(med_val, plot_positions(i) + 0.6, sprintf('%.4f', med_val), 'FontSize', 12, 'Color', 'r', 'VerticalAlignment', 'bottom', 'HorizontalAlignment', 'center');

        % Draw custom caps
        pos = plot_positions(i);
        line_half_length = 0.5; % Total size = 1.0
        line([max_val, max_val], [pos - line_half_length, pos + line_half_length], 'Color', 'b', 'LineWidth', 1);
        line([min_val, min_val], [pos - line_half_length, pos + line_half_length], 'Color', 'b', 'LineWidth', 1);
    end
end
hold off;
title('Yaw Distribution', 'FontSize', 20);
xlabel('Yaw (degrees)', 'FontSize', 15);
ylabel('Dataset', 'FontSize', 15);
set(gca, 'FontSize', 12);
grid on;

printf("\nPlotting complete.\n");

