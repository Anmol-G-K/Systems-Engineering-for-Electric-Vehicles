% Kia Syros EV (X-Line ER, 51.4 kWh) - battery pack model on the MIDC cycle
%
% Sources for every value are listed in section 1. The load profile is the
% 1181 s modified Indian driving cycle taken from the Unit 2 workbook, not a
% synthetic profile. Electrical and thermal limits come from the published
% vehicle data and the LG Energy Solution E66A 64.6 Ah NMC pouch-cell data.
%
% Sign convention: I > 0 discharge, I < 0 charge; P > 0 discharge demand.
% R0 from Batemo measured DCIR; R1, C1 and OCV remain initial estimates.

clear; clc; close all;

% Generated files are kept together, away from the model source
figRoot = 'fig';
resRoot = 'results';
folders = {figRoot, fullfile(figRoot,'pack'), fullfile(figRoot,'cell'), ...
           fullfile(figRoot,'diagnostics'), resRoot};
for iF = 1:numel(folders)
    if ~exist(folders{iF},'dir')
        mkdir(folders{iF});
    end
end

%% 1. PARAMETERS (source in comments)
% Car: Unit 2 workbook, sheet 0_From_Unit1 (copied from Unit 1)
p.m        = 1600;        % kg, test mass (3_Dynamics C7)
p.Cd       = 0.34;        % drag coefficient (1_Specs D37)
p.A        = 2.56;        % m2, frontal area (3_Dynamics C10)
p.mu       = 0.010;       % rolling resistance (3_Dynamics C11)
p.rho      = 1.2;         % kg/m3, lecture constant
p.g        = 9.81;        % m/s2, lecture constant
p.etaT     = 0.98;        % gear efficiency (3_Dynamics C17)
p.etaM     = 0.95;        % motor efficiency (3_Dynamics C18)
p.etaPC    = 0.98;        % inverter efficiency (3_Dynamics C19)
p.Rregen   = 1.0;         % ideal regen fraction (3_Dynamics C20)
p.Paux_W   = 0;           % W, auxiliaries off on MIDC (3_Dynamics C21)
p.Pmotor_W = 126000;      % W, peak motor power (1_Specs D13)
p.Pdc_W    = 100000;      % W, DC charging power (1_Specs D17)
p.Egross_kWh  = 51.4;     % kWh, Kia brochure (1_Specs D5)
p.Eusable_kWh = 48.83;    % kWh, usable at 95% DoD (3_Dynamics C23)
p.Whkm_unit1  = 105.90948;% Wh/km, Unit 1 MIDC result (3_Dynamics C45)
p.Vpack_nom   = 400;      % V, 400 V class (Step 0 B11)

% Cell: LG Energy Solution E66A NMC712 pouch, 64.6 Ah
% Sources: https://www.batterydesign.net/lg-e66a/
%          https://www.batemo.com/products/batemo-cell-explorer/lg-chem-e66a
p.Vcell_nom = 3.657;      % V, mean voltage at C/10 (Batemo)
p.Qcell_Ah  = 64.6;       % Ah nominal (Battery Design)
p.m_cell    = 0.897;      % kg (Batemo measured)
p.Vcell_min = 2.5;        % V discharge cutoff (Batemo)
p.Vcell_max = 4.2;        % V charge cutoff (Batemo)
p.R0        = 0.00137;    % ohm, DCIR at 50% SoC and 25 C (Batemo)
p.R1        = 0.0007;     % ohm, initial estimate pending HPPC fit
p.C1        = 1000;       % F,  initial estimate pending HPPC fit
p.cp        = 950;        % J/(kg K), representative Li-ion value
p.Rth       = 0.3;        % K/W, representative value with liquid cooling
p.Cth       = p.m_cell*p.cp;       % J/K, lumped cell heat capacity
p.dUdT      = 0;          % V/K, no entropic data available

% Pack architecture: 400/3.657 = 109.4 -> 109S; 51.4 kWh/(109*3.657*64.6) -> 2P
p.Ns = 109;
p.Np = 2;
p.Ncells = p.Ns*p.Np;

% Measured cell limits: 121 A continuous, 297 A pulse, 167 A charge
p.Icell_dis_cont = 121;   % A/cell continuous (Batemo)
p.Icell_dis_max  = 297;   % A/cell pulse, instantaneous model limit
p.Icell_chg_max  = 167;   % A/cell maximum charge

% Operating window
p.SOC0    = 0.90;
p.SOC_min = 0.10;
p.SOC_max = 0.90;
p.T0_C    = 25;
p.Tamb_C  = 25;
p.T_min_C = 0;
p.T_derate_C = 40;
p.T_max_C = 55;

p.dt = 1;                 % s, MIDC sample interval
p.saveCSV = true;

% Numerical tolerances
p.currentTol_A = 1e-7;
p.voltageTol_V = 1e-6;
p.powerTol_W   = 1e-6;

%% 2. PACK DESIGN CHECK
Vnom      = p.Ns*p.Vcell_nom;
Qpack_Ah  = p.Np*p.Qcell_Ah;
Enom_Wh   = Vnom*Qpack_Ah;
etaDrv    = p.etaM*p.etaPC;
p.P_rated_W = p.Pmotor_W/etaDrv;     % electrical power at peak motor output

Ipack_dis_max = p.Np*p.Icell_dis_max;
Ipack_chg_max = p.Np*p.Icell_chg_max;
Ipack_rated   = p.P_rated_W/Vnom;

fprintf('\n====================================================\n');
fprintf('     KIA SYROS EV - PACK DESIGN SUMMARY\n');
fprintf('====================================================\n');
fprintf('Pack configuration        : %dS x %dP (%d cells)\n',p.Ns,p.Np,p.Ncells);
fprintf('Nominal pack voltage      : %.2f V\n',Vnom);
fprintf('Pack capacity             : %.2f Ah\n',Qpack_Ah);
fprintf('Rebuilt pack energy       : %.3f kWh\n',Enom_Wh/1000);
fprintf('Published gross / usable  : %.3f / %.3f kWh\n', ...
        p.Egross_kWh,p.Eusable_kWh);
fprintf('Peak motor / battery power: %.1f / %.1f kW\n', ...
        p.Pmotor_W/1000,p.P_rated_W/1000);
fprintf('Peak pack current         : %.1f A (%.1f A per cell)\n', ...
        Ipack_rated,Ipack_rated/p.Np);
fprintf('DC charge current at 100 kW: %.1f A (%.1f A per cell)\n', ...
        p.Pdc_W/Vnom,p.Pdc_W/Vnom/p.Np);
fprintf('Continuous cell / pack current : %.0f / %.0f A\n', ...
        p.Icell_dis_cont,p.Np*p.Icell_dis_cont);
fprintf('Continuous power at nominal V  : %.2f kW\n', ...
        Vnom*p.Np*p.Icell_dis_cont/1000);

%% 3. REPRESENTATIVE NMC OCV-SOC CURVE
% Replace with the measured OCV curve when the HPPC data are fitted.
soc_bp = [0 .05 .10 .20 .30 .40 .50 .60 .70 .80 .90 1.0];
ocv_bp = [3.00 3.25 3.42 3.55 3.62 3.67 ...
          3.71 3.75 3.81 3.90 4.02 4.20];

%% 4. MIDC CYCLE FROM UNIT 2 WORKBOOK (sheet 0_MIDC, column B, rows 5-1185)
midc_v_kmh = [    0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ...
    0, 0, 3.75, 7.5, 11.25, 15, 15, 15, 15, 15 ...
    15, 15, 15, 15, 12.5, 10, 6.667, 3.333, 0, 0 ...
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ...
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ...
    3, 6, 9, 12, 15, 15, 15, 18.4, 21.8, 25.2 ...
    28.6, 32, 32, 32, 32, 32, 32, 32, 32, 32 ...
    32, 32, 32, 32, 32, 32, 32, 32, 32, 32 ...
    32, 32, 32, 32, 32, 32, 29.25, 26.5, 23.75, 21 ...
    18.25, 15.5, 12.75, 10, 6.667, 3.333, 0, 0, 0, 0 ...
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ...
    0, 0, 0, 0, 0, 0, 0, 0, 3, 6 ...
    9, 12, 15, 15, 15, 17.22, 19.44, 21.67, 23.89, 26.11 ...
    28.33, 30.56, 32.78, 35, 35, 35, 36.88, 38.75, 40.62, 42.5 ...
    44.38, 46.25, 48.12, 50, 50, 50, 50, 50, 50, 50 ...
    50, 50, 50, 50, 50, 50, 48.12, 46.25, 44.38, 42.5 ...
    40.62, 38.75, 36.88, 35, 35, 35, 35, 35, 35, 35 ...
    35, 35, 35, 35, 35, 35, 35, 33.5, 32, 28.86 ...
    25.71, 22.57, 19.43, 16.29, 13.14, 10, 6.667, 3.333, 0, 0 ...
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ...
    0, 0, 0, 0, 0, 0, 0, 3.75, 7.5, 11.25 ...
    15, 15, 15, 15, 15, 15, 15, 15, 15, 12.5 ...
    10, 6.667, 3.333, 0, 0, 0, 0, 0, 0, 0 ...
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ...
    0, 0, 0, 0, 0, 3, 6, 9, 12, 15 ...
    15, 15, 18.4, 21.8, 25.2, 28.6, 32, 32, 32, 32 ...
    32, 32, 32, 32, 32, 32, 32, 32, 32, 32 ...
    32, 32, 32, 32, 32, 32, 32, 32, 32, 32 ...
    32, 29.25, 26.5, 23.75, 21, 18.25, 15.5, 12.75, 10, 6.667 ...
    3.333, 0, 0, 0, 0, 0, 0, 0, 0, 0 ...
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ...
    0, 0, 0, 3, 6, 9, 12, 15, 15, 15 ...
    17.22, 19.44, 21.67, 23.89, 26.11, 28.33, 30.56, 32.78, 35, 35 ...
    35, 36.88, 38.75, 40.62, 42.5, 44.38, 46.25, 48.12, 50, 50 ...
    50, 50, 50, 50, 50, 50, 50, 50, 50, 50 ...
    50, 48.12, 46.25, 44.38, 42.5, 40.62, 38.75, 36.88, 35, 35 ...
    35, 35, 35, 35, 35, 35, 35, 35, 35, 35 ...
    35, 35, 33.5, 32, 28.86, 25.71, 22.57, 19.43, 16.29, 13.14 ...
    10, 6.667, 3.333, 0, 0, 0, 0, 0, 0, 0 ...
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ...
    0, 0, 3.75, 7.5, 11.25, 15, 15, 15, 15, 15 ...
    15, 15, 15, 15, 12.5, 10, 6.667, 3.333, 0, 0 ...
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ...
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ...
    3, 6, 9, 12, 15, 15, 15, 18.4, 21.8, 25.2 ...
    28.6, 32, 32, 32, 32, 32, 32, 32, 32, 32 ...
    32, 32, 32, 32, 32, 32, 32, 32, 32, 32 ...
    32, 32, 32, 32, 32, 32, 29.25, 26.5, 23.75, 21 ...
    18.25, 15.5, 12.75, 10, 6.667, 3.333, 0, 0, 0, 0 ...
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ...
    0, 0, 0, 0, 0, 0, 0, 0, 3, 6 ...
    9, 12, 15, 15, 15, 17.22, 19.44, 21.67, 23.89, 26.11 ...
    28.33, 30.56, 32.78, 35, 35, 35, 36.88, 38.75, 40.62, 42.5 ...
    44.38, 46.25, 48.12, 50, 50, 50, 50, 50, 50, 50 ...
    50, 50, 50, 50, 50, 50, 48.12, 46.25, 44.38, 42.5 ...
    40.62, 38.75, 36.88, 35, 35, 35, 35, 35, 35, 35 ...
    35, 35, 35, 35, 35, 35, 35, 33.5, 32, 28.86 ...
    25.71, 22.57, 19.43, 16.29, 13.14, 10, 6.667, 3.333, 0, 0 ...
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ...
    0, 0, 0, 0, 0, 0, 0, 3.75, 7.5, 11.25 ...
    15, 15, 15, 15, 15, 15, 15, 15, 15, 12.5 ...
    10, 6.667, 3.333, 0, 0, 0, 0, 0, 0, 0 ...
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ...
    0, 0, 0, 0, 0, 3, 6, 9, 12, 15 ...
    15, 15, 18.4, 21.8, 25.2, 28.6, 32, 32, 32, 32 ...
    32, 32, 32, 32, 32, 32, 32, 32, 32, 32 ...
    32, 32, 32, 32, 32, 32, 32, 32, 32, 32 ...
    32, 29.25, 26.5, 23.75, 21, 18.25, 15.5, 12.75, 10, 6.667 ...
    3.333, 0, 0, 0, 0, 0, 0, 0, 0, 0 ...
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ...
    0, 0, 0, 3, 6, 9, 12, 15, 15, 15 ...
    17.22, 19.44, 21.67, 23.89, 26.11, 28.33, 30.56, 32.78, 35, 35 ...
    35, 36.88, 38.75, 40.62, 42.5, 44.38, 46.25, 48.12, 50, 50 ...
    50, 50, 50, 50, 50, 50, 50, 50, 50, 50 ...
    50, 48.12, 46.25, 44.38, 42.5, 40.62, 38.75, 36.88, 35, 35 ...
    35, 35, 35, 35, 35, 35, 35, 35, 35, 35 ...
    35, 35, 33.5, 32, 28.86, 25.71, 22.57, 19.43, 16.29, 13.14 ...
    10, 6.667, 3.333, 0, 0, 0, 0, 0, 0, 0 ...
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ...
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ...
    0, 3, 6, 9, 12, 15, 15, 15, 17.22, 19.44 ...
    21.67, 23.89, 26.11, 28.33, 30.56, 32.78, 35, 35, 35, 36.88 ...
    38.75, 40.62, 42.5, 44.38, 46.25, 48.12, 50, 50, 50, 51.54 ...
    53.08, 54.62, 56.15, 57.69, 59.23, 60.77, 62.31, 63.85, 65.38, 66.92 ...
    68.46, 70, 70, 70, 70, 70, 70, 70, 70, 70 ...
    70, 70, 70, 70, 70, 70, 70, 70, 70, 70 ...
    70, 70, 70, 70, 70, 70, 70, 70, 70, 70 ...
    70, 70, 70, 70, 70, 70, 70, 70, 70, 70 ...
    70, 70, 70, 70, 70, 70, 70, 70, 70, 70 ...
    70, 70, 67.5, 65, 62.5, 60, 57.5, 55, 52.5, 50 ...
    50, 50, 50, 50, 50, 50, 50, 50, 50, 50 ...
    50, 50, 50, 50, 50, 50, 50, 50, 50, 50 ...
    50, 50, 50, 50, 50, 50, 50, 50, 50, 50 ...
    50, 50, 50, 50, 50, 50, 50, 50, 50, 50 ...
    50, 50, 50, 50, 50, 50, 50, 50, 50, 50 ...
    50, 50, 50, 50, 50, 50, 50, 50, 50, 50 ...
    50, 50, 50, 50, 50, 50, 50, 50, 50, 51.54 ...
    53.08, 54.62, 56.15, 57.69, 59.23, 60.77, 62.31, 63.85, 65.38, 66.92 ...
    68.46, 70, 70, 70, 70, 70, 70, 70, 70, 70 ...
    70, 70, 70, 70, 70, 70, 70, 70, 70, 70 ...
    70, 70, 70, 70, 70, 70, 70, 70, 70, 70 ...
    70, 70, 70, 70, 70, 70, 70, 70, 70, 70 ...
    70, 70, 70, 70, 70, 70, 70, 70, 70, 70 ...
    70, 70, 70.83, 71.67, 72.5, 73.33, 74.17, 75, 75.83, 76.67 ...
    77.5, 78.33, 79.17, 80, 80.83, 81.67, 82.5, 83.33, 84.17, 85 ...
    85.83, 86.67, 87.5, 88.33, 89.17, 90, 90, 90, 90, 90 ...
    90, 90, 90, 90, 90, 90, 90, 90, 90, 90 ...
    90, 90, 90, 90, 90, 90, 90, 90, 90, 90 ...
    90, 90, 90, 90, 90, 90, 90, 90, 90, 90 ...
    90, 90, 90, 90, 90, 90, 90, 90, 90, 90 ...
    90, 90, 90, 90, 90, 90, 90, 90, 90, 90 ...
    90, 90, 90, 90, 90, 90, 90, 90, 90, 90 ...
    90, 90, 90, 90, 90, 90, 90, 90, 90, 90 ...
    90, 90, 90, 90, 90, 90, 90, 90, 90, 87.5 ...
    85, 82.5, 80, 76.25, 72.5, 68.75, 65, 61.25, 57.5, 53.75 ...
    50, 45, 40, 35, 30, 25, 20, 15, 10, 5 ...
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ...
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ...
    0];
midc_v_kmh = midc_v_kmh(:);

t   = (0:numel(midc_v_kmh)-1)'*p.dt;
N   = numel(t);
v   = midc_v_kmh/3.6;                       % m/s
a   = [0; diff(v)];                        % m/s2

% Same force and power equations as Unit 2 sheet 0_MIDC, columns E-G
Ftrac = 0.5*p.rho*p.Cd*p.A*v.^2 + p.mu*p.m*p.g*(v>0) + p.m*a;
Pwheel = Ftrac.*v/1000;                    % kW
eta = p.etaT*p.etaM*p.etaPC;
Pdem = Pwheel/eta;                         % kW
neg = Pwheel < 0;
Pdem(neg) = Pwheel(neg)*p.Rregen*eta;      % kW, recovered
Pdem = Pdem + p.Paux_W/1000;               % kW
Pdem = Pdem*1000;                          % W, terminal power request

fprintf('\nMIDC duration %d s, distance %.3f km, model Wh/km %.2f\n', ...
        t(end),trapz(v)*p.dt/1000, ...
        trapz(Pdem)*p.dt/3600/(trapz(v)*p.dt/1000));

%% 5. PREALLOCATE ARRAYS
SOC = zeros(N,1);   Tcell = zeros(N,1);  Vpol = zeros(N,1);
OCV = zeros(N,1);   Vcell = zeros(N,1);  Vpack = zeros(N,1);
Icell = zeros(N,1); Ipack = zeros(N,1);
Pterminal = zeros(N,1); Perror = zeros(N,1); Qgen_cell = zeros(N,1);
Edis = zeros(N,1);  Eregen = zeros(N,1);
I_dis_allowed = zeros(N,1); I_chg_allowed = zeros(N,1);
VmarginLow = zeros(N,1); VmarginHigh = zeros(N,1);
SOCmarginLow = zeros(N,1); SOCmarginHigh = zeros(N,1);
TmarginDerate = zeros(N,1); TmarginMax = zeros(N,1);
currentLimited = false(N,1); voltageLimited = false(N,1);
socLimited = false(N,1); thermalLimited = false(N,1);
powerInfeasible = false(N,1); powerTrackingLimited = false(N,1);
requestedPowerZeroed = false(N,1);

SOC(1) = min(max(p.SOC0,p.SOC_min),p.SOC_max);
Tcell(1) = p.T0_C;
Vpol(1) = 0;

%% 6. ELECTROTHERMAL SIMULATION
for k = 1:N
    z  = min(max(SOC(k),0),1);
    Tk = Tcell(k);
    vp = Vpol(k);

    ocv = interp1(soc_bp,ocv_bp,z,'linear');
    OCV(k) = ocv;

    % Resistance increase with temperature departure from 25 degC
    tempFactor = 1 + 0.012*abs(Tk-25);
    R0 = p.R0*tempFactor;
    R1 = p.R1*tempFactor;
    C1 = p.C1;

    thermalFactor = 1;
    if Tk >= p.T_derate_C
        thermalFactor = max(0,(p.T_max_C-Tk)/(p.T_max_C-p.T_derate_C));
    end
    if Tk <= p.T_min_C || Tk >= p.T_max_C
        thermalFactor = 0;
    end
    thermalLimited(k) = thermalFactor < 1-1e-12;

    IdisLim = Ipack_dis_max*thermalFactor;
    IchgLim = Ipack_chg_max*thermalFactor;

    Vbase = ocv-vp;
    IdisByVoltage = max(0,(Vbase-p.Vcell_min)/R0);
    IchgByVoltage = max(0,(p.Vcell_max-Vbase)/R0);
    IdisLim = min(IdisLim,p.Np*IdisByVoltage);
    IchgLim = min(IchgLim,p.Np*IchgByVoltage);

    IdisBySOC = max(0,(z-p.SOC_min)*p.Qcell_Ah*3600*p.Np/p.dt);
    IchgBySOC = max(0,(p.SOC_max-z)*p.Qcell_Ah*3600*p.Np/p.dt);
    IdisLim = min(IdisLim,IdisBySOC);
    IchgLim = min(IchgLim,IchgBySOC);
    I_dis_allowed(k) = IdisLim;
    I_chg_allowed(k) = IchgLim;

    Pcmd = Pdem(k);
    if z <= p.SOC_min+1e-12 && Pcmd > 0
        Pcmd = 0; socLimited(k) = true; requestedPowerZeroed(k) = true;
    end
    if z >= p.SOC_max-1e-12 && Pcmd < 0
        Pcmd = 0; socLimited(k) = true; requestedPowerZeroed(k) = true;
    end

    VocPack = p.Ns*Vbase;
    Rpack   = (p.Ns/p.Np)*R0;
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

    I = min(max(Irequested,-IchgLim),IdisLim);
    if I > 0 && I >= p.Np*IdisByVoltage - p.currentTol_A
        voltageLimited(k) = true;
    elseif I < 0 && I <= -p.Np*IchgByVoltage + p.currentTol_A
        voltageLimited(k) = true;
    end
    if abs(I-Irequested) > p.currentTol_A
        currentLimited(k) = true;
        powerTrackingLimited(k) = true;
    end

    Ipack(k) = I;
    Icell(k) = I/p.Np;
    Vcell(k) = ocv-vp-Icell(k)*R0;
    Vpack(k) = p.Ns*Vcell(k);
    Pterminal(k) = Vpack(k)*I;
    Perror(k) = Pterminal(k)-Pdem(k);

    VmarginLow(k)   = Vcell(k)-p.Vcell_min;
    VmarginHigh(k)  = p.Vcell_max-Vcell(k);
    SOCmarginLow(k) = SOC(k)-p.SOC_min;
    SOCmarginHigh(k)= p.SOC_max-SOC(k);
    TmarginDerate(k)= p.T_derate_C-Tk;
    TmarginMax(k)   = p.T_max_C-Tk;

    qOhmic   = Icell(k)^2*R0;
    qPolar   = vp^2/max(R1,1e-12);
    qEntropy = -Icell(k)*(Tk+273.15)*p.dUdT;
    Qgen_cell(k) = qOhmic+qPolar+qEntropy;

    if k < N
        dvpol = -vp/(R1*C1)+Icell(k)/C1;
        Vpol(k+1) = vp+p.dt*dvpol;
        dSOC = -Icell(k)*p.dt/(3600*p.Qcell_Ah);
        SOC(k+1) = min(max(z+dSOC,p.SOC_min),p.SOC_max);
        dT = (Qgen_cell(k)-(Tk-p.Tamb_C)/p.Rth)/p.Cth;
        Tcell(k+1) = Tk+p.dt*dT;
    end
end

%% 7. ENERGY ACCOUNTING
for k = 1:N-1
    Edis(k+1)   = Edis(k)+max(Pterminal(k),0)*p.dt/3600;
    Eregen(k+1) = Eregen(k)+max(-Pterminal(k),0)*p.dt/3600;
end
EterminalNet_Wh = sum(Pterminal(1:end-1))*p.dt/3600;
ErequestedNet_Wh = sum(Pdem(1:end-1))*p.dt/3600;
netEnergyDifference_Wh = EterminalNet_Wh-ErequestedNet_Wh;

%% 8. INDEPENDENT SOC RECONSTRUCTION
SOCcheck = zeros(N,1); SOCcheck(1) = SOC(1);
for k = 1:N-1
    dSOCcheck = -Icell(k)*p.dt/(3600*p.Qcell_Ah);
    SOCcheck(k+1) = min(max(SOCcheck(k)+dSOCcheck,p.SOC_min),p.SOC_max);
end
SOCerror_pp = 100*max(abs(SOC-SOCcheck));

%% 9. POWER-TRACKING METRICS
unconstrainedSamples = ~powerTrackingLimited & ~requestedPowerZeroed & ...
                       ~powerInfeasible;
constrainedSamples = powerTrackingLimited | requestedPowerZeroed | ...
                     powerInfeasible;
powerMAE_all = mean(abs(Perror));
powerRMSE_all = sqrt(mean(Perror.^2));
powerMaxError_all = max(abs(Perror));
if any(unconstrainedSamples)
    powerMAE_unconstrained = mean(abs(Perror(unconstrainedSamples)));
    powerRMSE_unconstrained = sqrt(mean(Perror(unconstrainedSamples).^2));
    powerMax_unconstrained = max(abs(Perror(unconstrainedSamples)));
else
    powerMAE_unconstrained = NaN; powerRMSE_unconstrained = NaN;
    powerMax_unconstrained = NaN;
end
if any(constrainedSamples)
    powerMAE_constrained = mean(abs(Perror(constrainedSamples)));
    powerRMSE_constrained = sqrt(mean(Perror(constrainedSamples).^2));
    powerMax_constrained = max(abs(Perror(constrainedSamples)));
else
    powerMAE_constrained = NaN; powerRMSE_constrained = NaN;
    powerMax_constrained = NaN;
end

%% 10. CONSTRAINT CHECKS
voltageViolation = VmarginLow < -p.voltageTol_V | ...
                   VmarginHigh < -p.voltageTol_V;
socViolation = SOCmarginLow < -1e-10 | SOCmarginHigh < -1e-10;
temperatureViolation = Tcell < p.T_min_C-1e-8 | Tcell > p.T_max_C+1e-8;
dischargeExcess_A = max(0,max(Ipack)-Ipack_dis_max);
chargeExcess_A = max(0,-min(Ipack)-Ipack_chg_max);
dischargeMargin = I_dis_allowed-Ipack;
chargeMargin = I_chg_allowed+Ipack;

%% 11. REPORT
fprintf('\n====================================================\n');
fprintf('             FINAL DIAGNOSTIC REPORT\n');
fprintf('====================================================\n');
fprintf('\n--- State of charge ---\n');
fprintf('Initial / final SOC       : %.3f / %.3f %%\n',100*SOC(1),100*SOC(end));
fprintf('Minimum / maximum SOC     : %.3f / %.3f %%\n',100*min(SOC),100*max(SOC));
fprintf('SOC reconstruction error  : %.10f percentage points\n',SOCerror_pp);
fprintf('\n--- Voltage ---\n');
fprintf('Minimum / max cell V      : %.6f / %.6f V\n',min(Vcell),max(Vcell));
fprintf('Voltage-violation samples : %d / %d\n',nnz(voltageViolation),N);
fprintf('\n--- Current ---\n');
fprintf('Min / max pack current    : %.6f / %.6f A\n',min(Ipack),max(Ipack));
fprintf('Min / max cell current    : %.6f / %.6f A\n',min(Icell),max(Icell));
fprintf('Discharge / charge excess : %.9f / %.9f A\n', ...
        dischargeExcess_A,chargeExcess_A);
fprintf('\n--- Temperature ---\n');
fprintf('Min / max temperature     : %.6f / %.6f degC\n',min(Tcell),max(Tcell));
fprintf('Temperature violations    : %d / %d\n',nnz(temperatureViolation),N);
fprintf('\n--- Power tracking on MIDC ---\n');
fprintf('All-sample MAE / RMSE     : %.6f / %.6f W\n',powerMAE_all,powerRMSE_all);
fprintf('Current-limited samples   : %d / %d\n',nnz(currentLimited),N);
fprintf('Voltage-limited samples   : %d / %d\n',nnz(voltageLimited),N);
fprintf('SOC-limited samples       : %d / %d\n',nnz(socLimited),N);
fprintf('Thermally derated samples : %d / %d\n',nnz(thermalLimited),N);
fprintf('\n--- Energy ---\n');
fprintf('Discharged / recovered    : %.3f / %.3f Wh\n',Edis(end),Eregen(end));
fprintf('Net terminal / requested  : %.3f / %.3f Wh\n', ...
        EterminalNet_Wh,ErequestedNet_Wh);
fprintf('Net energy difference     : %.3f Wh\n',netEnergyDifference_Wh);

%% 12. WARNINGS
if SOCerror_pp > 1e-6, warning('SOC reconstruction check failed.'); end
if any(voltageViolation), warning('Voltage constraint violation detected.'); end
if any(socViolation), warning('SOC constraint violation detected.'); end
if any(temperatureViolation), warning('Temperature bound exceeded.'); end
if dischargeExcess_A > 1e-6 || chargeExcess_A > 1e-6
    warning('Pack current limit exceeded.');
end
if any(powerInfeasible), warning('Some MIDC power points are infeasible.'); end

%% 13. RANGE ESTIMATE USING UNIT 1 MIDC RESULT
usableEnergy_Wh = p.Eusable_kWh*1000;
range_km = usableEnergy_Wh/p.Whkm_unit1;
fprintf('\nUsable energy %.1f Wh at %.2f Wh/km -> %.1f km\n', ...
        usableEnergy_Wh,p.Whkm_unit1,range_km);

%% 14. FIGURES - saved as PNG and FIG under fig/
fig1 = figure('Name','Syros EV - MIDC pack response','Color','w', ...
       'Position',[40 40 1400 900]);
subplot(3,1,1);
plot(t,Pdem/1000,'--','LineWidth',1.2); hold on;
plot(t,Pterminal/1000,'LineWidth',1.2); grid on; grid minor;
ylabel('Power (kW)'); title('Requested vs delivered terminal power');
legend('MIDC demand','Delivered','Location','best');
subplot(3,1,2);
plot(t,Vpack,'LineWidth',1.3); grid on; grid minor;
ylabel('Pack voltage (V)'); title('Pack terminal voltage on MIDC');
subplot(3,1,3);
plot(t,100*SOC,'LineWidth',1.3); hold on;
yline(100*p.SOC_min,'--r','SOC min'); grid on; grid minor;
ylabel('SOC (%)'); xlabel('Time (s)'); title('State of charge over one MIDC');
sgtitle('Kia Syros EV - pack response on MIDC');
saveas(fig1,fullfile(figRoot,'pack','midc_pack_response.fig'));
exportgraphics(fig1,fullfile(figRoot,'pack','midc_pack_response.png'), ...
               'Resolution',200);

fig2 = figure('Name','Syros EV - cell states','Color','w', ...
       'Position',[100 70 1250 850]);
subplot(3,1,1);
plot(t,Icell,'LineWidth',1.2); grid on; grid minor;
ylabel('Cell current (A)'); title('Average cell current (2 parallel cells)');
subplot(3,1,2);
plot(t,Vcell,'LineWidth',1.2); hold on;
yline(p.Vcell_min,'--r','Min'); yline(p.Vcell_max,'--g','Max');
grid on; grid minor;
ylabel('Cell voltage (V)'); title('Cell terminal voltage');
subplot(3,1,3);
plot(t,Tcell,'LineWidth',1.2); hold on;
yline(p.T_max_C,'--r','T max'); grid on; grid minor;
ylabel('Temperature (degC)'); xlabel('Time (s)');
title('Lumped cell temperature');
sgtitle('Kia Syros EV - cell states on MIDC');
saveas(fig2,fullfile(figRoot,'cell','midc_cell_states.fig'));
exportgraphics(fig2,fullfile(figRoot,'cell','midc_cell_states.png'), ...
               'Resolution',200);

fig3 = figure('Name','Syros EV - model diagnostics','Color','w', ...
       'Position',[130 90 1200 650]);
subplot(2,1,1);
plot(t,Perror,'LineWidth',1.1); grid on; grid minor;
ylabel('Power error (W)'); title('Terminal power minus requested power');
subplot(2,1,2);
plot(t,Qgen_cell,'LineWidth',1.1); grid on; grid minor;
ylabel('Heat per cell (W)'); xlabel('Time (s)');
title('Ohmic and polarisation heat generation');
sgtitle('Kia Syros EV - MIDC diagnostics');
saveas(fig3,fullfile(figRoot,'diagnostics','midc_diagnostics.fig'));
exportgraphics(fig3,fullfile(figRoot,'diagnostics','midc_diagnostics.png'), ...
               'Resolution',200);

%% 15. RESULTS EXPORT - CSV plus a formatted Excel workbook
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

    csvPath = fullfile(resRoot,'EV_Battery_Pack_Simulation_Results.csv');
    xlsxPath = fullfile(resRoot,'EV_Battery_Pack_Simulation_Results.xlsx');
    writetable(results,csvPath);
    writetable(results,xlsxPath,'Sheet','MIDC');

    summary = table( ...
        p.Ns,p.Np,p.Ncells,Vnom,Qpack_Ah,Enom_Wh/1000, ...
        p.Egross_kWh,p.Eusable_kWh,range_km,p.Whkm_unit1, ...
        min(Vcell),max(Vcell),min(Tcell),max(Tcell), ...
        EterminalNet_Wh,Eregen(end), ...
        'VariableNames',{'Ns','Np','Cells','NominalV','PackAh', ...
        'RebuiltKWh','PublishedGrossKWh','UsableKWh','RangeKm', ...
        'MIDCWhKm','MinCellV','MaxCellV','MinTempC','MaxTempC', ...
        'NetEnergyWh','RecoveredWh'});
    writetable(summary,xlsxPath,'Sheet','Summary');

    fprintf('\nResults:\n  %s\n  %s\n',csvPath,xlsxPath);
end

%% 16. MODEL LIMITATIONS
% 1. Cell R0/R1/C1 and OCV curve are initial estimates until the HPPC fit.
% 2. The thermal model is single-node and cannot predict pack hot spots.
% 3. Cell voltage cutoffs and thermal resistance should be checked against
%    the final cell datasheet and the vehicle cooling specification.
% 4. Cell imbalance, ageing, wiring losses and BMS delays are omitted.
% 5. Current and voltage limits here are model constraints, not a safety BMS.

disp('MIDC simulation completed. Figures in fig/, results in results/.');
