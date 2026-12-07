% Unit tests for the PowerManagementSystem class


classdef PowerManagementSystemUnitTests < matlab.unittest.TestCase

    methods (Test)

        function testNegativeRemainingEnergy(testCase)
            % Test that the system correctly identifies negative remaining energy as invalid

            battery = Battery(600, 600, 120);

            component = ElectricalComponent( ...
                'Combined Load', ...
                PowerDemandProfile([0], [700]), true);

            pms = PowerManagementSystem(component, battery);

            [output, flag] = evalc('pms.validateEnergy(-10)');
            testCase.verifyFalse(flag);

            testCase.verifyTrue(contains(output, ...
                'Remaining energy is negative, which is physically impossible.'));
        end

        function testExceedingBatteryCapacity(testCase)
            % Test that the system correctly identifies remaining energy exceeding battery capacity as invalid

            battery = Battery(500, 500, 120);

            component = ElectricalComponent( ...
                'Combined Load', ...
                PowerDemandProfile([0], [600]), true);

            pms = PowerManagementSystem(component, battery);

            [output, flag] = evalc('pms.validateEnergy(600)');
            testCase.verifyFalse(flag);

            testCase.verifyTrue(contains(output, ...
                'Remaining energy exceeds battery capacity, which is physically impossible.'));
        end
    end
end