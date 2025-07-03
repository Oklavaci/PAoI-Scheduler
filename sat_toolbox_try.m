clear;

startTime = datetime("yesterday","TimeZone", "local");
stopTime = startTime + days(1);
sampleTime = 60;
sc = satelliteScenario(startTime,stopTime,sampleTime,'AutoSimulate',false);

sat = satellite(sc,"cnstll_6.tle");

gs = groundStation(sc);
ac = access(sat,gs);
while advance(sc)
end
intvls1 = accessIntervals(ac);

% v = satelliteScenarioViewer(sc,'ShowDetails',false);
% play(sc);