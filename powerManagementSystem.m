% PR-04: Indicate a low-energy warning at or below 120 Wh.

% PR-05: Represent remaining energy within physically meaningful limits; never report negative available energy.


% We need a class which can
% 1. Take a set of input components
% 2. Raise low energy warnings when remaining energy <= 120 Wh
% 3. Validate output energy values to ensure it is not negative and is not greater than the total energy available in the battery

classdef PowerManagementSystem < handle
    properties
        components % Array of power-consuming components
        battery Battery % Battery object
        energyWarning logical % Flag for low energy warning, for testing
        validEnergy logical % Flag for invalid energy values, used for testing
    end

    methods
        function obj = PowerManagementSystem(components, battery)
            obj.components = components;
            obj.battery = battery;
        end

        function valid = validateEnergy(obj, remainingEnergy)
            % PR-05: Validate that the remaining energy is within physically meaningful limits and not negative

            if remainingEnergy < 0
                valid = false;
                obj.validEnergy = false
                disp('Remaining energy is negative, which is physically impossible.');
            elseif remainingEnergy > obj.battery.Capacity
                valid = false;
                obj.validEnergy = false
                disp('Remaining energy exceeds battery capacity, which is physically impossible.');
            else
                obj.validEnergy = true
                valid = true;
            end
        end

        function totalPowerDemand = calculateTotalPowerDemand( ...
                                        obj, ...
                                        currentTime)
            % Calculate the total power demand from all components 
            % at the current time
            syms t
            totalPowerDemand = 0;

            for i = 1:length(obj.components)
                component = obj.components(i);

                % Find the index of the transition time that is 
                % less than or equal to the current time
                transitionIndex = find( ...
                    component.PowerDemandProfile.startTimes <= currentTime, ...
                    1, 'last');

                if ~isempty(transitionIndex)
                    powerLine = component.PowerDemandProfile.PowerLines( ...
                        transitionIndex);

                    totalPowerDemand = totalPowerDemand + ...
                        double(subs(powerLine, t, currentTime));
                end
            end
        end

        function energyConsumptionCurves = calculateEnergyConsumptionsCurves(obj)
            % Use analytical integration to calculate energy consumption curves for each component
            syms t

            energyConsumptionCurves = cell(1, length(obj.components));

            for i = 1:length(obj.components)
                component = obj.components(i);

                % For each of the power lines within the power profile, integrate to get the energy consumption over time
                for j = 1:length(component.PowerDemandProfile.PowerLines)

                    % Get the power line for the current segment
                    powerLine = component.PowerDemandProfile.PowerLines(j);

                    % Calculate the indefinite integral of the power line (giving energy consumption over time)
                    energyConsumptionLine = int(powerLine, t) / 60;

                    % Store in energy consumption profile
                    energyConsumptionCurves{i}(j) = energyConsumptionLine;
                end
            end
        end

        function energyConsumption = calculateEnergyConsumption(obj, currentTime)
            % Calculate the energy consumption for each component up to the current time
            syms t

            energyConsumptionCurves = obj.calculateEnergyConsumptionsCurves();
            energyConsumption = 0;

            for i = 1:length(obj.components)
                component = obj.components(i);

                for j = 1:length(energyConsumptionCurves{i})

                    % Get the start time for the current segment
                    startTime = component.PowerDemandProfile.startTimes(j);

                    % Calculate the end time for the current segment
                    if j < length(component.PowerDemandProfile.startTimes)
                        endTime = component.PowerDemandProfile.startTimes(j + 1);
                    else
                        endTime = 60; % Last segment goes to end of simulation
                    end

                    % Ensure the end time does not exceed the current time
                    endTime = min(endTime, currentTime);

                    if endTime > startTime
                        energyConsumptionLine = energyConsumptionCurves{i}(j);

                        % Calculate definite integrals for each segment 
                        % of the energy consumption profile
                        segmentConsumption = ...
                            double(subs(energyConsumptionLine, t, endTime)) ...
                            - double(subs(energyConsumptionLine, t, startTime));

                        energyConsumption = energyConsumption + segmentConsumption;
                    end
                end
            end
        end

        function remainingEnergy = calculateRemainingEnergy(obj, currentTime)
            % Calculate the remaining energy in the battery at the current time
            totalEnergyConsumption = obj.calculateEnergyConsumption(currentTime);

            remainingEnergy = obj.battery.Capacity - totalEnergyConsumption;

            % Validate remaining energy values
            if ~obj.validateEnergy(remainingEnergy)
                return;
            end

            % PR-04: Indicate a low-energy warning at or below 120 Wh
            if remainingEnergy <= 120
                warning('Low-energy warning: Remaining energy is at or below 120 Wh.');
                obj.energyWarning = true
            else
                obj.energyWarning = false
            end
        end
    end
end