function [correctedWord, syndromeVal, status] = hammingDecodeSECDED(receivedWord)
%HAMMINGDECODESECDED Decode a SECDED-extended Hamming codeword.
%
%   [correctedWord, syndromeVal, status] = HAMMINGDECODESECDED(receivedWord)
%   receivedWord(1) is the overall parity bit P0; receivedWord(2:end) is
%   the core (m+r)-bit Hamming codeword.
%
%   status is one of:
%       'No Error'
%       'Single-bit error corrected'
%       'Double-bit error detected (uncorrectable)'
%       'Overall parity bit error (corrected)'

    receivedWord = double(logical(receivedWord));
    overallBit = receivedWord(1);
    core = receivedWord(2:end);

    [correctedCore, syndromeVal] = hammingDecode(core);
    overallParityOfFrame = mod(sum(receivedWord), 2);  % 0 => even parity holds

    if syndromeVal == 0 && overallParityOfFrame == 0
        status = 'No Error';
        correctedWord = receivedWord;
    elseif syndromeVal ~= 0 && overallParityOfFrame ~= 0
        status = 'Single-bit error corrected';
        correctedWord = [overallBit, correctedCore];
    elseif syndromeVal ~= 0 && overallParityOfFrame == 0
        status = 'Double-bit error detected (uncorrectable)';
        correctedWord = receivedWord;  % flagged, not corrected
    else
        status = 'Overall parity bit error (corrected)';
        correctedWord = receivedWord;
        correctedWord(1) = ~correctedWord(1);
    end
end
