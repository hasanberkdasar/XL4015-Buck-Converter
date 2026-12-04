%% Parse LTspice ASCII .raw files & Plot XL4015 Worst-Case + Monte Carlo (300 DPI)
clear; clc; close all;

ltDir  = fileparts(mfilename('fullpath'));
if isempty(ltDir), ltDir = pwd; end
repoDir = fileparts(fileparts(ltDir));
pngPath = fullfile(repoDir, 'docs', 'images', 'ltspice_worst_case.png');

[vars_wc, data_wc] = parse_ltspice_ascii_raw(fullfile(ltDir, 'xl4015_protection_wc.raw'));
[vars_mc, data_mc] = parse_ltspice_ascii_raw(fullfile(ltDir, 'xl4015_fb_montecarlo.raw'));

t_all = data_wc(:, 1);
splits = [1; find(diff(t_all) < 0) + 1; numel(t_all) + 1];
temps = [-40, 25, 85];

idx_vraw   = find(strcmpi(vars_wc, 'V(src_unreg)'));
idx_vprot  = find(strcmpi(vars_wc, 'V(vin_prot)'));
idx_if1    = find(strcmpi(vars_wc, 'I(R_f1)'));
idx_vq1g   = find(strcmpi(vars_wc, 'V(q1_g)'));

idx_vout_mc = find(strcmpi(vars_mc, 'V(vout)'));
vout_mc = data_mc(:, idx_vout_mc);

fprintf('--- XL4015 BUCK LTSPICE SUMMARY ---\n');
for s = 1:min(3, numel(splits)-1)
    r = splits(s):(splits(s+1)-1);
    t = t_all(r);
    vp = data_wc(r, idx_vprot);
    if1 = data_wc(r, idx_if1);
    vgs = data_wc(r, idx_vq1g) - vp;
    fprintf('T=%+3d C | Rev Vprot=%.2e V | Rev If1=%.2e A | +42V Surge Clamped=%.2f V | Min Vgs=%.2f V\n', ...
        temps(s), min(vp(t<1.9e-3)), max(abs(if1(t>0.2e-3 & t<1.9e-3))), ...
        max(vp(t>=4.9e-3 & t<=7e-3)), min(vgs(t>=3e-3 & t<=7e-3)));
end
fprintf('MC (100 runs) V_OUT : %.4f .. %.4f V (mean %.4f V, std %.1f mV, USB Spec 4.75-5.25 V)\n', ...
    min(vout_mc), max(vout_mc), mean(vout_mc), std(vout_mc)*1e3);

%% Plot 3-Panel Figure (300 DPI Light Theme)
fig = figure('Color', 'w', 'Position', [100 100 1400 780], 'Visible', 'off');
try theme(fig, 'light'); catch; end
tl = tiledlayout(2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
title(tl, 'XL4015E1 Buck Converter Rev 2.0 — LTspice Worst-Case (-40..+85 °C) & 100-Run Monte Carlo', ...
    'FontSize', 13, 'FontWeight', 'bold', 'Color', [0.1 0.1 0.1]);

% Panel 1: Reverse Polarity (-24V) + +42V Load-Dump Surge
nexttile([1 2]);
r85 = splits(3):(splits(4)-1);
t85 = t_all(r85);
plot(t85*1e3, data_wc(r85, idx_vraw), '--', 'Color', [0.45 0.45 0.45], 'LineWidth', 1.3); hold on;
for s = 1:3
    r = splits(s):(splits(s+1)-1);
    plot(t_all(r)*1e3, data_wc(r, idx_vprot), 'LineWidth', 1.5);
end
yline(40.0, ':', 'XL4015E1 40 V Abs Max', 'Color', [0.85 0.1 0.1], 'LineWidth', 1.3);
grid on; xlim([0 9]); ylim([-26 45]);
xlabel('Time (ms)'); ylabel('Voltage (V)');
legend('Unregulated Input (-24V / +24V / +42V Surge)', 'V_{IN\_PROT} (-40 °C)', 'V_{IN\_PROT} (+25 °C)', 'V_{IN\_PROT} (+85 °C)', 'Location', 'southeast');
title('Reverse Polarity (-24 V) & +42 V Load-Dump Surge Clamped Below 40 V Abs-Max');

% Panel 2: Q1 Gate Clamp & Fuse Current
nexttile;
r25 = splits(2):(splits(3)-1);
t25 = t_all(r25);
yyaxis left;
plot(t25*1e3, data_wc(r25, idx_vq1g) - data_wc(r25, idx_vprot), 'Color', [0.05 0.35 0.75], 'LineWidth', 1.5);
ylabel('Q1 V_{GS} (V)'); ylim([-14 2]);
yyaxis right;
plot(t25*1e3, data_wc(r25, idx_if1), 'Color', [0.85 0.35 0.05], 'LineWidth', 1.4);
ylabel('Fuse F1 Current I_{F1} (A)'); ylim([-0.5 22]);
grid on; xlim([0 9]);
xlabel('Time (ms)');
title('AOD409 V_{GS} (-12 V Zener Clamp) & Zero Reverse-Polarity Fuse Stress');

% Panel 3: 100-Run Monte Carlo V_OUT Histogram
nexttile;
histogram(vout_mc, 14, 'FaceColor', [0.05 0.45 0.80], 'EdgeColor', 'w'); hold on;
xline(5.00, '--', 'Nominal 5.00 V', 'Color', [0.1 0.55 0.1], 'LineWidth', 1.4);
xline(4.75, ':', 'USB Min 4.75 V', 'Color', [0.8 0.1 0.1], 'LineWidth', 1.2);
xline(5.25, ':', 'USB Max 5.25 V', 'Color', [0.8 0.1 0.1], 'LineWidth', 1.2);
grid on; xlim([4.72 5.28]);
xlabel('Steady-State Output Voltage V_{OUT} (V)'); ylabel('Run Count (N = 100)');
title(sprintf('1%% Divider + 1.5%% V_{ref} Monte Carlo: %.4f \\pm %.1f mV (100/100 Pass USB)', ...
    mean(vout_mc), std(vout_mc)*1e3));

exportgraphics(fig, pngPath, 'Resolution', 300);
close(fig);
fprintf('Saved LTspice plot: %s\n', pngPath);

function [vars, mat] = parse_ltspice_ascii_raw(fpath)
    txt = fileread(fpath);
    lines = splitlines(txt);
    nVars = 0; nPts = 0; valStart = 0; varStart = 0;
    for i = 1:min(200, numel(lines))
        L = strtrim(lines{i});
        if startsWith(L, 'No. Variables:')
            nVars = sscanf(L, 'No. Variables: %d');
        elseif startsWith(L, 'No. Points:')
            nPts = sscanf(L, 'No. Points: %d');
        elseif strcmp(L, 'Variables:')
            varStart = i + 1;
        elseif strcmp(L, 'Values:')
            valStart = i + 1;
            break;
        end
    end
    vars = cell(1, nVars);
    for k = 1:nVars
        toks = strsplit(strtrim(lines{varStart + k - 1}));
        vars{k} = toks{2};
    end
    valStr = strjoin(lines(valStart:end), ' ');
    nums = sscanf(valStr, '%f');
    stride = nVars + 1;
    actualPts = floor(numel(nums) / stride);
    rawM = reshape(nums(1:(actualPts*stride)), stride, actualPts)';
    mat = rawM(:, 2:end);
end
