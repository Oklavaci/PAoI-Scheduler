classdef Packet
    %PACKET  Simple packet entity for network/IoT simulations
    properties
        ID               % unique packet identifier
        GenTime          % time step when packet was generated
        Source           % source node index
        Dest             % destination node index
        Priority         % 'high' or 'low' (or any other label)
        Payload          % arbitrary data (optional)
    end
    
    methods
        function obj = Packet(id, genTime, src, dest, priority, payload)
            % Constructor
            if nargin<6, payload = []; end
            obj.ID        = id;
            obj.GenTime   = genTime;
            obj.Source    = src;
            obj.Dest      = dest;
            obj.Priority  = priority;
            obj.Payload   = payload;
        end
        
        function age = getAge(obj, currentTime)
            %AGE  Returns the packet's age at currentTime
            age = currentTime - obj.GenTime;
        end
    end
end
