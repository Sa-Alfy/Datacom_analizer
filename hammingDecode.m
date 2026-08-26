function [correctedWord, syndromeVal] = hammingDecode(receivedWord)
%HAMMINGDECODE Syndrome-decode a Hamming codeword and auto-correct a
%   single-bit error.
%
%   [correctedWord, syndromeVal] = HAMMINGDECODE(receivedWord)
%   syndromeVal == 0   -> no error detected
%   syndromeVal in 1..n -> position of the (corrected) single-bit error

    receivedWord = double(logical(receivedWord));
    n = length(receivedWord);
    r = floor(log2(n)) + 1;

    syndromeVal = 0;
    for p = 1:r
        pos = 2^(p-1);
        parity = 0;
        for i = 1:n
            if bitand(i, pos) ~= 0
                parity = xor(parity, receivedWord(i));
            end
        end
        syndromeVal = syndromeVal + parity * pos;
    end

    correctedWord = receivedWord;
    if syndromeVal ~= 0 && syndromeVal <= n
        correctedWord(syndromeVal) = ~correctedWord(syndromeVal);
    end
end
