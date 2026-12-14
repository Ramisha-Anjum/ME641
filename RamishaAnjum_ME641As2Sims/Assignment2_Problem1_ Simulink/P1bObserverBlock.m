classdef P1bObserverBlock < matlab.System
    % Simulink interface to the sampled observer from Problem 1(a).
    properties (Access = private)
        Observer = []
        LastTime = -Inf
    end

    methods (Access = protected)
        function resetImpl(obj)
            obj.Observer = [];
            obj.LastTime = -Inf;
        end

        function [xHat, thetaHat, residual] = stepImpl(obj, y, uPrevious)
            t = getCurrentTime(obj);
            if isempty(obj.Observer) || t == 0
                obj.Observer = Assignment2_Observer([], y, 0);
            elseif t > obj.LastTime
                obj.Observer = Assignment2_Observer(obj.Observer, y, uPrevious);
            end
            obj.LastTime = t;
            xHat = obj.Observer.xhat;
            thetaHat = obj.Observer.theta;
            residual = obj.Observer.residual;
        end

        function sampleTime = getSampleTimeImpl(obj)
            sampleTime = createSampleTime(obj, 'Type', 'Discrete', ...
                'SampleTime', 0.01);
        end

        function [xSize, thetaSize, residualSize] = getOutputSizeImpl(obj)
            xSize = [3 1];
            thetaSize = [5 1];
            residualSize = propagatedInputSize(obj, 1);
        end

        function [xType, thetaType, residualType] = getOutputDataTypeImpl(~)
            [xType, thetaType, residualType] = deal('double');
        end

        function [xFixed, thetaFixed, residualFixed] = isOutputFixedSizeImpl(~)
            [xFixed, thetaFixed, residualFixed] = deal(true);
        end

        function [xComplex, thetaComplex, residualComplex] = isOutputComplexImpl(~)
            [xComplex, thetaComplex, residualComplex] = deal(false);
        end
    end

    methods (Static, Access = protected)
        function mode = getSimulateUsingImpl
            mode = "Interpreted execution";
        end
    end
end
