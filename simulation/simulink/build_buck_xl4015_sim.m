%% XL4015E1 Buck Converter Rev 2.0 - Native Simulink Switching Simulation
% Hardware parameters matched to XL4015_Buck_Rev2.0 (75 x 35 mm, 2 oz Cu):
%   VIN = 24.0 V, F1 + Q1 (AOD409) path = 0.07 Ohm, XL4015E1 Rsw = 0.05 Ohm
%   CR2 (B560C-13-F) Vf = 0.50 V, Rd = 0.03 Ohm
%   L1 (SRP1265A-470M) L = 47 uH, DCR = 0.055 Ohm
%   Cout = 470 uF (EEE-FK1C471P) + 2x22 uF MLCC = 514 uF, ESR_eff = 0.018 Ohm
%   Feedback: R2 = 3.3 kOhm, R3 = 1.1 kOhm (k_fb = 0.25, Vref = 1.25 V -> 5.00 V)
%   f_sw = 180 kHz, dynamic load step: 0.5 A -> 3.0 A at t = 10 ms

clear; clc; close all;

outDir = fileparts(mfilename('fullpath'));
if isempty(outDir), outDir = pwd; end
modelName = 'XL4015_Buck_Rev2';
slxPath = fullfile(outDir, [modelName '.slx']);
pngPath = fullfile(outDir, 'XL4015_Buck_Sim_Results.png');

if bdIsLoaded(modelName)
    close_system(modelName, 0);
end
if exist(slxPath, 'file')
    delete(slxPath);
end

%% Hardware Parameters (stored in Model Workspace)
V_IN     = 24.0;
R_in     = 0.07;      % F1 (4A fuse) + Q1 (AOD409)
R_sw     = 0.05;      % XL4015E1 internal switch
V_f      = 0.50;      % CR2 (B560C-13-F) forward drop
R_diode  = 0.03;      % CR2 dynamic resistance
f_sw     = 180e3;     % 180 kHz switching frequency
L_val    = 47e-6;     % L1 (SRP1265A-470M)
R_DCR    = 0.055;     % L1 DC resistance
C_out    = 514e-6;    % 470 uF electrolytic + 44 uF MLCC
R_ESR    = 0.018;     % Effective parallel ESR
k_fb     = 1.1 / (3.3 + 1.1); % 0.25
V_ref    = 1.25;      % XL4015 reference
R_load1  = 10.0;      % 0.5 A at 5.0 V
R_load2  = 5.0 / 3.0; % 3.0 A at 5.0 V (1.6667 Ohm)

% PID Controller with 2 ms soft-start (tuned for 180 kHz Buck LC = 47uH/514uF)
Kp_ctrl  = 0.35;
Ki_ctrl  = 280.0;
Kd_ctrl  = 1.5e-4;
N_ctrl   = 20000.0;
t_ss     = 0.002;

%% Build Simulink Model
new_system(modelName);
load_system(modelName);

% Assign parameters to Model Workspace so .slx is 100% self-contained
hws = get_param(modelName, 'ModelWorkspace');
vars = {'V_IN','R_in','R_sw','V_f','R_diode','f_sw','L_val','R_DCR', ...
        'C_out','R_ESR','k_fb','V_ref','R_load1','R_load2','Kp_ctrl','Ki_ctrl','Kd_ctrl','N_ctrl','t_ss'};
for k = 1:numel(vars)
    hws.assignin(vars{k}, eval(vars{k}));
end

% Solver settings
set_param(modelName, ...
    'SolverType', 'Variable-step', ...
    'Solver', 'ode23t', ...
    'StartTime', '0.0', ...
    'StopTime', '0.020', ...
    'MaxStep', '250e-9', ...
    'RelTol', '1e-4', ...
    'AbsTol', '1e-6', ...
    'SaveTime', 'on', ...
    'TimeSaveName', 'tout', ...
    'SaveOutput', 'on', ...
    'OutputSaveName', 'yout', ...
    'SaveFormat', 'Dataset');

%% 1. Subsystem: Feedback_PI_Controller
subCtrl = [modelName '/Feedback_PI_Controller'];
add_block('simulink/Ports & Subsystems/Subsystem', subCtrl);
delete_line(subCtrl, 'In1/1', 'Out1/1');
set_param([subCtrl '/In1'], 'Name', 'V_OUT');
set_param([subCtrl '/Out1'], 'Name', 'Duty');

add_block('simulink/Sources/Ramp', [subCtrl '/SS_Ramp'], ...
    'Slope', 'V_ref / t_ss', 'Start', '0', 'InitialOutput', '0');
add_block('simulink/Discontinuities/Saturation', [subCtrl '/Vref_Clamp'], ...
    'UpperLimit', 'V_ref', 'LowerLimit', '0');
add_block('simulink/Math Operations/Gain', [subCtrl '/FB_Divider'], 'Gain', 'k_fb');
add_block('simulink/Math Operations/Sum', [subCtrl '/ErrSum'], 'Inputs', '+-');
add_block('simulink/Continuous/PID Controller', [subCtrl '/PI_Regulator'], ...
    'Controller', 'PID', ...
    'P', 'Kp_ctrl', ...
    'I', 'Ki_ctrl', ...
    'D', 'Kd_ctrl', ...
    'N', 'N_ctrl', ...
    'InitialConditionForIntegrator', '0.0', ...
    'InitialConditionForFilter', '0.0', ...
    'LimitOutput', 'on', ...
    'UpperSaturationLimit', '0.85', ...
    'LowerSaturationLimit', '0.0', ...
    'AntiWindupMode', 'clamping');

add_line(subCtrl, 'SS_Ramp/1', 'Vref_Clamp/1');
add_line(subCtrl, 'V_OUT/1', 'FB_Divider/1');
add_line(subCtrl, 'Vref_Clamp/1', 'ErrSum/1');
add_line(subCtrl, 'FB_Divider/1', 'ErrSum/2');
add_line(subCtrl, 'ErrSum/1', 'PI_Regulator/1');
add_line(subCtrl, 'PI_Regulator/1', 'Duty/1');
Simulink.BlockDiagram.arrangeSystem(subCtrl);

%% 2. Subsystem: PWM_Generator_180kHz
subPWM = [modelName '/PWM_Generator_180kHz'];
add_block('simulink/Ports & Subsystems/Subsystem', subPWM);
delete_line(subPWM, 'In1/1', 'Out1/1');
set_param([subPWM '/In1'], 'Name', 'Duty');
set_param([subPWM '/Out1'], 'Name', 'PWM');

add_block('simulink/Sources/Clock', [subPWM '/Clock']);
add_block('simulink/Math Operations/Gain', [subPWM '/Freq'], 'Gain', 'f_sw');
add_block('simulink/Sources/Constant', [subPWM '/One'], 'Value', '1.0');
add_block('simulink/Math Operations/Math Function', [subPWM '/Sawtooth'], 'Operator', 'rem');
add_block('simulink/Logic and Bit Operations/Relational Operator', [subPWM '/Cmp'], ...
    'Operator', '>=');
add_block('simulink/Signal Attributes/Data Type Conversion', [subPWM '/ToDouble'], ...
    'OutDataTypeStr', 'double');

add_line(subPWM, 'Clock/1', 'Freq/1');
add_line(subPWM, 'Freq/1', 'Sawtooth/1');
add_line(subPWM, 'One/1', 'Sawtooth/2');
add_line(subPWM, 'Duty/1', 'Cmp/1');
add_line(subPWM, 'Sawtooth/1', 'Cmp/2');
add_line(subPWM, 'Cmp/1', 'ToDouble/1');
add_line(subPWM, 'ToDouble/1', 'PWM/1');
Simulink.BlockDiagram.arrangeSystem(subPWM);

%% 3. Subsystem: Dynamic_Load
subLoad = [modelName '/Dynamic_Load'];
add_block('simulink/Ports & Subsystems/Subsystem', subLoad);
delete_line(subLoad, 'In1/1', 'Out1/1');
delete_block([subLoad '/In1']);
set_param([subLoad '/Out1'], 'Name', 'R_load');

add_block('simulink/Sources/Step', [subLoad '/LoadStep'], ...
    'Time', '0.010', 'Before', 'R_load1', 'After', 'R_load2');
add_line(subLoad, 'LoadStep/1', 'R_load/1');
Simulink.BlockDiagram.arrangeSystem(subLoad);

%% 4. Subsystem: Buck_Power_Stage
subPlant = [modelName '/Buck_Power_Stage'];
add_block('simulink/Ports & Subsystems/Subsystem', subPlant);
delete_line(subPlant, 'In1/1', 'Out1/1');
set_param([subPlant '/In1'], 'Name', 'PWM');
set_param([subPlant '/Out1'], 'Name', 'V_OUT');
add_block('simulink/Sources/In1', [subPlant '/R_load']);
add_block('simulink/Sinks/Out1', [subPlant '/I_L']);
add_block('simulink/Sinks/Out1', [subPlant '/I_LOAD']);
add_block('simulink/Sinks/Out1', [subPlant '/I_IN']);

% State integrators
add_block('simulink/Continuous/Integrator', [subPlant '/Int_IL'], ...
    'InitialCondition', '0', 'LimitOutput', 'on', ...
    'LowerSaturationLimit', '0', 'UpperSaturationLimit', '25');
add_block('simulink/Continuous/Integrator', [subPlant '/Int_VC'], ...
    'InitialCondition', '0', 'LimitOutput', 'on', ...
    'LowerSaturationLimit', '0', 'UpperSaturationLimit', '60');

% V_OUT = (V_C + I_L * R_ESR) / (1 + R_ESR / R_load)
add_block('simulink/Math Operations/Gain', [subPlant '/G_ESR'], 'Gain', 'R_ESR');
add_block('simulink/Math Operations/Sum', [subPlant '/Vout_Num'], 'Inputs', '++');
add_block('simulink/Sources/Constant', [subPlant '/C_ESR'], 'Value', 'R_ESR');
add_block('simulink/Sources/Constant', [subPlant '/One'], 'Value', '1.0');
add_block('simulink/Math Operations/Divide', [subPlant '/ESR_div_R']);
add_block('simulink/Math Operations/Sum', [subPlant '/Vout_Den'], 'Inputs', '++');
add_block('simulink/Math Operations/Divide', [subPlant '/Calc_VOUT']);

add_line(subPlant, 'Int_IL/1', 'G_ESR/1');
add_line(subPlant, 'Int_VC/1', 'Vout_Num/1');
add_line(subPlant, 'G_ESR/1', 'Vout_Num/2');
add_line(subPlant, 'C_ESR/1', 'ESR_div_R/1');
add_line(subPlant, 'R_load/1', 'ESR_div_R/2');
add_line(subPlant, 'One/1', 'Vout_Den/1');
add_line(subPlant, 'ESR_div_R/1', 'Vout_Den/2');
add_line(subPlant, 'Vout_Num/1', 'Calc_VOUT/1');
add_line(subPlant, 'Vout_Den/1', 'Calc_VOUT/2');

% I_LOAD = V_OUT / R_load
add_block('simulink/Math Operations/Divide', [subPlant '/Calc_ILOAD']);
add_line(subPlant, 'Calc_VOUT/1', 'Calc_ILOAD/1');
add_line(subPlant, 'R_load/1', 'Calc_ILOAD/2');

% dV_C/dt = (I_L - I_LOAD) / C_out
add_block('simulink/Math Operations/Sum', [subPlant '/CapCurr'], 'Inputs', '+-');
add_block('simulink/Math Operations/Gain', [subPlant '/InvC'], 'Gain', '1/C_out');
add_line(subPlant, 'Int_IL/1', 'CapCurr/1');
add_line(subPlant, 'Calc_ILOAD/1', 'CapCurr/2');
add_line(subPlant, 'CapCurr/1', 'InvC/1');
add_line(subPlant, 'InvC/1', 'Int_VC/1');

% V_on = V_IN - I_L*(R_in + R_sw)
add_block('simulink/Sources/Constant', [subPlant '/C_VIN'], 'Value', 'V_IN');
add_block('simulink/Math Operations/Gain', [subPlant '/Drop_ON'], 'Gain', 'R_in + R_sw');
add_block('simulink/Math Operations/Sum', [subPlant '/Calc_Von'], 'Inputs', '+-');
add_line(subPlant, 'C_VIN/1', 'Calc_Von/1');
add_line(subPlant, 'Int_IL/1', 'Drop_ON/1');
add_line(subPlant, 'Drop_ON/1', 'Calc_Von/2');

% V_fw = -V_f - I_L*R_diode
add_block('simulink/Sources/Constant', [subPlant '/C_Vf'], 'Value', '-V_f');
add_block('simulink/Math Operations/Gain', [subPlant '/Drop_FW'], 'Gain', 'R_diode');
add_block('simulink/Math Operations/Sum', [subPlant '/Calc_Vfw'], 'Inputs', '+-');
add_line(subPlant, 'C_Vf/1', 'Calc_Vfw/1');
add_line(subPlant, 'Int_IL/1', 'Drop_FW/1');
add_line(subPlant, 'Drop_FW/1', 'Calc_Vfw/2');

% Switch DCM: if I_L > 1e-4 -> V_fw else V_OUT
add_block('simulink/Signal Routing/Switch', [subPlant '/Sw_DCM'], ...
    'Criteria', 'u2 > Threshold', 'Threshold', '1e-4');
add_line(subPlant, 'Calc_Vfw/1', 'Sw_DCM/1');
add_line(subPlant, 'Int_IL/1', 'Sw_DCM/2');
add_line(subPlant, 'Calc_VOUT/1', 'Sw_DCM/3');

% Switch PWM: if PWM > 0.5 -> V_on else V_off
add_block('simulink/Signal Routing/Switch', [subPlant '/Sw_PWM'], ...
    'Criteria', 'u2 > Threshold', 'Threshold', '0.5');
add_line(subPlant, 'Calc_Von/1', 'Sw_PWM/1');
add_line(subPlant, 'PWM/1', 'Sw_PWM/2');
add_line(subPlant, 'Sw_DCM/1', 'Sw_PWM/3');

% dI_L/dt = (V_SW - V_OUT - I_L*R_DCR) / L
add_block('simulink/Math Operations/Gain', [subPlant '/Drop_DCR'], 'Gain', 'R_DCR');
add_block('simulink/Math Operations/Sum', [subPlant '/IndVolt'], 'Inputs', '+--');
add_block('simulink/Math Operations/Gain', [subPlant '/InvL'], 'Gain', '1/L_val');
add_line(subPlant, 'Sw_PWM/1', 'IndVolt/1');
add_line(subPlant, 'Calc_VOUT/1', 'IndVolt/2');
add_line(subPlant, 'Int_IL/1', 'Drop_DCR/1');
add_line(subPlant, 'Drop_DCR/1', 'IndVolt/3');
add_line(subPlant, 'IndVolt/1', 'InvL/1');
add_line(subPlant, 'InvL/1', 'Int_IL/1');

% I_IN = (PWM > 0.5) ? I_L : 0
add_block('simulink/Sources/Constant', [subPlant '/Zero'], 'Value', '0');
add_block('simulink/Signal Routing/Switch', [subPlant '/Sw_Iin'], ...
    'Criteria', 'u2 > Threshold', 'Threshold', '0.5');
add_line(subPlant, 'Int_IL/1', 'Sw_Iin/1');
add_line(subPlant, 'PWM/1', 'Sw_Iin/2');
add_line(subPlant, 'Zero/1', 'Sw_Iin/3');

% Plant Outputs
add_line(subPlant, 'Calc_VOUT/1', 'V_OUT/1');
add_line(subPlant, 'Int_IL/1', 'I_L/1');
add_line(subPlant, 'Calc_ILOAD/1', 'I_LOAD/1');
add_line(subPlant, 'Sw_Iin/1', 'I_IN/1');
Simulink.BlockDiagram.arrangeSystem(subPlant);

%% 5. Top-Level Wiring + Outports + Scopes
add_block('simulink/Sinks/Out1', [modelName '/Out_VOUT']);
add_block('simulink/Sinks/Out1', [modelName '/Out_IL']);
add_block('simulink/Sinks/Out1', [modelName '/Out_ILOAD']);
add_block('simulink/Sinks/Out1', [modelName '/Out_IIN']);
add_block('simulink/Sinks/Out1', [modelName '/Out_Duty']);

add_block('simulink/Sinks/Scope', [modelName '/Scope_Buck'], 'NumInputPorts', '3');

add_line(modelName, 'Feedback_PI_Controller/1', 'PWM_Generator_180kHz/1');
add_line(modelName, 'PWM_Generator_180kHz/1', 'Buck_Power_Stage/1');
add_line(modelName, 'Dynamic_Load/1', 'Buck_Power_Stage/2');
add_line(modelName, 'Buck_Power_Stage/1', 'Feedback_PI_Controller/1');

add_line(modelName, 'Buck_Power_Stage/1', 'Out_VOUT/1');
add_line(modelName, 'Buck_Power_Stage/2', 'Out_IL/1');
add_line(modelName, 'Buck_Power_Stage/3', 'Out_ILOAD/1');
add_line(modelName, 'Buck_Power_Stage/4', 'Out_IIN/1');
add_line(modelName, 'Feedback_PI_Controller/1', 'Out_Duty/1');

add_line(modelName, 'Buck_Power_Stage/1', 'Scope_Buck/1');
add_line(modelName, 'Buck_Power_Stage/2', 'Scope_Buck/2');
add_line(modelName, 'Buck_Power_Stage/3', 'Scope_Buck/3');

Simulink.BlockDiagram.arrangeSystem(modelName);
save_system(modelName, slxPath);

%% Run Simulation
tic;
simOut = sim(modelName);
elapsed = toc;
fprintf('Simulation completed in %.2f s\n', elapsed);

t     = simOut.tout;
Vout  = simOut.yout{1}.Values.Data;
IL    = simOut.yout{2}.Values.Data;
Iload = simOut.yout{3}.Values.Data;
Iin   = simOut.yout{4}.Values.Data;
Duty  = simOut.yout{5}.Values.Data;

%% Compute Verified Engineering Metrics
idx_05A = (t >= 0.008) & (t <= 0.0098);
idx_30A = (t >= 0.018) & (t <= 0.0198);
idx_step = (t >= 0.010) & (t <= 0.015);
idx_zoom = (t >= 0.01800) & (t <= 0.01804);

vout_05A_mean = mean(Vout(idx_05A));
vout_30A_mean = mean(Vout(idx_30A));
vout_ripple_pp_mV = (max(Vout(idx_30A)) - min(Vout(idx_30A))) * 1000;
il_ripple_pp_A    = max(IL(idx_30A)) - min(IL(idx_30A));
il_30A_mean       = mean(IL(idx_30A));
undershoot_mV     = (vout_05A_mean - min(Vout(idx_step))) * 1000;
startup_overshoot = (max(Vout(t < 0.010)) - 5.0) * 1000;

% Exact time-weighted average power over integer switching periods in [18 ms, 19.5 ms]
idx_eff = (t >= 0.0180) & (t <= 0.0195);
P_out_avg = trapz(t(idx_eff), Vout(idx_eff) .* Iload(idx_eff)) / (t(find(idx_eff,1,'last')) - t(find(idx_eff,1,'first')));
P_in_avg  = trapz(t(idx_eff), V_IN * Iin(idx_eff)) / (t(find(idx_eff,1,'last')) - t(find(idx_eff,1,'first')));
eff_30A   = 100 * P_out_avg / P_in_avg;

fprintf('--- XL4015 BUCK REV 2.0 METRICS ---\n');
fprintf('Vout @ 0.5A (8-9.8ms)   : %.4f V\n', vout_05A_mean);
fprintf('Vout @ 3.0A (18-19.8ms) : %.4f V\n', vout_30A_mean);
fprintf('Vout Ripple (p-p @ 3A)  : %.2f mV\n', vout_ripple_pp_mV);
fprintf('IL Ripple   (p-p @ 3A)  : %.3f A (mean %.3f A)\n', il_ripple_pp_A, il_30A_mean);
fprintf('Startup Overshoot       : %.1f mV\n', startup_overshoot);
fprintf('Load Step Undershoot    : %.1f mV\n', undershoot_mV);
fprintf('Efficiency @ 3.0A       : %.2f %% (Pout=%.2fW, Pin=%.2fW)\n', eff_30A, P_out_avg, P_in_avg);
fprintf('Steady Duty @ 3.0A      : %.3f\n', mean(Duty(idx_30A)));

%% Export 300 DPI Multi-Panel Figure (Force Light Theme in R2026b)
fig = figure('Color', 'w', 'Position', [100 100 1400 850], 'Visible', 'off');
try theme(fig, 'light'); catch; end
tl = tiledlayout(2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
title(tl, 'XL4015E1 Buck Converter Rev 2.0 — Simulink Switching Simulation (V_{IN}=24V, V_{OUT}=5.0V, f_{sw}=180kHz)', ...
    'FontSize', 13, 'FontWeight', 'bold', 'Color', [0.1 0.1 0.1]);

% Panel 1: V_OUT Transient + Load Step
nexttile;
plot(t*1e3, Vout, 'Color', [0.05 0.35 0.75], 'LineWidth', 1.4); hold on;
yline(5.00, '--', '5.00 V Target', 'Color', [0.2 0.6 0.2], 'LineWidth', 1.1);
xline(10.0, ':', '0.5 A -> 3.0 A Step', 'Color', [0.8 0.2 0.2], 'LineWidth', 1.2, 'LabelVerticalAlignment', 'bottom');
grid on; ylim([0 6.0]); xlim([0 20]);
xlabel('Time (ms)'); ylabel('Output Voltage V_{OUT} (V)');
title('Output Voltage Startup & Load-Step Transient');

% Panel 2: Inductor & Load Current
nexttile;
plot(t*1e3, IL, 'Color', [0.85 0.35 0.05], 'LineWidth', 0.9); hold on;
plot(t*1e3, Iload, 'Color', [0.1 0.1 0.1], 'LineWidth', 1.5);
grid on; xlim([0 20]); ylim([0 max(IL)*1.15]);
xlabel('Time (ms)'); ylabel('Current (A)');
legend('Inductor Current I_L', 'Load Current I_{LOAD}', 'Location', 'northwest');
title('Inductor Current & Dynamic Load Step (0.5 A \rightarrow 3.0 A)');

% Panel 3: Zoomed 180 kHz Switching Ripple at 3.0 A
nexttile;
yyaxis left;
plot((t(idx_zoom)-0.018)*1e6, (Vout(idx_zoom)-vout_30A_mean)*1e3, 'Color', [0.05 0.35 0.75], 'LineWidth', 1.5);
ylabel('AC Output Ripple \DeltaV_{OUT} (mV)');
yyaxis right;
plot((t(idx_zoom)-0.018)*1e6, IL(idx_zoom), 'Color', [0.85 0.35 0.05], 'LineWidth', 1.3);
ylabel('Inductor Current I_L (A)');
grid on; xlim([0 40]);
xlabel('Time Offset from 18.00 ms (\mus)');
title(sprintf('Steady-State 180 kHz Ripple @ 3.0 A (\\DeltaV_{pp} = %.1f mV, \\DeltaI_L = %.2f A)', ...
    vout_ripple_pp_mV, il_ripple_pp_A));

% Panel 4: Engineering Metrics Summary Box
nexttile; axis off;
summaryText = {
    'XL4015 Buck Rev 2.0 — Verified Simulation Metrics', ...
    '--------------------------------------------------', ...
    sprintf('Input Voltage (V_{IN})       : %.1f V DC', V_IN), ...
    sprintf('Switching Frequency (f_{sw}) : %.0f kHz', f_sw/1e3), ...
    sprintf('V_{OUT} @ 0.5 A              : %.4f V', vout_05A_mean), ...
    sprintf('V_{OUT} @ 3.0 A              : %.4f V', vout_30A_mean), ...
    sprintf('Output Ripple (p-p @ 3 A)    : %.2f mV', vout_ripple_pp_mV), ...
    sprintf('Inductor Ripple (p-p @ 3 A)  : %.3f A', il_ripple_pp_A), ...
    sprintf('Startup Overshoot            : %.1f mV', startup_overshoot), ...
    sprintf('Load-Step Undershoot         : %.1f mV', undershoot_mV), ...
    sprintf('Simulated Efficiency @ 3.0 A : %.2f %% (%.2f W / %.2f W)', eff_30A, P_out_avg, P_in_avg), ...
    sprintf('Model Solver / Runtime       : ode23t / %.2f s', elapsed)
};
text(0.05, 0.92, summaryText, 'VerticalAlignment', 'top', 'FontName', 'Consolas', ...
    'FontSize', 10.5, 'Color', [0.1 0.1 0.1], 'BackgroundColor', [0.97 0.98 1.0], 'EdgeColor', [0.7 0.75 0.85], 'Margin', 10);

exportgraphics(fig, pngPath, 'Resolution', 300);
close(fig);
close_system(modelName, 1);
fprintf('Saved model: %s\nSaved plot : %s\n', slxPath, pngPath);
