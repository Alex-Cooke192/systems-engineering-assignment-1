classdef PowerDemandProfile
    properties
        startTimes (1,:) double % This must start with 0 and be in ascending order
        PowerLines (1,:) sym % This must correspond to the startTimes (these could be values or algebraic expressions)
    end

    methods
        function obj = PowerDemandProfile(powerTransitions, powerLines)
            % Constructor to initialize the power demand profile
            obj.startTimes = powerTransitions;
            obj.PowerLines = powerLines;
        end
    end
end