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

priorities   = repmat({'high','low'}, N, 1); 

% Priority-based age penalty function
g = @(delta, priority) delta.^2 .* strcmp(priority, 'high') + 25*delta .* strcmp(priority, 'low');

%% 2) Initialize per‐user queues
queues = cell(N, param.usersPerNode);
for n = 1:N
    for u = 1:param.usersPerNode
        queues{n,u} = PacketQueue(param.queueCapacity);
    end
end

received = cell(N, param.usersPerNode);
aoi        = zeros(N, param.usersPerNode);
lost       = zeros(N, param.usersPerNode);
penalty    = 0;
threshold  = 0.6*rand();                                
nextPktID  = 1;
%% 3) Run the sim
for t = 1:T
    %% 3a) Packet arrivals
    for n = 1:N
        for u = 1:param.usersPerNode
            penalty = g(aoi(n,u), priorities{n,u});  
            if penalty > threshold
                  % generate a new packet
                  pkt = Packet( ...
                    nextPktID, ...                           % unique ID
                    t, ...                                   % GenTime
                    n, ...                                   % Source node
                    [], ...                                  % Dest (unused)
                    priorities{n,u}, ...                     % 'high' or 'low'
                    []);                                     % no payload
                  nextPktID = nextPktID + 1;
            
                    success = queues{n,u}.enqueue(pkt);
                    if ~success
                        lost(n,u) = lost(n,u) + 1;    % count the drop
                        fprintf('t=%d: N%d-U%d drop pkt%d (full)\n', t, n, u, pkt.ID);
                    else
                        fprintf('t=%d: N%d-U%d gen pkt%d\n', t, n, u, pkt.ID);
                    end
            
                  aoi(n,u) = 0;                              % reset AoI
            else
                  aoi(n,u) = aoi(n,u) + 1;                     % age increments
            end
        end
    end

    %% 3b) Service only on pass‐interval slots, with linkCapacity
    for n = 1:N
        % Build that node’s pass intervals
        mask = access_schedule.gsID == n;
        An   = [access_schedule.StartSlot(mask), ...
                access_schedule.EndSlot(mask)]';  % 2×K

        if isAccesible(t, An)
            % 1) Collect all pending packets with their penalty
            all_packets = [];  % rows: [u, genTime, penalty]
            for u = 1:param.usersPerNode
                buf = queues{n,u}.Buffer;  % array of Packet objects
                for pkt = buf
                    age_at_t = t - pkt.GenTime;
                    pen = g(age_at_t, priorities{n,u});
                    all_packets(end+1,:) = [u, pkt.GenTime, pen]; 
                end
            end

            if ~isempty(all_packets)
                % 2) Sort by descending penalty
                [~, idx] = sort(all_packets(:,3), 'descend');
                % 3) Transmit up to linkCapacity
                sent = 0;
                for k = 1:min(param.linkCapacity, size(all_packets,1))
                    u  = all_packets(idx(k),1);
                    ts = all_packets(idx(k),2);
                    % remove that specific packet from the queue
                    qidx = find([queues{n,u}.Buffer.GenTime] == ts, 1);
                    if ~isempty(qidx)
                        pkt = queues{n,u}.dequeue();  % will dequeue the oldest—
                        % if you need exact removal, you'd implement a removeAt(qidx)
                       sendTime = t;
                       received{n,u}(end+1,:) = [pkt.GenTime, sendTime];
                       fprintf('t=%d: N%d-U%d sent pkt%d (age=%d)\n', ...
                               t, n, u, pkt.ID, sendTime - pkt.GenTime);
                    end
                end
                fprintf('  -> N%d pass@t=%d sent %d pkts\n', n, t, sent);
            end
        end
    end


end

PeakAoI     = nan(N,U);
LostPackets = lost;  

for n = 1:N
  for u = 1:U
    if ~isempty(received{n,u})
      ages = received{n,u}(:,2) - received{n,u}(:,1);
      PeakAoI(n,u) = max(ages);
    end
  end
end

% 2) Build a flat table
idx = (1:(N*U))';
node = repelem((1:N)',U);
user = repmat((1:U)',N,1);
tbl = table(idx, node, user, PeakAoI(:), LostPackets(:), ...
    'VariableNames',{'Index','Node','User','PeakAoI','LostPackets'});

disp(tbl);

% 3) Plot correctly
figure;
% group by Node, marker 'o', size 8
gscatter(tbl.Index, tbl.PeakAoI, tbl.Node, [], 'o', 8);
xlabel('User Index (Node × U + User)'); 
ylabel('Peak AoI (slots)');
title('Peak AoI per User');
grid on;

figure;
% group by Node, marker 's', size 8
gscatter(tbl.Index, tbl.LostPackets, tbl.Node, [], 's', 8);
xlabel('User Index');
ylabel('Lost Packets');
title('Lost Packets per User');
grid on;