% Load Params & Config
config;

% Get satellite‐pass schedule
[access_schedule, intvls] = sat_schedule(...
                                param.tleFile, ...
                                param.gsFile, ...
                                param.duration, ...
                                param.sampleTime);

S = max(access_schedule.SatelliteID);  % # of sats
N = max(access_schedule.gsID);  % # of nodes (should equal numNodes)
T = param.duration*24*3600/param.sampleTime;  % # of slots

%% 2) Initialize per‐user queues
queues = cell(N, param.usersPerNode);
for n = 1:N
    for u = 1:param.usersPerNode
        queues{n,u} = PacketQueue(param.queueCapacity);
    end
end
nextPacketID = 1;

%% 3) Run the sim
for t = 1:T
    %% 3a) Packet arrivals
    for n = 1:N
        for u = 1:param.usersPerNode
            if rand < param.packetGenProb
                pkt = Packet(nextPacketID, t, n, [], 'low', []);
                nextPacketID = nextPacketID + 1;
                if ~queues{n,u}.enqueue(pkt)
                    fprintf('t=%d: N%d-U%d drop pkt%d (full)\n', ...
                            t, n, u, pkt.ID);
                else
                    fprintf('t=%d: N%d-U%d gen pkt%d\n', ...
                            t, n, u, pkt.ID);
                end
            end
        end
    end

    %% 3b) Service only on pass‐start slots
    for n = 1:N % An is Access schedule matrix for n'th user
        mask = ( access_schedule.gsID == n ); % mask for processing only the current node
        An    = [ access_schedule(mask,:).StartSlot, access_schedule(mask,:).EndSlot ]';   % 2×K
        if isAccesible(t,An) == 1
                for u = 1:param.usersPerNode
                    pkt = queues{n,u}.dequeue();
                    if ~isempty(pkt)
                       % fprintf('t=%d: N%d-U%d sent pkt%d (age=%d)\n', ...
                        %        t, n, u, pkt.ID, pkt.getAge(t));
                    end
                end

        end
    end

end
