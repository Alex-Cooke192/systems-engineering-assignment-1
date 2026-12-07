% Script should built all the necessary components & run the simulation
% Produce outputs/results and debugging logs

% -------------------------------------------------------------------------------------------------------
% Scenario 1: Normal operation
% -------------------------------------------------------------------------------------------------------

disp('Scenario 1: Normal operation');

% Initialise battery
battery1 = Battery(600, 600, 120); % 600 Wh capacity, 600 Wh initial energy, 120 Wh minimum reserve

% Initialize components
disp('Initializing components...');
navigationSubsystem = ElectricalComponent('Navigation Subsystem', PowerDemandProfile([0], [100]), true);
communicationSubsystem = ElectricalComponent('Communication Subsystem', PowerDemandProfile([0], [150]), true);
systemMonitoringSubsystem = ElectricalComponent('System Monitoring Subsystem', PowerDemandProfile([0], [50]), true);
lightingSubsystem = ElectricalComponent('Lighting Subsystem', PowerDemandProfile([0], [100]), true);

% Create array of components
components = [navigationSubsystem, communicationSubsystem, systemMonitoringSubsystem, lightingSubsystem];

% Initialize Power Management System
pms1 = PowerManagementSystem(components, battery1);

% Calculate total energy remaining in the battery at the end of the simulation (60 minutes)
totalEnergyRemaining = pms1.calculateRemainingEnergy(60);
disp(['Total Energy Remaining in Battery at t = 60 minutes: ', num2str(totalEnergyRemaining), ' Wh']);

% Verify compliance against PR-01
if totalEnergyRemaining < battery1.MinimumReserve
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
battery2 = Battery(600, 600, 120); % 600 Wh capacity, 600 Wh initial energy, 120 Wh minimum reserve

% Initialize components
disp('Initializing components...');
navigationSubsystem = ElectricalComponent('Navigation Subsystem', PowerDemandProfile([0], [100]), true);
communicationSubsystem = ElectricalComponent('Communication Subsystem', PowerDemandProfile([0], [150]), true);
systemMonitoringSubsystem = ElectricalComponent('System Monitoring Subsystem', PowerDemandProfile([0], [50]), true);
lightingSubsystem = ElectricalComponent('Lighting Subsystem', PowerDemandProfile([0], [100]), true);
additionalEquipmentLoad = ElectricalComponent('Additional Equipment Load', PowerDemandProfile([0, 15, 45], [0, 200, 0]), true);

% Create array of components
components = [navigationSubsystem, communicationSubsystem, systemMonitoringSubsystem, lightingSubsystem, additionalEquipmentLoad];

% Initialize Power Management System
pms2 = PowerManagementSystem(components, battery2);

% Calculate total energy remaining in the battery at the end of the simulation (60 minutes)
totalEnergyRemaining = pms2.calculateRemainingEnergy(60);
disp(['Total Energy Remaining in Battery at t = 60 minutes: ', num2str(totalEnergyRemaining), ' Wh']);

% Verify compliance against PR-02
if totalEnergyRemaining < battery2.MinimumReserve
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
battery3 = Battery(480, 480, 120); % 600 Wh capacity, 480 Wh initial energy, 120 Wh minimum reserve

% Initialize components
disp('Initializing components...');
navigationSubsystem = ElectricalComponent('Navigation Subsystem', PowerDemandProfile([0], [100]), true);
communicationSubsystem = ElectricalComponent('Communication Subsystem', PowerDemandProfile([0], [150]), true);
systemMonitoringSubsystem = ElectricalComponent('System Monitoring Subsystem', PowerDemandProfile([0], [50]), true);
lightingSubsystem = ElectricalComponent('Lighting Subsystem', PowerDemandProfile([0], [100]), true);

% Create array of components
components = [navigationSubsystem, communicationSubsystem, systemMonitoringSubsystem, lightingSubsystem];

% Initialize Power Management System
pms3 = PowerManagementSystem(components, battery3);

% Calculate total energy remaining in the battery at the end of the simulation (60 minutes)
totalEnergyRemaining = pms3.calculateRemainingEnergy(60);
disp(['Total Energy Remaining in Battery at t = 60 minutes: ', num2str(totalEnergyRemaining), ' Wh']);

% Verify compliance against PR-03
if totalEnergyRemaining < battery3.MinimumReserve
    % set a flag 
    pr03Compliant = false;
else
    pr03Compliant = true;
end

% ---------------------------------------------------------
% Print compliance results for PR-01, PR-02, and PR-03
% ---------------------------------------------------------
disp('Compliance Results:');

expectedResults = [200; 100; 80];

simulatedResults = [
    pms1.calculateRemainingEnergy(60);
    pms2.calculateRemainingEnergy(60);
    pms3.calculateRemainingEnergy(60)
];

lowEnergyThresholds = [battery1.MinimumReserve; battery2.MinimumReserve; battery3.MinimumReserve];

complianceResults = table( ...
    ['PR-01'; 'PR-02'; 'PR-03';], ...
    expectedResults, ...
    simulatedResults, ...
    lowEnergyThresholds, ...
    [pr01Compliant; pr02Compliant; pr03Compliant], ...
    'VariableNames', {'Requirement', 'ExpectedResult_Wh', ...
    'SimulatedResult_Wh', 'Low_Energy_Threshold_Wh', 'Compliant'});

disp(complianceResults);   

% --------------------------------------------------------
% Print model results for PR-04 and PR-05
% --------------------------------------------------------

testResults = runtests('PowerManagementSystemBoundaryTests.m');

pr04Compliant = testResults(2).Passed;
pr05Compliant = testResults(3).Passed;

if pr04Compliant
    pr04Result = 'PASS';
else
    pr04Result = 'FAIL';
end

if pr05Compliant
    pr05Result = 'PASS';
else
    pr05Result = 'FAIL';
end

requirementDescriptions = [
    "PR-04: Indicate a low-energy warning at or below 120 Wh.";
    "PR-05: Represent remaining energy within physically meaningful limits; never report negative available energy.";
];

modelResults = table( ...
    ['PR-04'; 'PR-05'], ...
    requirementDescriptions, ...
    [pr04Result; pr05Result], ... % This is the results of the boundary tests for PR-04 and PR-05 
    'VariableNames', {'Requirement', 'Description', 'ModelResults'});

disp(modelResults);

% Produce graphs for each scenario
figure;
for i = 1:length(components)
    component = components(i);
    energyConsumption = pms.calculateEnergyConsumption(60);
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
totalEnergyRemainingScenario1 = arrayfun(@(t) pms1.calculateRemainingEnergy(t), timeVector);
totalEnergyRemainingScenario2 = arrayfun(@(t) pms2.calculateRemainingEnergy(t), timeVector);
totalEnergyRemainingScenario3 = arrayfun(@(t) pms3.calculateRemainingEnergy(t), timeVector);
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
totalPowerDemandScenario1 = arrayfun(@(t) pms1.calculateTotalPowerDemand(t), timeVector);
totalPowerDemandScenario2 = arrayfun(@(t) pms2.calculateTotalPowerDemand(t), timeVector);
totalPowerDemandScenario3 = arrayfun(@(t) pms3.calculateTotalPowerDemand(t), timeVector);
plot(timeVector, totalPowerDemandScenario1, 'r', 'DisplayName', 'Scenario 1');
hold on;
plot(timeVector, totalPowerDemandScenario2, 'g', 'DisplayName', 'Scenario 2');
plot(timeVector, totalPowerDemandScenario3, 'b', 'DisplayName', 'Scenario 3');
hold off;
title('Total Power Demand Over Time');
xlabel('Time (minutes)');
ylabel('Total Power Demand (W)');
legend('show');
