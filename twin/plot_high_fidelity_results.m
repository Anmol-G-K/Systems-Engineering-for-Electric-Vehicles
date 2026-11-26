%% plot_high_fidelity_results
% Runs the high-fidelity PMSM twin if needed, then writes legended PNGs.
here = fileparts(mfilename('fullpath'));
if isempty(here), here = pwd; end
if ~exist('simOut','var')
    run(fullfile(here,'high_fidelity_init.m'));
    simOut = sim('SyrosEV_HighFidelity','StopTime','1180', ...
        'ReturnWorkspaceOutputs','on');
end
L = simOut.twin_log;
t = L.time;
Y = L.signals.values;
figDir = fullfile(here,'figures_high_fidelity');
if ~exist(figDir,'dir'), mkdir(figDir); end

c1 = [0.00 0.45 0.74];
c2 = [0.85 0.33 0.10];
c3 = [0.47 0.67 0.19];
c4 = [0.49 0.18 0.56];

% 1 vehicle tracking
f = figure('Visible','off','Color','w','Position',[60 60 1100 650]);
plot(t,Y(:,1),'Color',c1,'LineWidth',1.5); hold on;
plot(t,Y(:,2),'Color',c2,'LineWidth',1.2);
plot(t,Y(:,3),'Color',c3,'LineWidth',1.0);
grid on; xlabel('Time (s)'); ylabel('Speed (m/s) / torque (N m)');
legend({'MIDC reference speed (m/s)','Vehicle speed (m/s)', ...
    'Motor torque command (N m)'},'Location','best');
title('High-fidelity PMSM twin: MIDC vehicle tracking');
exportgraphics(f,fullfile(figDir,'vehicle_tracking.png'),'Resolution',180);
close(f);

% 2 battery
f = figure('Visible','off','Color','w','Position',[80 80 1100 800]);
subplot(4,1,1);
plot(t,Y(:,4),'Color',c1,'LineWidth',1.2); grid on;
ylabel('Voltage (V)'); legend('Pack voltage (V)','Location','best');
title('High-fidelity PMSM twin: battery voltage');
subplot(4,1,2);
plot(t,Y(:,5),'Color',c2,'LineWidth',1.2); grid on;
ylabel('Current (A)'); legend('Discharge current (A)','Location','best');
title('High-fidelity PMSM twin: battery current');
subplot(4,1,3);
plot(t,Y(:,6),'Color',c3,'LineWidth',1.2); grid on;
ylabel('SOC'); legend('State of charge','Location','best');
title('High-fidelity PMSM twin: state of charge');
subplot(4,1,4);
plot(t,Y(:,7),'Color',c4,'LineWidth',1.2); grid on;
ylabel('Temperature (K)'); legend('Pack temperature (K)','Location','best');
xlabel('Time (s)');
title('High-fidelity PMSM twin: pack temperature');
exportgraphics(f,fullfile(figDir,'battery_state.png'),'Resolution',180);
close(f);

% 3 power and heat
f = figure('Visible','off','Color','w','Position',[100 100 1100 600]);
plot(t,Y(:,9)/1000,'Color',c1,'LineWidth',1.2); hold on;
plot(t,Y(:,10),'Color',c2,'LineWidth',1.2);
grid on; xlabel('Time (s)');
ylabel('Power (kW) / heat (W)');
legend({'DC power (kW)','Pack heat (W)'},'Location','best');
title('High-fidelity PMSM twin: DC power and pack heat');
exportgraphics(f,fullfile(figDir,'power_loss.png'),'Resolution',180);
close(f);

% 4 distance
refDist = cumtrapz(t,Y(:,1))/1000;
f = figure('Visible','off','Color','w','Position',[120 120 1100 600]);
plot(t,refDist,'Color',c1,'LineWidth',1.5); hold on;
plot(t,Y(:,12),'Color',c2,'LineWidth',1.5);
grid on; xlabel('Time (s)'); ylabel('Distance (km)');
legend({'MIDC reference distance (km)','Vehicle distance (km)'}, ...
    'Location','best');
title('High-fidelity PMSM twin: distance covered');
exportgraphics(f,fullfile(figDir,'distance.png'),'Resolution',180);
close(f);

% 5 motor drive
f = figure('Visible','off','Color','w','Position',[140 140 1100 600]);
plot(t,Y(:,8),'Color',c1,'LineWidth',1.2); hold on;
plot(t,Y(:,3),'Color',c2,'LineWidth',1.2);
plot(t,Y(:,9)/1000,'Color',c3,'LineWidth',1.2);
grid on; xlabel('Time (s)');
ylabel('Speed (rad/s) / torque (N m) / power (kW)');
legend({'Motor speed (rad/s)','Motor torque command (N m)','DC power (kW)'}, ...
    'Location','best');
title('High-fidelity PMSM twin: motor and drive');
exportgraphics(f,fullfile(figDir,'motor_drive.png'),'Resolution',180);
close(f);

fprintf('Saved high-fidelity plots to %s\n',figDir);
