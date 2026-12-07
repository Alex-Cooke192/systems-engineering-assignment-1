% I want a number of functions in here to complete boundary tests on the PowerManagementSystem class
% This is primarily testing 2 boundaries
% 1. Low energy warning boundary at 120 Wh
% 2. Remaining energy boundary at 0 Wh

classdef PowerManagementSystemBoundaryTests < matlab.unittest.TestCase

    methods (Test)

        function testLowWarningBoundary(testCase)
            % I need to test 121, 120 and 119 are valid, valid and invalid respectively

            % 1. Ensure 121 is valid
            battery = Battery(600, 600, 120);

            component = ElectricalComponent( ...
                'Combined Load', ...
                PowerDemandProfile([0], [400]), true);

            pms = PowerManagementSystem(component, battery);

            actual = pms.calculateRemainingEnergy(60);
            expected = 200;

            testCase.verifyEqual(actual, expected, ...
                'AbsTol', 1e-9);
        end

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
            battery = Battery(521, 521, 120);

            component = ElectricalComponent( ...
                'Combined Load', ...
                PowerDemandProfile([0], [400]), true);

            pms = PowerManagementSystem(component, battery);

            actual = pms.calculateRemainingEnergy(60);
            expected = 121;

            testCase.verifyEqual(actual, expected, ...
                'AbsTol', 0.25);

            % ==========================================
            % 2. Ensure 120 is valid
            % ==========================================
            
            battery = Battery(520, 520, 120);

            component = ElectricalComponent( ...
                'Combined Load', ...
                PowerDemandProfile([0], [400]), true);

            pms = PowerManagementSystem(component, battery);

            actual = pms.calculateRemainingEnergy(60);
            expected = 120;

            testCase.verifyEqual(actual, expected, ...
                'AbsTol', 0.25);

            % ==========================================
            % 3. Ensure 119 is invalid
            % ==========================================

            battery = Battery(519, 519, 120);

            component = ElectricalComponent( ...
                'Combined Load', ...
                PowerDemandProfile([0], [400]), true);

            pms = PowerManagementSystem(component, battery);

            actual = pms.calculateRemainingEnergy(60);
            expected = 119;
            
            testCase.verifyEqual(actual, expected, ...
                'AbsTol', 0.25);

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

            actual = pms.calculateRemainingEnergy(60);
            expected = 1;

            testCase.verifyEqual(actual, expected, ...
                'AbsTol', 0.25);
        
            % ==========================================
            % 2. Ensure 0 is valid
            % ==========================================
            battery = Battery(400, 400, 120);

            component = ElectricalComponent( ...
                'Combined Load', ...
                PowerDemandProfile([0], [400]), true);

            pms = PowerManagementSystem(component, battery);

            actual = pms.calculateRemainingEnergy(60);
            expected = 0;

            testCase.verifyEqual(actual, expected, ...
                'AbsTol', 0.25);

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

            testCase.verifyEqual(actual, expected, ...
                'AbsTol', 0.25);
        end
    end
end