classdef ElectricalComponent
    properties
        Name string
        PowerDemandProfile PowerDemandProfile
        Active logical
    end

    methods
        function obj = ElectricalComponent(name, powerDemand, active)
            obj.Name = name;
            obj.PowerDemandProfile = powerDemand;
            obj.Active = active;
        end

        function demand = getDemand(obj)
            if obj.Active
                demand = obj.PowerDemandProfile;
            else
                demand = 0;
            end
        end
    end
end