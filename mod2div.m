function remainder = mod2div(dividend, divisor)
%MOD2DIV Modulo-2 (XOR-based) polynomial long division.
%   remainder = MOD2DIV(dividend, divisor) performs binary polynomial
%   division of `dividend` by `divisor` using XOR instead of subtraction,
%   and returns the remainder, whose length equals length(divisor) - 1.
%
%   `divisor` must start with a 1 (i.e., its leading coefficient is 1).

    n = length(divisor);
    temp = dividend;
    for i = 1:(length(dividend) - n + 1)
        if temp(i) == 1
            temp(i:i+n-1) = xor(temp(i:i+n-1), divisor);
        end
    end
    remainder = temp(end-n+2:end);
end
