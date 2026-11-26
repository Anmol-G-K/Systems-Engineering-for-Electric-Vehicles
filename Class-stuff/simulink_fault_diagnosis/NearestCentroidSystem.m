classdef NearestCentroidSystem < matlab.System
    % NearestCentroidSystem  Inference with the script's trained centroids.
    % Input:  15 x 1 feature vector
    % Output: scalar class index (1..6) in the script's class order.

    properties (Nontunable)
        Mu = zeros(1,15);
        Sigma = ones(1,15);
        Centroids = zeros(6,15);
    end

    methods (Access = protected)
        function y = stepImpl(obj,features)
            z = (features(:)' - obj.Mu)./obj.Sigma;
            d = zeros(size(obj.Centroids,1),1);
            for c = 1:size(obj.Centroids,1)
                diff = z - obj.Centroids(c,:);
                d(c) = sum(diff.^2);
            end
            [~,y] = min(d);
        end

        function sz = getOutputSizeImpl(obj)
            sz = [1 1];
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
