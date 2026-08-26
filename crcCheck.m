function errorDetected = crcCheck(receivedBits, generator)
%CRCCHECK Verify a received CRC codeword.
%   errorDetected = CRCCHECK(receivedBits, generator) divides the full
%   received frame by `generator`; a non-zero remainder indicates a
%   detected error. CRC detects all burst errors of length <= degree(G)
%   and is widely used for its strong burst-error detection properties.

    remainder = mod2div(receivedBits, generator);
    errorDetected = any(remainder ~= 0);
end
