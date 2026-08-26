function g = crcGenerator(name)
%CRCGENERATOR Return the generator polynomial (as a bit vector) for a
%named standard CRC, MSB first, leading coefficient always 1.
%
%   g = CRCGENERATOR('CRC-8')     -> x^8 + x^2 + x + 1        (9 bits)
%   g = CRCGENERATOR('CRC-CCITT') -> x^16 + x^12 + x^5 + 1    (17 bits)

    switch upper(name)
        case 'CRC-8'
            g = [1 0 0 0 0 0 1 1 1];
        case 'CRC-CCITT'
            g = [1 0 0 0 1 0 0 0 0 0 0 1 0 0 0 0 1];
        otherwise
            error('crcGenerator:unknown', 'Unknown CRC generator "%s".', name);
    end
end
