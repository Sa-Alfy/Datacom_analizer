function codeword = crcEncode(dataBits, generator)
%CRCENCODE Append a CRC checksum computed by modulo-2 polynomial division.
%   codeword = CRCENCODE(dataBits, generator) appends r = length(generator)-1
%   zero bits to dataBits, divides by `generator` using mod2div, and
%   appends the resulting remainder as the CRC checksum.

    r = length(generator) - 1;
    appended = [double(logical(dataBits)), zeros(1, r)];
    remainder = mod2div(appended, generator);
    codeword = [double(logical(dataBits)), remainder];
end
