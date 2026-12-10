% I want a number of functions in here to complete boundary tests on the PowerManagementSystem class
% This is primarily testing 2 boundaries
% 1. Low energy warning boundary at 120 Wh
% 2. Remaining energy boundary at 0 Wh

classdef PowerManagementSystemBoundaryTests < matlab.unittest.TestCase

    methods (Test)

        function testSimulationCalculation(testCase)
            % Check that the simulation calculation is correct for a simple case
            battery = Battery(600, 600, 120);

            component = ElectricalComponent( ...
                'Combined Load', ...
                PowerDemandProfile([0], [400]), true);

            pms = PowerManagementSystem(component, battery);

            actual = pms.calculateRemainingEnergy(60);
            expected = 200;

            testCase.verifyEqual(actual, expected, ...
                'AbsTol', 0.25);
        end

        function testLowEnergyBoundary(testCase)
            % I need to test 121, 120 and 119 are valid, valid and invalid respectively

            % ==========================================
            % 1. Ensure 121 is valid
            % ==========================================
            battery1 = Battery(521, 521, 120);

            component = ElectricalComponent( ...
                'Combined Load', ...
                PowerDemandProfile([0], [400]), true);

            pms = PowerManagementSystem(component, battery1);

            actual521 = pms.calculateRemainingEnergy(60);
            expected = 121;

            testCase.verifyFalse(pms.energyWarning)
            testCase.verifyEqual(actual521, expected, ...
                'AbsTol', 0.25);
        
            systemBehaviour521 = (pms.energyWarning)
            testResult521 = and(pms.energyWarning==false, actual521==expected);

            % ==========================================
            % 2. Ensure 120 is invalid
            % ==========================================
            
            battery2 = Battery(520, 520, 120);

            component = ElectricalComponent( ...
                'Combined Load', ...
                PowerDemandProfile([0], [400]), true);

            pms = PowerManagementSystem(component, battery2);

            actual520 = pms.calculateRemainingEnergy(60);
            expected = 120;

            testCase.verifyTrue(pms.energyWarning)
            testCase.verifyEqual(actual520, expected, ...
                'AbsTol', 0.25);
            
            systemBehaviour520 = (pms.energyWarning)
            testResult520 = and(pms.energyWarning==true, actual520==expected);

            % ==========================================
            % 3. Ensure 119 is invalid
            % ==========================================

            battery3 = Battery(519, 519, 120);

            component = ElectricalComponent( ...
                'Combined Load', ...
                PowerDemandProfile([0], [400]), true);

            pms = PowerManagementSystem(component, battery3);

            actual519 = pms.calculateRemainingEnergy(60);
            expected = 119;
            
            testCase.verifyTrue(pms.energyWarning)
            testCase.verifyEqual(actual519, expected, ...
                'AbsTol', 0.25);

            systemBehaviour519 = (pms.energyWarning)
            testResult519 = and(pms.energyWarning==true, actual519==expected);

            % Produce table of results for PR-04
            testResults = table(...
                ['Configuration_1'; 'Configuration_2'; 'Configuration_3'], ...
                [battery1.Capacity; battery2.Capacity; battery3.Capacity], ...
                [actual521; actual520; actual519], ...
                [false; true; true], ...
                [(systemBehaviour521); (systemBehaviour520); (systemBehaviour519)], ...
                [(testResult521); (testResult520); (testResult519)], ...
                'VariableNames', {'Configuration_ID', ...
                                  'Simulated_Input', ...
                                  'Simulated_Result', ...
                                  'Expected_Energy_Warning', ...
                                  'Simulated_Energy_Warning' ...
                                  'Test_Result'})

            disp(testResults)
        end

        function testEnergyBoundary(testCase)
            % I need to test 0, 1 and -1 are valid, valid and invalid respectively

            % ==========================================
            % 1. Ensure 1 is valid
            % ==========================================
            battery = Battery(401, 401, 120);

            component = ElectricalComponent( ...
                'Combined Load', ...
                PowerDemandProfile([0], [400]), true);

            pms = PowerManagementSystem(component, battery);

            output = evalc('pms.calculateRemainingEnergy(60)');

            % Ensure no false reports of invalid energy 
            testCase.verifyFalse(contains(output, ...
                'Remaining energy is negative, which is physically impossible.'));
            
            valid1 = ~contains(output, 'Remaining energy is negative, which is physically impossible.');

            actual1 = pms.calculateRemainingEnergy(60);
            expected = 1;

            testCase.verifyEqual(actual1, expected, ...
                'AbsTol', 0.25);
            
            testResult1 = and(actual1 == expected, valid1 == true)
        
            % ==========================================
            % 2. Ensure 0 is valid
            % ==========================================
            battery = Battery(400, 400, 120);

            component = ElectricalComponent( ...
                'Combined Load', ...
                PowerDemandProfile([0], [400]), true);

            pms = PowerManagementSystem(component, battery);

            output = evalc('pms.calculateRemainingEnergy(60)');

            testCase.verifyFalse(contains(output, ...
                'Remaining energy is negative, which is physically impossible.'));
            
            valid0 = ~contains(output, 'Remaining energy is negative, which is physically impossible.');

            actual0 = pms.calculateRemainingEnergy(60);
            expected = 0;

            testCase.verifyEqual(actual0, expected, ...
                'AbsTol', 0.25);
            
            testResult0 = and(actual0 == expected, valid0 == true)

            % ==========================================
            % 3. Ensure -1 is invalid
            % ==========================================
            battery = Battery(399, 399, 120);

            component = ElectricalComponent( ...
                'Combined Load', ...
                PowerDemandProfile([0], [400]), true);

            pms = PowerManagementSystem(component, battery);

            output = evalc('pms.calculateRemainingEnergy(60)');

            testCase.verifyTrue(contains(output, ...
                'Remaining energy is negative, which is physically impossible.'));
            
            validNeg1 = ~contains(output, 'Remaining energy is negative, which is physically impossible.');

            actualNeg1 = pms.calculateRemainingEnergy(60); 
            expected = -1

            testCase.verifyEqual(actualNeg1, expected, ...
                'AbsTol', 0.25);

            testResultNeg1 = and(actualNeg1 == expected, validNeg1 == false)

            % Produce table of results for PR-05
            testResults = table(...
                ["Configuration_1"; "Configuration_2"; "Configuration_3"], ...
                [1; 0; -1], ...
                [actual1; actual0; actualNeg1], ...
                [true; true; false], ...
                [valid1; valid0; validNeg1], ...
                [testResult1; testResult0; testResultNeg1], ...
                'VariableNames', {'Configuration_ID', ...
                                'Expected_Energy', ...
                                'Simulated_Energy', ...
                                'Expected_Validity', ...
                                'Simulated_Validity', ...
                                'Test_Result'});

            disp(testResults);
        end
    end
end