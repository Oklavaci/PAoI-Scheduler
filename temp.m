%% 1) Build scenario & assets
startTime  = datetime(2025,7,1,0,0,0);
stopTime   = startTime + days(1);
sampleTime = 60;  % seconds
sc = satelliteScenario(startTime, stopTime, sampleTime);

% load your TLE file (6-sat example)
sats = satellite(sc,"cnstll_6.tle");

% define 6 ground stations (example coords)
lats = [0,10,20,30,40,50];
lons = [0,20,40,60,80,100];
for n=1:numel(lats)
    gs(n) = groundStation(sc, lats(n), lons(n));
end


ac = access(sat,gs);
while advance(sc)
end
intvls1 = accessIntervals(ac);