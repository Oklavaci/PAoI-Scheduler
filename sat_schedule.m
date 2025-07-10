function [out1, out2] = sat_schedule(tleFile, gsFile, duration, sampleTime)
% SAT_SCHEDULE Generates satellite pass windows over ground stations.
%
%   OUT1, OUT2 = SAT_SCHEDULE(TLEFILE, GSFILE) simulates satellite visibility 
%   based on the Two-Line Element (TLE) file TLEFILE and the ground station 
%   definition file GSFILE (CSV or TXT). It creates a user defined scenario 
%   starting from today, with a user defined sample interval.
%
%   It uses the Satellite Toolbox to:
%     - Load satellite(s) 
%     - Load ground stations 
%     - Compute access intervals between each satellite and ground station
%     - Construct a cell array OUT where OUT{s,n} contains a 2×K matrix of
%       time slots (start and end indices) during which satellite s is 
%       visible to ground station n
%
%   Inputs:
%     TLEFILE - Filename of the TLE data (string or char)
%     GSFILE  - Filename of the ground station table (string or char)
%     DURATION - Duration of scenario
%     SAMPLETIME - Sample inteval of scenario
%
%   Output:
%     OUT1     - table 'SatelliteID','gsID','StartSlot','EndSlot' start/end slot indices for visibility intervals
%     OUT2     - intvls1 default full data output (exact dates etc.)

    startTime = datetime('2025-01-01 00:00:00.000','InputFormat','yyyy-MM-dd HH:mm:ss.SSS'...
        ,"TimeZone", "local"); % Y,M,D,H,MI,S
    stopTime = startTime + days(duration);
    sc = satelliteScenario(startTime,stopTime,sampleTime,'AutoSimulate',false);
    
    sat = satellite(sc,tleFile); % load Satellites
    % Add Ground Stations Associated with node definitions to the scenario
    gsTable = readtable(gsFile);   % gsTable.Latitude, Longitude, are numeric columns (alitutde also possible)
    gs = groundStation(sc, gsTable.Latitude, gsTable.Longitude, "Name", gsTable.Name);
    
    % ac = access(sat, gs); works only is numel(sat) = numel(gs)
    % Create access schedule
    ac = {};   % cell array
    for i = 1:numel(sat)
      for j = 1:numel(gs)
        ac{end+1,1} = access(sat(i), gs(j));
      end
    end
    ac = vertcat(ac{:}); % Convert to a plain array of Access objects
    
    while advance(sc); end % moves the simulation forward by the amount of SampleTime
    out2 = accessIntervals(ac);

    %% VISUALIZATION
    % v = satelliteScenarioViewer(sc,'ShowDetails',false);
    % play(sc);
    
    
    %% Structure the schedule output (depending on application)
    intvls1 = out2; % create new variable to process
    % 1. Find the unique satellite names and get integer codes
    [uniqueNames, ~, codes] = unique(intvls1.Source);
    
    % 2. Add a new column with the numeric ID
    intvls1.SatelliteID = codes;
    
    % 3. (Optional) Remove the original name column
    intvls1.Source = [];
    
    % 4. (Optional) Reorder columns so that SatelliteID comes first
    intvls1 = movevars(intvls1, 'SatelliteID', 'Before', 1);
    
    % Same process for target column
    [uniqueNames, ~, codes] = unique(intvls1.Target);
    intvls1.gsID = codes;
    intvls1.Target = [];
    intvls1 = movevars(intvls1, 'gsID', 'Before', 2);
    
    % Sort rows ascending by the first variable (SatelliteID)
    intvls1 = sortrows(intvls1, 1);
    
    % Convert to integer slots
    intvls1.StartSlot = round(seconds(intvls1.StartTime - startTime)/sampleTime) + 1;
    intvls1.EndSlot   = round(seconds(intvls1.EndTime   - startTime)/sampleTime) + 1;
    
    % Keep only the columns needed
    out1 = intvls1(:, {'SatelliteID','gsID','StartSlot','EndSlot'});
end