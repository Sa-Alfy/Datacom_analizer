%% demo_case_study.m
% Reproduces the Hamming(7,4) single-bit error correction case study:
%   Data word D = 1011 -> encode -> inject error at bit 5 -> decode -> verify.
% Run this script directly in GNU Octave or MATLAB to see the full trace printed
% to the console, matching the worked example in the project report.

clc;
D = [1 0 1 1];
fprintf('Original data word D = %s\n', mat2str(D));

codeword = hammingEncode(D);
fprintf('Encoded Hamming(7,4) codeword = %s\n', mat2str(codeword));

% Inject a single-bit error at position 5
errorPos = 5;
received = codeword;
received(errorPos) = ~received(errorPos);
fprintf('Received (after bit-flip at position %d) = %s\n', errorPos, mat2str(received));

[corrected, syndrome] = hammingDecode(received);
fprintf('Computed syndrome S = %d\n', syndrome);

if syndrome == 0
    fprintf('No error detected.\n');
else
    fprintf('Error located at bit position %d -> corrected automatically.\n', syndrome);
end
fprintf('Corrected codeword = %s\n', mat2str(corrected));

% Extract the recovered 4 data bits (positions that are not powers of 2)
n = length(corrected);
recoveredData = [];
for i = 1:n
    if bitand(i, i-1) ~= 0
        recoveredData(end+1) = corrected(i); %#ok<AGROW>
    end
end
fprintf('Recovered data bits = %s\n', mat2str(recoveredData));

assert(isequal(corrected, codeword), 'Correction failed to restore original codeword.');
assert(isequal(recoveredData, D), 'Recovered data does not match original.');
fprintf('\nSUCCESS: corrected codeword and recovered data exactly match the original.\n');

%% Also demonstrate VRC and CRC on the same data for comparison
fprintf('\n--- VRC comparison ---\n');
vc = vrcEncode(D);
fprintf('VRC codeword = %s\n', mat2str(vc));
vcErr = vc; vcErr(2) = ~vcErr(2);
fprintf('VRC detects single-bit error: %d\n', vrcCheck(vcErr));

fprintf('\n--- CRC-8 comparison ---\n');
g = crcGenerator('CRC-8');
cc = crcEncode(D, g);
fprintf('CRC-8 codeword = %s\n', mat2str(cc));
ccErr = cc; ccErr(3) = ~ccErr(3);
fprintf('CRC-8 detects single-bit error: %d\n', crcCheck(ccErr, g));
