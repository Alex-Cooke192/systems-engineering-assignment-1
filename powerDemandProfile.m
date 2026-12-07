classdef PowerDemandProfile
    properties
        startTimes (1,:) double % This must start with 0 and be in ascending order
        PowerLines (1,:) symbolic % This must correspond to the startTimes (these could be values or algebraic expressions)
    end

    methods
        function obj = PowerDemandProfile(powerTransitions, powerLines)
            % Constructor to initialize the power demand profile
            obj.startTimes = powerTransitions(1:end-1);
            obj.PowerLines = powerLines(1:end-1);
        end
    end
end