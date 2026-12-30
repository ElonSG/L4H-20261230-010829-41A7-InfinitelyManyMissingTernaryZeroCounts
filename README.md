# Infinitely many missing ternary zero counts

## Original statement

Are there infinitely many nonnegative integers that never occur as the zero count of a power of two?

## Source or original work

David W. Wilson posed both conjectures in the OEIS entry. Antti Karttunen edited the comments. Yagub N. Aliyev proved that long zero blocks occur, which gives unbounded attained counts. Xuyi Ren and Christian Roettger computed digit statistics through one million exponents.

## Definitions and assumptions

For a nonnegative integer $n$, count the zeros in the ordinary base-three expansion of $2^n$, without leading zeros. The expansion of $2^0$ is the single digit $1$.

[Portal preparation and Lean input](lean/preparation/portal-publication/README.md)

## Original paper

Missing counts of zero digits in the ternary expansions of powers of two

https://raw.githubusercontent.com/oeis/oeisdata/72c53dd50967ac7166f7d31bf79be95174ec5bc6/seq/A036/A036462.seq

Paper 6b341b72c83c33050539b5a1 / 3 / root

SHA-256: ff549f139ea86adb5957f2413d79bb695b9feff6298611b5cc3cb9effe167148

OEIS A036462, revision 27, line 6, Conjecture 2

Conjecture 2: This sequence is infinite.
