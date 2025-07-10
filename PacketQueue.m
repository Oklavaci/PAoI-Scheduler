classdef PacketQueue < handle
    %PACKETQUEUE  FIFO queue with capacity and drop-on-overflow behavior
    properties
        Capacity    % maximum number of packets
        Buffer      % 1×N array of Packet objects
    end
    
    methods
        function obj = PacketQueue(capacity)
            obj.Capacity = capacity;
            obj.Buffer   = Packet.empty(1,0);
        end
        
        function success = enqueue(obj, pkt)
            %ENQUEUE  Add a packet if there's room
            if numel(obj.Buffer) < obj.Capacity
                obj.Buffer(end+1) = pkt;
                success = true;
            else
                success = false;  % drop packet
            end
        end
        
        function pkt = dequeue(obj)
            %DEQUEUE  Remove and return the head packet
            if isempty(obj.Buffer)
                pkt = [];
            else
                pkt = obj.Buffer(1);
                obj.Buffer(1) = [];
            end
        end
        
        function n = length(obj)
            n = numel(obj.Buffer);
        end
        
        function clear(obj)
            obj.Buffer = Packet.empty(1,0);
        end
    end
end
