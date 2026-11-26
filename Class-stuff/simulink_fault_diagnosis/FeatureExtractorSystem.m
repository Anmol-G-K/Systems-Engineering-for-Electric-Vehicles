classdef FeatureExtractorSystem < matlab.System
    % FeatureExtractorSystem  Measured-channel diagnostic features.
    % Input:  N x 5 [time_s, I_fault, V_measured, V_physical, T_fault]
    % Output: 15 x 1 feature vector, same order as the MATLAB script.

    properties (Nontunable)
        R0_Ohm = 0.00121747;
    end

    methods (Access = protected)
        function f = stepImpl(obj,u)
            t = u(:,1);
            I = u(:,2);
            V = u(:,3);
            T = u(:,5);
            n = numel(V);

            w = min(31,max(7,2*floor(n/12)+1));
            if mod(w,2)==0
                w = w+1;
            end
            half = floor(w/2);
            baseline = zeros(n,1);
            for k = 1:n
                lo = max(1,k-half);
                hi = min(n,k+half);
                baseline(k) = median(V(lo:hi));
            end
            res = V-baseline;

            dV = diff(V);
            dI = diff(I);
            valid = abs(dI)>1;
            if sum(valid)>=3
                r = 1000*median(abs(dV(valid)./dI(valid)));
                stepSag = max(abs(dV(valid)));
            else
                r = 1000*obj.R0_Ohm;
                stepSag = 0;
            end
            r = min(max(r,0),200);

            onIdx = find(dI>1,1,'first');
            offIdx = find(dI<-1,1,'first');
            if ~isempty(onIdx) && ~isempty(offIdx)
                drop = abs(V(onIdx+1)-V(onIdx));
                rise = V(offIdx+1)-V(offIdx);
                recovery = rise/max(drop,eps);
            else
                recovery = 0;
            end

            quiet = abs(dI)<0.05;
            if sum(quiet)>3
                noise = std(dV(quiet))/sqrt(2);
            else
                noise = 0;
            end

            tm = mean(t);
            vm = mean(V);
            denom = sum((t-tm).^2);
            if denom>eps
                slope = sum((t-tm).*(V-vm))/denom;
            else
                slope = 0;
            end
            currentRMS = sqrt(mean(I.^2));

            f = [ ...
                max(abs(res)); ...
                median(res); ...
                sqrt(mean(res.^2)); ...
                r; ...
                stepSag; ...
                recovery; ...
                noise; ...
                1000*slope; ...
                max(V)-min(V); ...
                currentRMS; ...
                max(abs(I))/(currentRMS+eps); ...
                max(T); ...
                max(T)-min(T); ...
                obj.R0_Ohm*mean(I.^2); ...
                sum(valid)];
            f(~isfinite(f)) = 0;
        end

        function sz = getOutputSizeImpl(obj)
            sz = [15 1];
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
