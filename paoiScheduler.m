%--------------------------------------------------------------------------
%                    PAoI Scheduler
%
% References:
% 
% 
% 
% 
% Last modified:   07/03/2025   Suleyman CT
%--------------------------------------------------------------------------
clear;

startTime = datetime("yesterday","TimeZone", "local");
stopTime = startTime + days(1);
sampleTime = 60;
sc = satelliteScenario(startTime,stopTime,sampleTime,'AutoSimulate',false);

sat = satellite(sc,"cnstll_6.tle");

% Read Ground Stations Associated with node definitions
gsTable = readtable("groundStations.csv");  
% gsTable.Name is a cellstr vector of names
% gsTable.Latitude, Longitude, Altitude_m are numeric columns

% Loop and create GroundStation objects
for k = 1:height(gsTable)
    gs(k) = groundStation( ...
        sc, ...
        gsTable.Latitude(k), ...
        gsTable.Longitude(k), ...
        "Name", gsTable.Name{k} );
end

ac = {};   % cell array
for i = 1:numel(sat)
  for j = 1:numel(gs)
    ac{end+1,1} = access(sat(i), gs(j));
  end
end
% Convert to a plain array of Access objects:
ac = vertcat(ac{:});

while advance(sc); end
intvls1 = accessIntervals(ac);

% v = satelliteScenarioViewer(sc,'ShowDetails',false);
% play(sc);