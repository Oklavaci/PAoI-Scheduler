function flag = isAccesible(t, T)
%ISINSERVICEINTERVAL  Check if time t lies in any of the service intervals.
%
%   flag = ISINSERVICEINTERVAL(t, T) returns 1 if the scalar time t
%   satisfies τ_k < t < τ_k' for any column k of the 2×n matrix T,
%   where
%       T(1,k) = τ_k   (start of interval k)
%       T(2,k) = τ_k'  (end   of interval k)
%   Otherwise it returns 0.
%
%   Inputs:
%     t  — scalar time (numeric)
%     T  — 2×n numeric array of interval endpoints
%
%   Output:
%     flag — 1 if t is inside any interval, 0 otherwise

    % Vectorized test: true if t in (start,end) for any column
    inAny = (t > T(1,:) & t < T(2,:));
    
    % Convert logical to 0 or 1
    flag = any(inAny) * 1;
end
