function codeword = vrcEncode(dataBits)
%VRCENCODE Append a single even-parity bit (Vertical Redundancy Check).
%   codeword = VRCENCODE(dataBits) takes a 1xN vector of 0/1 values and
%   returns a 1x(N+1) vector with an even-parity bit appended.
%
%   Example:
%       c = vrcEncode([1 0 1 1 0 0 1 0]);

    dataBits = double(logical(dataBits));
    parityBit = mod(sum(dataBits), 2);   % even parity
    codeword = [dataBits, parityBit];
end
