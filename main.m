% Script should built all the necessary components & run the simulation
% Produce outputs/results and debugging logs

% -------------------------------------------------------------------------------------------------------
% Scenario 1: Normal operation
% -------------------------------------------------------------------------------------------------------

disp('Scenario 1: Normal operation');

% Initialise battery
battery = Battery(600, 600, 120); % 600 Wh capacity, 600 Wh initial energy, 120 Wh minimum reserve

% Initialize components
disp('Initializing components...');
navigationSubsystem = ElectricalComponent('Navigation Subsystem', PowerDemandProfile([0], [100]), true);
communicationSubsystem = ElectricalComponent('Communication Subsystem', PowerDemandProfile([0], [150]), true);
systemMonitoringSubsystem = ElectricalComponent('System Monitoring Subsystem', PowerDemandProfile([0], [50]), false);
lightingSubsystem = ElectricalComponent('Lighting Subsystem', PowerDemandProfile([0], [100]), true);

% Create array of components
components = [navigationSubsystem, communicationSubsystem, systemMonitoringSubsystem, lightingSubsystem];

% Initialize Power Management System
pms = PowerManagementSystem(components, battery);

% Calculate total energy remaining in the battery at the end of the simulation (60 minutes)
totalEnergyRemaining = pms.calculateTotalEnergyRemaining(60);
disp(['Total Energy Remaining in Battery at t = 60 minutes: ', num2str(totalEnergyRemaining), ' Wh']);

% Verify compliance against PR-01
if totalEnergyRemaining < battery.minimumReserve
    % set a flag 
    pr01Compliant = false;
else
    pr01Compliant = true;
end

% -------------------------------------------------------------------------------------------------------
% Scenario 2: Variable demand
% -------------------------------------------------------------------------------------------------------

disp('Scenario 2: Variable demand');

% Initialise battery
battery = Battery(600, 600, 120); % 600 Wh capacity, 600 Wh initial energy, 120 Wh minimum reserve

% Initialize components
disp('Initializing components...');
navigationSubsystem = ElectricalComponent('Navigation Subsystem', PowerDemandProfile([0], [100]), true);
communicationSubsystem = ElectricalComponent('Communication Subsystem', PowerDemandProfile([0], [150]), true);
systemMonitoringSubsystem = ElectricalComponent('System Monitoring Subsystem', PowerDemandProfile([0], [50]), false);
lightingSubsystem = ElectricalComponent('Lighting Subsystem', PowerDemandProfile([0], [100]), true);
additionalEquipmentLoad = ElectricalComponent('Additional Equipment Load', PowerDemandProfile([0], [200]), true);

% Create array of components
components = [navigationSubsystem, communicationSubsystem, systemMonitoringSubsystem, lightingSubsystem, additionalEquipmentLoad];

% Initialize Power Management System
pms = PowerManagementSystem(components, battery);

% Calculate total energy remaining in the battery at the end of the simulation (60 minutes)
totalEnergyRemaining = pms.calculateTotalEnergyRemaining(60);
disp(['Total Energy Remaining in Battery at t = 60 minutes: ', num2str(totalEnergyRemaining), ' Wh']);

% Verify compliance against PR-02
if totalEnergyRemaining < battery.minimumReserve
    % set a flag 
    pr02Compliant = false;
else
    pr02Compliant = true;
end

% -------------------------------------------------------------------------------------------------------
% Scenario 3: Degraded battery
% -------------------------------------------------------------------------------------------------------

disp('Scenario 3: Degraded battery');

% Initialise battery
battery = Battery(600, 480, 120); % 600 Wh capacity, 480 Wh initial energy, 120 Wh minimum reserve

% Initialize components
disp('Initializing components...');
navigationSubsystem = ElectricalComponent('Navigation Subsystem', PowerDemandProfile([0], [100]), true);
communicationSubsystem = ElectricalComponent('Communication Subsystem', PowerDemandProfile([0], [150]), true);
systemMonitoringSubsystem = ElectricalComponent('System Monitoring Subsystem', PowerDemandProfile([0], [50]), false);
lightingSubsystem = ElectricalComponent('Lighting Subsystem', PowerDemandProfile([0], [100]), true);

% Create array of components
components = [navigationSubsystem, communicationSubsystem, systemMonitoringSubsystem, lightingSubsystem];

% Initialize Power Management System
pms = PowerManagementSystem(components, battery);

% Calculate total energy remaining in the battery at the end of the simulation (60 minutes)
totalEnergyRemaining = pms.calculateTotalEnergyRemaining(60);
disp(['Total Energy Remaining in Battery at t = 60 minutes: ', num2str(totalEnergyRemaining), ' Wh']);

% Verify compliance against PR-03
if totalEnergyRemaining < battery.minimumReserve
    % set a flag 
    pr03Compliant = false;
else
    pr03Compliant = true;
end

% Print compliance results as a table
disp('Compliance Results:');
complianceResults = table({'PR-01'; 'PR-02'; 'PR-03'}, 
                          [pr01Compliant; pr02Compliant; pr03Compliant], 
                          'VariableNames', {'Requirement', 'Compliant'});
disp(complianceResults);    

% Produce graphs for each scenario
figure;
for i = 1:length(components)
    component = components(i);
    energyConsumption = pms.calculateEnergyConsumption(component, 60);
    timeVector = linspace(0, 60, length(energyConsumption));
    subplot(length(components), 1, i);
    plot(timeVector, energyConsumption);
    title(['Energy Consumption Curve for ', component.Name]);
    xlabel('Time (minutes)');
    ylabel('Energy Consumption (Wh)');
end

figure;
% Plot total energy remaining in the battery over time for each scenario
timeVector = linspace(0, 60, 100); % 100 time points
totalEnergyRemainingScenario1 = arrayfun(@(t) pms.calculateTotalEnergyRemaining(t), timeVector);
totalEnergyRemainingScenario2 = arrayfun(@(t) pms.calculateTotalEnergyRemaining(t), timeVector);
totalEnergyRemainingScenario3 = arrayfun(@(t) pms.calculateTotalEnergyRemaining(t), timeVector);
plot(timeVector, totalEnergyRemainingScenario1, 'r', 'DisplayName', 'Scenario 1');
hold on;
plot(timeVector, totalEnergyRemainingScenario2, 'g', 'DisplayName', 'Scenario 2');
plot(timeVector, totalEnergyRemainingScenario3, 'b', 'DisplayName', 'Scenario 3');
hold off;
title('Total Energy Remaining in Battery Over Time');
xlabel('Time (minutes)');
ylabel('Total Energy Remaining (Wh)');
legend('show');

figure;
% Plot total power demand over time for each scenario
totalPowerDemandScenario1 = arrayfun(@(t) pms.calculateTotalPowerDemand(t), timeVector);
totalPowerDemandScenario2 = arrayfun(@(t) pms.calculateTotalPowerDemand(t), timeVector);
totalPowerDemandScenario3 = arrayfun(@(t) pms.calculateTotalPowerDemand(t), timeVector);
plot(timeVector, totalPowerDemandScenario1, 'r', 'DisplayName', 'Scenario 1');
hold on;
plot(timeVector, totalPowerDemandScenario2, 'g', 'DisplayName', 'Scenario 2');
plot(timeVector, totalPowerDemandScenario3, 'b', 'DisplayName', 'Scenario 3');
hold off;
title('Total Power Demand Over Time');
xlabel('Time (minutes)');
ylabel('Total Power Demand (W)');
legend('show');
