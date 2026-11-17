% 20S x 5P NMC battery pack
% First-order Thevenin electrical model + lumped thermal model
%
% Sign conventions:
%   I > 0 : discharge
%   I < 0 : charging / regenerative braking
%   P > 0 : discharge demand
%   P < 0 : regenerative power
%
% Outputs:
%   1. Pack voltage, current, SOC, temperature, power and energy
%   2. Cell voltage, current and polarization voltage
%   3. Constraint margins and violation checks
%   4. Separate constrained/unconstrained power-tracking diagnostics
%   5. CSV file with all simulation results
%
% IMPORTANT:
% Parameters and load profile are illustrative. Validate with measured
% cell data before using results for design, safety or research claims.

clear; clc; close all;

%% 1. PACK PARAMETERS
p.Ns = 20;
p.Np = 5;
p.Ncells = p.Ns*p.Np;

p.Vcell_nom = 3.6;          % V
p.Qcell_Ah = 4.0;            % Ah per cell
p.P_rated_W = 3000;          % W

p.Icell_dis_max = 20;        % A per cell, illustrative
p.Icell_chg_max = 4;         % A per cell, illustrative

p.SOC0 = 0.90;
p.SOC_min = 0.10;
p.SOC_max = 0.90;

p.Vcell_min = 2.80;          % V, verify cell datasheet
p.Vcell_max = 4.20;          % V, verify cell datasheet

p.T0_C = 25;
p.Tamb_C = 25;
p.T_min_C = 0;
p.T_derate_C = 40;
p.T_max_C = 55;

% First-order Thevenin parameters per cell
p.R0 = 0.018;                % ohm
p.R1 = 0.012;                % ohm
p.C1 = 2400;                 % F

% Single-node thermal parameters per cell
p.m_cell = 0.070;            % kg
p.cp = 950;                  % J/(kg K)
p.Cth = p.m_cell*p.cp;       % J/K
p.Rth = 2.0;                 % K/W

% Entropic heat coefficient; zero unless measured data are available
p.dUdT = 0;                  % V/K

% Simulation
p.dt = 1;                    % s
p.tEnd = 3600;               % s
p.saveCSV = true;

% Numerical tolerances
p.currentTol_A = 1e-7;
p.voltageTol_V = 1e-6;
p.powerTol_W = 1e-6;

%% 2. PACK DESIGN CALCULATIONS
Vnom = p.Ns*p.Vcell_nom;
Qpack_Ah = p.Np*p.Qcell_Ah;
Enom_Wh = Vnom*Qpack_Ah;

Ipack_dis_max = p.Np*p.Icell_dis_max;
Ipack_chg_max = p.Np*p.Icell_chg_max;
Ipack_rated = p.P_rated_W/Vnom;

fprintf('\n====================================================\n');
fprintf('          EV BATTERY PACK DESIGN SUMMARY\n');
fprintf('====================================================\n');
fprintf('Pack configuration        : %dS x %dP\n',p.Ns,p.Np);
fprintf('Number of cells            : %d\n',p.Ncells);
fprintf('Nominal pack voltage       : %.2f V\n',Vnom);
fprintf('Pack capacity              : %.2f Ah\n',Qpack_Ah);
fprintf('Nominal energy             : %.3f kWh\n',Enom_Wh/1000);
fprintf('Rated power                : %.2f kW\n',p.P_rated_W/1000);
fprintf('Rated current at nominal V : %.2f A\n',Ipack_rated);
fprintf('Maximum discharge current  : %.2f A\n',Ipack_dis_max);
fprintf('Maximum charge current     : %.2f A\n',Ipack_chg_max);

if Ipack_rated > Ipack_dis_max
    warning('Rated pack current exceeds configured discharge current limit.');
end

%% 3. ILLUSTRATIVE CELL OCV-SOC CHARACTERISTIC
% Replace with experimentally measured OCV-SOC data.
soc_bp = [0 .05 .10 .20 .30 .40 .50 .60 .70 .80 .90 1.0];

ocv_bp = [3.00 3.25 3.42 3.55 3.62 3.67 ...
          3.71 3.75 3.81 3.90 4.02 4.20];

%% 4. SYNTHETIC DRIVE/LOAD PROFILE
% Repeating 120-second profile, including regenerative braking.
% This is NOT a measured drive cycle.

t = (0:p.dt:p.tEnd)';
N = numel(t);
phase = mod(t,120);

Pdem = zeros(N,1);

Pdem(phase < 20) = 450;
Pdem(phase >= 20 & phase < 45) = 1200;
Pdem(phase >= 45 & phase < 60) = 2200;
Pdem(phase >= 60 & phase < 70) = 700;
Pdem(phase >= 70 & phase < 95) = -800;
Pdem(phase >= 95 & phase < 110) = 1500;
Pdem(phase >= 110) = 250;

Pdem = max(min(Pdem,p.P_rated_W),-0.5*p.P_rated_W);

%% 5. PREALLOCATE ARRAYS
SOC = zeros(N,1);
Tcell = zeros(N,1);
Vpol = zeros(N,1);
OCV = zeros(N,1);

Vcell = zeros(N,1);
Vpack = zeros(N,1);
Icell = zeros(N,1);
Ipack = zeros(N,1);

Pterminal = zeros(N,1);
Perror = zeros(N,1);
Qgen_cell = zeros(N,1);

Edis = zeros(N,1);
Eregen = zeros(N,1);

I_dis_allowed = zeros(N,1);
I_chg_allowed = zeros(N,1);

VmarginLow = zeros(N,1);
VmarginHigh = zeros(N,1);
SOCmarginLow = zeros(N,1);
SOCmarginHigh = zeros(N,1);
TmarginDerate = zeros(N,1);
TmarginMax = zeros(N,1);

currentLimited = false(N,1);
voltageLimited = false(N,1);
socLimited = false(N,1);
thermalLimited = false(N,1);
powerInfeasible = false(N,1);
powerTrackingLimited = false(N,1);
requestedPowerZeroed = false(N,1);

SOC(1) = min(max(p.SOC0,p.SOC_min),p.SOC_max);
Tcell(1) = p.T0_C;
Vpol(1) = 0;

%% 6. ELECTROTHERMAL SIMULATION
for k = 1:N

    z = min(max(SOC(k),0),1);
    Tk = Tcell(k);
    vp = Vpol(k);

    % Open-circuit voltage
    ocv = interp1(soc_bp,ocv_bp,z,'linear');
    OCV(k) = ocv;

    % Illustrative resistance temperature dependence
    tempFactor = 1 + 0.012*abs(Tk-25);
    R0 = p.R0*tempFactor;
    R1 = p.R1*tempFactor;
    C1 = p.C1;

    % Thermal derating
    thermalFactor = 1;

    if Tk >= p.T_derate_C
        thermalFactor = max(0, ...
            (p.T_max_C-Tk)/(p.T_max_C-p.T_derate_C));
    end

    if Tk <= p.T_min_C || Tk >= p.T_max_C
        thermalFactor = 0;
    end

    thermalLimited(k) = thermalFactor < 1-1e-12;

    IdisLim = Ipack_dis_max*thermalFactor;
    IchgLim = Ipack_chg_max*thermalFactor;

    % Cell voltage equation:
    % Vcell = OCV - Vpol - Icell*R0
    Vbase = ocv-vp;

    % Instantaneous voltage-derived current limits
    IdisByVoltage = max(0,(Vbase-p.Vcell_min)/R0);
    IchgByVoltage = max(0,(p.Vcell_max-Vbase)/R0);

    if IdisByVoltage < IdisLim/p.Np
        voltageLimited(k) = true;
    end
    if IchgByVoltage < IchgLim/p.Np
        voltageLimited(k) = true;
    end

    IdisLim = min(IdisLim,p.Np*IdisByVoltage);
    IchgLim = min(IchgLim,p.Np*IchgByVoltage);

    % SOC boundary current limits for one time step
    IdisBySOC = max(0,(z-p.SOC_min)* ...
        p.Qcell_Ah*3600*p.Np/p.dt);

    IchgBySOC = max(0,(p.SOC_max-z)* ...
        p.Qcell_Ah*3600*p.Np/p.dt);

    IdisLim = min(IdisLim,IdisBySOC);
    IchgLim = min(IchgLim,IchgBySOC);

    I_dis_allowed(k) = IdisLim;
    I_chg_allowed(k) = IchgLim;

    % Requested terminal power
    Pcmd = Pdem(k);

    if z <= p.SOC_min+1e-12 && Pcmd > 0
        Pcmd = 0;
        socLimited(k) = true;
        requestedPowerZeroed(k) = true;
    end

    if z >= p.SOC_max-1e-12 && Pcmd < 0
        Pcmd = 0;
        socLimited(k) = true;
        requestedPowerZeroed(k) = true;
    end

    % Pack Thevenin equivalent
    VocPack = p.Ns*Vbase;
    Rpack = (p.Ns/p.Np)*R0;

    % Solve P = I*(VocPack - Rpack*I).
    % Select the low-current physical root.
    if abs(Pcmd) < 1e-12
        Irequested = 0;
    else
        disc = VocPack^2-4*Rpack*Pcmd;

        if disc < 0 || VocPack <= 0
            powerInfeasible(k) = true;

            if Pcmd > 0 && VocPack > 0
                Irequested = VocPack/(2*Rpack);
            elseif Pcmd < 0 && VocPack > 0
                Irequested = Pcmd/max(VocPack,1e-9);
            else
                Irequested = 0;
            end
        else
            Irequested = (VocPack-sqrt(disc))/(2*Rpack);
        end
    end

    % Enforce all calculated current limits
    I = min(max(Irequested,-IchgLim),IdisLim);

    if abs(I-Irequested) > p.currentTol_A
        currentLimited(k) = true;
        powerTrackingLimited(k) = true;
    end

    % Store operating point
    Ipack(k) = I;
    Icell(k) = I/p.Np;

    Vcell(k) = ocv-vp-Icell(k)*R0;
    Vpack(k) = p.Ns*Vcell(k);

    Pterminal(k) = Vpack(k)*I;
    Perror(k) = Pterminal(k)-Pdem(k);

    % Constraint margins: nonnegative means within the bound
    VmarginLow(k) = Vcell(k)-p.Vcell_min;
    VmarginHigh(k) = p.Vcell_max-Vcell(k);

    SOCmarginLow(k) = SOC(k)-p.SOC_min;
    SOCmarginHigh(k) = p.SOC_max-SOC(k);

    TmarginDerate(k) = p.T_derate_C-Tk;
    TmarginMax(k) = p.T_max_C-Tk;

    % Heat generation per cell
    qOhmic = Icell(k)^2*R0;
    qPolar = vp^2/max(R1,1e-12);
    qEntropy = -Icell(k)*(Tk+273.15)*p.dUdT;

    Qgen_cell(k) = qOhmic+qPolar+qEntropy;

    % Integrate states with forward Euler
    if k < N

        % Signed Thevenin polarization state; do not clamp to zero
        dvpol = -vp/(R1*C1)+Icell(k)/C1;
        Vpol(k+1) = vp+p.dt*dvpol;

        % Coulomb counting: positive current discharges the cell
        dSOC = -Icell(k)*p.dt/(3600*p.Qcell_Ah);
        SOC(k+1) = min(max(z+dSOC,p.SOC_min),p.SOC_max);

        % Single-node thermal equation
        dT = (Qgen_cell(k)-(Tk-p.Tamb_C)/p.Rth)/p.Cth;
        Tcell(k+1) = Tk+p.dt*dT;
    end
end

%% 7. ENERGY ACCOUNTING
% Use a consistent left-endpoint integration convention.
for k = 1:N-1
    Edis(k+1) = Edis(k)+max(Pterminal(k),0)*p.dt/3600;
    Eregen(k+1) = Eregen(k)+max(-Pterminal(k),0)*p.dt/3600;
end

EterminalNet_Wh = sum(Pterminal(1:end-1))*p.dt/3600;
ErequestedNet_Wh = sum(Pdem(1:end-1))*p.dt/3600;
netEnergyDifference_Wh = EterminalNet_Wh-ErequestedNet_Wh;

%% 8. INDEPENDENT SOC RECONSTRUCTION
SOCcheck = zeros(N,1);
SOCcheck(1) = SOC(1);

for k = 1:N-1
    dSOCcheck = -Icell(k)*p.dt/(3600*p.Qcell_Ah);
    SOCcheck(k+1) = min(max( ...
        SOCcheck(k)+dSOCcheck,p.SOC_min),p.SOC_max);
end

SOCerror_pp = 100*max(abs(SOC-SOCcheck));

%% 9. POWER-TRACKING METRICS
% The classification is based on whether the current command was clipped
% by a model constraint. Infeasible power is also reported separately.

unconstrainedSamples = ~powerTrackingLimited & ...
                       ~requestedPowerZeroed & ...
                       ~powerInfeasible;

constrainedSamples = powerTrackingLimited | ...
                     requestedPowerZeroed | ...
                     powerInfeasible;

powerMAE_all = mean(abs(Perror));
powerRMSE_all = sqrt(mean(Perror.^2));
powerMaxError_all = max(abs(Perror));

if any(unconstrainedSamples)
    powerMAE_unconstrained = mean(abs(Perror(unconstrainedSamples)));
    powerRMSE_unconstrained = sqrt(mean(Perror(unconstrainedSamples).^2));
    powerMax_unconstrained = max(abs(Perror(unconstrainedSamples)));
else
    powerMAE_unconstrained = NaN;
    powerRMSE_unconstrained = NaN;
    powerMax_unconstrained = NaN;
end

if any(constrainedSamples)
    powerMAE_constrained = mean(abs(Perror(constrainedSamples)));
    powerRMSE_constrained = sqrt(mean(Perror(constrainedSamples).^2));
    powerMax_constrained = max(abs(Perror(constrainedSamples)));
else
    powerMAE_constrained = NaN;
    powerRMSE_constrained = NaN;
    powerMax_constrained = NaN;
end

%% 10. NUMERICAL CONSTRAINT CHECKS
voltageViolation = VmarginLow < -p.voltageTol_V | ...
                   VmarginHigh < -p.voltageTol_V;

socViolation = SOCmarginLow < -1e-10 | SOCmarginHigh < -1e-10;

temperatureViolation = Tcell < p.T_min_C-1e-8 | ...
                       Tcell > p.T_max_C+1e-8;

dischargeExcess_A = max(0,max(Ipack)-Ipack_dis_max);
chargeExcess_A = max(0,min(Ipack)+Ipack_chg_max);

% Current margins relative to the dynamically allowed current
dischargeMargin = I_dis_allowed-Ipack;
chargeMargin = I_chg_allowed+Ipack;

% Only voltage/SOC/temperature margins correspond to state bounds.
% Current margins compare actual current against the allowed current
% magnitude at each sample.

%% 11. COMMAND WINDOW REPORT
fprintf('\n====================================================\n');
fprintf('             FINAL DIAGNOSTIC REPORT\n');
fprintf('====================================================\n');

fprintf('\n--- State of charge ---\n');
fprintf('Initial SOC                    : %.3f %%\n',100*SOC(1));
fprintf('Final SOC                      : %.3f %%\n',100*SOC(end));
fprintf('Minimum SOC                    : %.3f %%\n',100*min(SOC));
fprintf('Maximum SOC                    : %.3f %%\n',100*max(SOC));
fprintf('SOC reconstruction error       : %.10f percentage points\n',SOCerror_pp);
fprintf('Minimum lower SOC margin       : %.6f percentage points\n', ...
    100*min(SOCmarginLow));
fprintf('Minimum upper SOC margin       : %.6f percentage points\n', ...
    100*min(SOCmarginHigh));

fprintf('\n--- Voltage ---\n');
fprintf('Minimum cell voltage           : %.6f V\n',min(Vcell));
fprintf('Maximum cell voltage           : %.6f V\n',max(Vcell));
fprintf('Minimum lower voltage margin   : %.6f V\n',min(VmarginLow));
fprintf('Minimum upper voltage margin   : %.6f V\n',min(VmarginHigh));
fprintf('Voltage-violation samples      : %d / %d\n',nnz(voltageViolation),N);

fprintf('\n--- Current ---\n');
fprintf('Minimum pack current           : %.6f A\n',min(Ipack));
fprintf('Maximum pack current            : %.6f A\n',max(Ipack));
fprintf('Minimum discharge margin       : %.6f A\n',min(dischargeMargin));
fprintf('Minimum charge margin          : %.6f A\n',min(chargeMargin));
fprintf('Discharge-limit excess         : %.9f A\n',dischargeExcess_A);
fprintf('Charge-limit excess            : %.9f A\n',chargeExcess_A);

fprintf('\n--- Temperature ---\n');
fprintf('Minimum temperature            : %.6f degC\n',min(Tcell));
fprintf('Maximum temperature             : %.6f degC\n',max(Tcell));
fprintf('Minimum margin to derating     : %.6f degC\n',min(TmarginDerate));
fprintf('Minimum margin to max temp     : %.6f degC\n',min(TmarginMax));
fprintf('Temperature-bound violations   : %d / %d\n', ...
    nnz(temperatureViolation),N);

fprintf('\n--- Power tracking ---\n');
fprintf('All-sample MAE                 : %.9f W\n',powerMAE_all);
fprintf('All-sample RMSE                : %.9f W\n',powerRMSE_all);
fprintf('All-sample maximum error       : %.9f W\n',powerMaxError_all);
fprintf('Unconstrained sample count     : %d\n',nnz(unconstrainedSamples));
fprintf('Unconstrained MAE              : %.9f W\n',powerMAE_unconstrained);
fprintf('Unconstrained RMSE             : %.9f W\n',powerRMSE_unconstrained);
fprintf('Unconstrained maximum error    : %.9f W\n',powerMax_unconstrained);
fprintf('Constrained sample count       : %d\n',nnz(constrainedSamples));
fprintf('Constrained MAE                : %.9f W\n',powerMAE_constrained);
fprintf('Constrained RMSE               : %.9f W\n',powerRMSE_constrained);
fprintf('Constrained maximum error      : %.9f W\n',powerMax_constrained);
fprintf('Current-limited samples        : %d / %d\n',nnz(currentLimited),N);
fprintf('Thermally derated samples      : %d / %d\n',nnz(thermalLimited),N);
fprintf('Power-infeasible samples       : %d / %d\n',nnz(powerInfeasible),N);
fprintf('SOC-limited samples            : %d / %d\n',nnz(socLimited),N);

fprintf('\n--- Energy ---\n');
fprintf('Discharged terminal energy     : %.6f Wh\n',Edis(end));
fprintf('Recovered terminal energy     : %.6f Wh\n',Eregen(end));
fprintf('Net terminal energy            : %.6f Wh\n',EterminalNet_Wh);
fprintf('Net requested energy           : %.6f Wh\n',ErequestedNet_Wh);
fprintf('Net energy difference          : %.6f Wh\n',netEnergyDifference_Wh);

%% 12. AUTOMATIC WARNINGS
if SOCerror_pp > 1e-6
    warning('SOC reconstruction check failed.');
end

if any(voltageViolation)
    warning('Voltage constraint violation detected.');
end

if any(socViolation)
    warning('SOC constraint violation detected.');
end

if any(temperatureViolation)
    warning('Temperature crossed configured bounds.');
end

if dischargeExcess_A > 1e-6 || chargeExcess_A > 1e-6
    warning('Configured pack current limit exceeded.');
end

if any(powerInfeasible)
    warning('Some requested power points are infeasible in the model.');
end

if any(constrainedSamples)
    fprintf('\nNOTE: Some samples are constrained. Compare requested and delivered power.\n');
end

%% 13. IDEALISED RANGE ESTIMATE
energyConsumption_Wh_km = 30;
usableEnergy_Wh = Enom_Wh*(p.SOC_max-p.SOC_min);
rangeIdeal_km = usableEnergy_Wh/energyConsumption_Wh_km;

fprintf('\n--- Idealised range estimate ---\n');
fprintf('Usable nominal energy            : %.3f Wh\n',usableEnergy_Wh);
fprintf('Assumed energy consumption       : %.3f Wh/km\n',energyConsumption_Wh_km);
fprintf('Idealised range                  : %.3f km\n',rangeIdeal_km);
fprintf('This estimate excludes real-world losses.\n');

%% 14. FIGURE 1: MAIN BATTERY PERFORMANCE
figure('Name','EV Battery Pack Simulation','Color','w', ...
    'Position',[40 40 1400 850]);

subplot(3,2,1);
plot(t/60,Vpack,'LineWidth',1.2); grid on;
xlabel('Time (min)'); ylabel('Pack voltage (V)');
title('Pack terminal voltage');

subplot(3,2,2);
plot(t/60,Ipack,'LineWidth',1.1); hold on; grid on;
yline(Ipack_dis_max,'--r','Discharge limit');
yline(-Ipack_chg_max,'--b','Charge limit');
xlabel('Time (min)'); ylabel('Pack current (A)');
title('Current (+ discharge, - charge)');

subplot(3,2,3);
plot(t/60,100*SOC,'LineWidth',1.2); hold on; grid on;
yline(100*p.SOC_min,'--r','SOC min');
yline(100*p.SOC_max,'--g','SOC max');
xlabel('Time (min)'); ylabel('SOC (%)');
title('State of charge');

subplot(3,2,4);
plot(t/60,Tcell,'LineWidth',1.2); hold on; grid on;
yline(p.T_derate_C,'--','Derating start');
yline(p.T_max_C,'--r','Temperature limit');
xlabel('Time (min)'); ylabel('Cell temperature (degC)');
title('Lumped cell temperature');

subplot(3,2,5);
plot(t/60,Pdem/1000,'--','LineWidth',1.0); hold on;
plot(t/60,Pterminal/1000,'LineWidth',1.1); grid on;
xlabel('Time (min)'); ylabel('Power (kW)');
title('Requested vs delivered terminal power');
legend('Demand','Terminal','Location','best');

subplot(3,2,6);
plot(t/60,Edis,'LineWidth',1.2); hold on;
plot(t/60,Eregen,'LineWidth',1.2); grid on;
xlabel('Time (min)'); ylabel('Energy (Wh)');
title('Cumulative discharge / recovered energy');
legend('Discharged','Recovered','Location','best');

%% 15. FIGURE 2: DRIVE PROFILE AND CELL STATES
figure('Name','Drive Cycle and Cell Electrical States','Color','w', ...
    'Position',[100 70 1250 800]);

subplot(3,1,1);
plot(t/60,Pdem/1000,'LineWidth',1.1); grid on;
xlabel('Time (min)'); ylabel('Demand (kW)');
title('Illustrative drive/load profile');

subplot(3,1,2);
plot(t/60,Vcell,'LineWidth',1.1); hold on; grid on;
yline(p.Vcell_min,'--r','Minimum voltage');
yline(p.Vcell_max,'--g','Maximum voltage');
xlabel('Time (min)'); ylabel('Cell voltage (V)');
title('Average cell terminal voltage');

subplot(3,1,3);
plot(t/60,Icell,'LineWidth',1.1); hold on; grid on;
yline(p.Icell_dis_max,'--r','Discharge limit');
yline(-p.Icell_chg_max,'--b','Charge limit');
xlabel('Time (min)'); ylabel('Cell current (A)');
title('Average current per parallel cell');

%% 16. FIGURE 3: DIAGNOSTICS
figure('Name','Model Diagnostic Checks','Color','w', ...
    'Position',[130 80 1250 800]);

subplot(3,1,1);
plot(t/60,Perror,'LineWidth',1.0); grid on;
xlabel('Time (min)'); ylabel('Power error (W)');
title('Terminal power minus requested power');

subplot(3,1,2);
plot(t/60,Vpol,'LineWidth',1.1); hold on;
yline(0,'--k'); grid on;
xlabel('Time (min)'); ylabel('Polarization voltage (V)');
title('Signed Thevenin polarization state');

subplot(3,1,3);
plot(t/60,100*SOC,'b','LineWidth',1.1); hold on;
plot(t/60,100*SOCcheck,'--r','LineWidth',1.0); grid on;
xlabel('Time (min)'); ylabel('SOC (%)');
title('SOC consistency: model vs current reconstruction');
legend('Model SOC','Current-integrated SOC','Location','best');

%% 17. FIGURE 4: CONSTRAINT MARGINS
figure('Name','Battery Constraint Margins','Color','w', ...
    'Position',[160 90 1250 850]);

subplot(3,2,1);
plot(t/60,VmarginLow,'LineWidth',1.1); hold on;
yline(0,'--r'); grid on;
xlabel('Time (min)'); ylabel('V');
title('Lower cell-voltage margin');

subplot(3,2,2);
plot(t/60,VmarginHigh,'LineWidth',1.1); hold on;
yline(0,'--r'); grid on;
xlabel('Time (min)'); ylabel('V');
title('Upper cell-voltage margin');

subplot(3,2,3);
plot(t/60,dischargeMargin,'LineWidth',1.1); hold on;
yline(0,'--r'); grid on;
xlabel('Time (min)'); ylabel('A');
title('Dynamic discharge current margin');

subplot(3,2,4);
plot(t/60,chargeMargin,'LineWidth',1.1); hold on;
yline(0,'--r'); grid on;
xlabel('Time (min)'); ylabel('A');
title('Dynamic charge current margin');

subplot(3,2,5);
plot(t/60,100*SOCmarginLow,'LineWidth',1.1); hold on;
yline(0,'--r'); grid on;
xlabel('Time (min)'); ylabel('Percentage points');
title('Lower SOC margin');

subplot(3,2,6);
plot(t/60,TmarginMax,'LineWidth',1.1); hold on;
yline(0,'--r'); grid on;
xlabel('Time (min)'); ylabel('degC');
title('Margin to maximum temperature');

%% 18. FIGURE 5: POWER TRACKING CLASSIFICATION
figure('Name','Power Tracking Classification','Color','w', ...
    'Position',[180 100 1200 700]);

subplot(2,1,1);
plot(t/60,Pdem/1000,'--','LineWidth',1.0); hold on;
plot(t/60,Pterminal/1000,'LineWidth',1.0);
grid on;
xlabel('Time (min)'); ylabel('Power (kW)');
title('Requested and delivered power');
legend('Requested','Delivered','Location','best');

subplot(2,1,2);
plot(t/60,Perror,'LineWidth',1.0); hold on;
plot(t(powerTrackingLimited)/60, ...
    Perror(powerTrackingLimited),'ro','MarkerSize',3);
grid on;
xlabel('Time (min)'); ylabel('Power error (W)');
title('Power error; red markers indicate current-limited samples');
legend('Error','Current-limited','Location','best');

%% 19. CSV EXPORT
if p.saveCSV
    results = table( ...
        t,Pdem,Vpack,Ipack,Vcell,Icell,100*SOC,Tcell, ...
        Vpol,OCV,Pterminal,Perror,Qgen_cell,Edis,Eregen, ...
        I_dis_allowed,I_chg_allowed,VmarginLow,VmarginHigh, ...
        SOCmarginLow,SOCmarginHigh,TmarginDerate,TmarginMax, ...
        currentLimited,voltageLimited,socLimited,thermalLimited, ...
        powerInfeasible,powerTrackingLimited,requestedPowerZeroed, ...
        'VariableNames',{ ...
        'Time_s','Demand_W','PackVoltage_V','PackCurrent_A', ...
        'CellVoltage_V','CellCurrent_A','SOC_percent', ...
        'CellTemperature_C','PolarizationVoltage_V','OCV_V', ...
        'TerminalPower_W','PowerError_W','HeatGenerationCell_W', ...
        'DischargedEnergy_Wh','RecoveredEnergy_Wh', ...
        'AllowedDischargeCurrent_A','AllowedChargeCurrent_A', ...
        'LowerVoltageMargin_V','UpperVoltageMargin_V', ...
        'LowerSOCMargin','UpperSOCMargin', ...
        'DeratingTemperatureMargin_C','MaximumTemperatureMargin_C', ...
        'CurrentLimited','VoltageLimited','SOCLimited','ThermalLimited', ...
        'PowerInfeasible','PowerTrackingLimited','RequestedPowerZeroed'});

    writetable(results,'EV_Battery_Pack_Simulation_Results.csv');
    fprintf('\nCSV exported: EV_Battery_Pack_Simulation_Results.csv\n');
end

%% 20. MODEL LIMITATIONS
% 1. OCV-SOC and electrical parameters are illustrative.
% 2. The thermal model is single-node and cannot predict pack hot spots.
% 3. The drive/load profile is synthetic, not measured vehicle data.
% 4. Cell imbalance, ageing, wiring losses, contactors and BMS delays omitted.
% 5. Current/voltage limits here are simulation constraints, not a safety BMS.
% 6. Experimental validation is required before claiming real-pack accuracy.

disp('Simulation completed. Review the numerical diagnostics and warnings.');