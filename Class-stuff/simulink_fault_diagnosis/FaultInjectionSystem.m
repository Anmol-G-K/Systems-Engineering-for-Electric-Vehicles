classdef FaultInjectionSystem < matlab.System
    % FaultInjectionSystem  Physics-based fault injection on a real window.
    % Input:  N x 4 [time_s, current_A, voltage_V, temperature_C]
    % Output: N x 5 [time_s, I_fault, V_measured, V_physical, T_fault]

    properties (Nontunable)
        WindowLength = 180;
        FaultMode = 3;                 % 1 Normal, 2 Imbalance, 3 Resistance,
                                       % 4 Thermal, 5 Bias, 6 Short-like
        Severity = 0.002;              % mode-specific severity
        Onset_s = 40;
        RampDuration_s = 20;
        PulseWidth_s = 4;
        R0_Ohm = 0.00121747;
        TempCoeff_V_per_C = -0.00035;
        OCVSlope_V_per_soc = 0.42;
        AmbientC = 25;
    end

    methods (Access = protected)
        function y = stepImpl(obj,u)
            t = u(:,1);
            I = u(:,2);
            V = u(:,3);
            T = u(:,4);
            n = numel(t);

            I_fault = I;
            V_phys  = V;
            V_meas  = V;
            T_fault = T;

            ramp = max(0,min(1,(t-obj.Onset_s)/obj.RampDuration_s));

            switch obj.FaultMode
                case 1
                    % No injection: unmodified real window.
                case 2
                    drop = obj.OCVSlope_V_per_soc*obj.Severity*ramp;
                    V_phys = V_phys - drop;
                    V_meas = V_meas - drop;
                case 3
                    extraV = I*obj.Severity.*ramp;
                    V_phys = V_phys - extraV;
                    V_meas = V_meas - extraV;
                case 4
                    extraT = zeros(n,1);
                    tau = 35;
                    for k = 2:n
                        extraT(k) = extraT(k-1) + ...
                            (obj.Severity-extraT(k-1))/tau;
                    end
                    T_fault = T + extraT;
                    dV = obj.TempCoeff_V_per_C*extraT;
                    V_phys = V_phys + dV;
                    V_meas = V_meas + dV;
                case 5
                    V_meas = V_meas + obj.Severity*(t>=obj.Onset_s);
                case 6
                    onsetIdx = max(2,round(obj.Onset_s)+1);
                    endIdx = min(n,onsetIdx+obj.PulseWidth_s-1);
                    pulseIdx = onsetIdx:endIdx;
                    I_fault(pulseIdx) = I_fault(pulseIdx) + obj.Severity;
                    sag = obj.Severity*obj.R0_Ohm*3;
                    V_phys(pulseIdx) = V_phys(pulseIdx) - sag;
                    V_meas(pulseIdx) = V_meas(pulseIdx) - sag;
                    tailEnd = min(n,endIdx+30);
                    tail = endIdx:tailEnd;
                    decay = exp(-(tail-endIdx)/12)';
                    T_fault(tail) = T_fault(tail) + 2*decay;
                otherwise
                    error('FaultMode must be an integer from 1 to 6.');
            end

            y = [t, I_fault, V_meas, V_phys, T_fault];
        end

        function sz = getOutputSizeImpl(obj)
            sz = [obj.WindowLength 5];
        end

        function flag = isOutputFixedSizeImpl(obj)
            flag = true;
        end

        function dt = getOutputDataTypeImpl(obj)
            dt = 'double';
        end

        function cx = isOutputComplexImpl(obj)
            cx = false;
        end
    end
end
