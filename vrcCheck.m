function errorDetected = vrcCheck(receivedBits)
%VRCCHECK Recompute parity of a received VRC codeword.
%   errorDetected = VRCCHECK(receivedBits) returns true if the parity of
%   the received word (including the parity bit) is non-zero, indicating
%   an odd number of bit errors. VRC cannot detect an even number of
%   simultaneous bit errors and cannot correct any error.

    receivedBits = double(logical(receivedBits));
    checkSum = mod(sum(receivedBits), 2);
    errorDetected = (checkSum ~= 0);
end
