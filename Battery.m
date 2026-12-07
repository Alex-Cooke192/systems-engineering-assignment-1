classdef Battery
    properties
        Capacity
        RemainingEnergy
        MinimumReserve
    end

    methods
        function obj = Battery(ratedEnergy, initialEnergy, minimumReserve)
            obj.Capacity = capacity;
            obj.RemainingEnergy = initialEnergy;
            obj.MinimumReserve = minimumReserve;
        end
    end
end