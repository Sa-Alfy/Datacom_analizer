function codeword = hammingEncodeSECDED(dataBits)
%HAMMINGENCODESECDED Hamming code with an extra overall parity bit P0,
%   giving Single-Error-Correction, Double-Error-Detection (SECDED).
%
%   codeword = HAMMINGENCODESECDED(dataBits) returns [P0, hammingEncode(dataBits)],
%   where P0 is the even parity of the entire (m+r)-bit Hamming codeword.

    core = hammingEncode(dataBits);
    P0 = mod(sum(core), 2);
    codeword = [P0, core];
end
