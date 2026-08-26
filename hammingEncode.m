function codeword = hammingEncode(dataBits)
%HAMMINGENCODE Encode data bits into a single-error-correcting Hamming
%   codeword. Parity bits are placed at power-of-two positions
%   (1, 2, 4, 8, ...); data bits fill the remaining positions in order.
%
%   codeword = HAMMINGENCODE(dataBits) returns a 1x(m+r) vector, where
%   r is the smallest integer satisfying 2^r >= m + r + 1.

    dataBits = double(logical(dataBits));
    m = length(dataBits);
    r = 0;
    while 2^r < (m + r + 1)
        r = r + 1;
    end
    n = m + r;
    codeword = zeros(1, n);

    j = 1;
    for i = 1:n
        if bitand(i, i-1) ~= 0   % i is NOT a power of 2 -> data position
            codeword(i) = dataBits(j);
            j = j + 1;
        end
    end

    for p = 1:r
        pos = 2^(p-1);
        parity = 0;
        for i = 1:n
            if bitand(i, pos) ~= 0 && i ~= pos
                parity = xor(parity, codeword(i));
            end
        end
        codeword(pos) = parity;
    end
end
