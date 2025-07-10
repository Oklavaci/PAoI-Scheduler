%% Parameters
duration = 1; %simulation time
sampleTime = 60; 

T = duration * 3600 * 24;  % in sec
U = 2;  % users per node
queue_capacity = 80;
link_capacity = 50;  % packets per satellite pass

tleFile = 'cnstll_6.tle';   S = 6;
gsFile = 'groundStations.csv';  N = 4; 

%% REST
access_schedule = sat_schedule(tleFile, gsFile, duration, sampleTime);

% Priority-based age penalty function
g = @(delta, priority) delta.^2 .* strcmp(priority, 'high') + 25*delta .* strcmp(priority, 'low');



results = [];
for relay_type = ["freshdata", "standard"]
    % Initialize AoI-aware dynamic packet generation (separate per relay type)
    % Initialize empty packet lists
    packet_times = cell(N, U);            
    % Assign priorities: first column “high”, second “low”
    priorities   = repmat({'high','low'}, N, 1);    
    % Zero the AoI counters
    aoi          = zeros(N, U); 
    for t = 1:T
        for n = 1:N
            for u = 1:U
                delta = aoi(n,u);
                penalty = g(delta, priorities{n,u});
                threshold = 0.6 * rand();
                if penalty > threshold
                    packet_times{n,u}(end+1) = t;
                    aoi(n,u) = 0;
                else
                    aoi(n,u) = aoi(n,u) + 1;
                end
            end
        end
    end

    for n = 1:N
        queues = cell(1,U);
        received = cell(1,U);
        lost = zeros(1,U);
        for u = 1:U
            queues{u} = [];
            received{u} = [];
        end

        for t = 1:T
            for u = 1:U
                if any(packet_times{n,u} == t)
                    if length(queues{u}) < queue_capacity
                        queues{u}(end+1) = t;
                    else
                        lost(u) = lost(u) + 1;
                    end
                end
            end

            for s = 1:S
                for p = 1:size(access_schedule{s,n},2)
                    if t == access_schedule{s,n}(1,p)
                        all_packets = [];
                        for u = 1:U
                            for i = 1:length(queues{u})
                                delta = t - queues{u}(i);
                                penalty = g(delta, priorities{n,u});
                                all_packets = [all_packets; u, queues{u}(i), penalty];
                            end
                        end
                        if ~isempty(all_packets)
                            if relay_type == "freshdata"
                                % FreshData Relay: sort by penalty (urgency)
                                [~, idx] = sort(all_packets(:,3), 'descend');
                            else
                                % Standard Relay: FIFO (no sorting)
                                idx = 1:size(all_packets,1);
                            end
                            sent = 0;
                            for k = 1:min(link_capacity, size(all_packets,1))
                                u = all_packets(idx(k),1);
                                ts = all_packets(idx(k),2);
                                qidx = find(queues{u} == ts, 1);
                                if ~isempty(qidx)
                                    queues{u}(qidx) = [];
                                    received{u}(end+1,:) = [ts, t];
                                    sent = sent + 1;
                                end
                            end
                        end
                    end
                end
            end
        end

        for u = 1:U
            if ~isempty(received{u})
                peaks = received{u}(:,2) - received{u}(:,1);
                result = table(n-1, u-1, string(priorities{n,u}), relay_type, max(peaks), lost(u), ...
                    'VariableNames', {'Node','User','Priority','RelayType','PeakAoI','LostPackets'});
            else
                result = table(n-1, u-1, string(priorities{n,u}), relay_type, NaN, lost(u), ...
                    'VariableNames', {'Node','User','Priority','RelayType','PeakAoI','LostPackets'});
            end
            results = [results; result];
        end
    end
end

disp(results);

% Visualization
figure;
gscatter(results.User + results.Node*U, results.PeakAoI, results.RelayType + "-" + results.Priority, 'rbkm', 'oxsd');
title('Peak AoI per User');
xlabel('User Index (Node * Users + User ID)');
ylabel('Peak AoI (seconds)');
grid on;

figure;
gscatter(results.User + results.Node*U, results.LostPackets, results.RelayType + "-" + results.Priority, 'rbkm', 'oxsd');
title('Lost Packets per User');
xlabel('User Index (Node * Users + User ID)');
ylabel('Number of Lost Packets');
grid on;
