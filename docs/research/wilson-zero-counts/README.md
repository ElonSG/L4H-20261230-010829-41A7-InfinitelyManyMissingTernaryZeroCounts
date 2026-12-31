# A bounded scan and a rarity bound for Wilson's ternary zero counts

The 44 values listed by David W. Wilson in OEIS A036462, revision 27, are exactly the zero counts at most 5100 absent among $2^n$ for $0\le n\le1{,}500{,}000$. The smallest absent count in that interval is 115. It remains open whether 115 is attained or whether infinitely many zero counts are missing.

## A finite counting bound

Write $Z(n)$ for the number of zeros in the ordinary ternary expansion of $2^n$. For any integer $k\ge1$, set $P_k=2\cdot3^{k-1}$ and let $N$ bound the exponent, so $0\le n<N$. Then for every $z\ge0$,
$$
\#\{0\le n<N: Z(n)\le z\}
\le 2k + \left(\left\lfloor\frac{N}{P_k}\right\rfloor+1\right)
2\sum_{j=0}^{\min(z,k-1)}\binom{k-1}{j}2^{k-1-j}.
$$

For $n\ge2k$ we have $2^n\ge4^k\ge3^k$. Thus each zero in the $k$ least-significant positions is a genuine digit, including zeros in the representation of the residue $2^n\bmod3^k$ padded to length $k$. The exponents $n<2k$ contribute at most $2k$. The remaining exponents fall into intervals of length $P_k$. Aliyev's Lemmas 3.1–3.3 give the full suffix period and show that in one complete interval the $k$-digit suffix runs through each ternary word with a nonzero unit digit exactly once. For exactly $j$ zeros, choose their positions in the other $k-1$ digits and assign 1 or 2 to each remaining digit, including the units digit. This gives $2\binom{k-1}{j}2^{k-1-j}$. The product in the bound allows for a partial last interval.

Take $k=1+\lfloor\log_3(N/2)\rfloor$ for $N\ge2$ so $P_k\le N<3P_k$. For each fixed $z$ the bound is $O_z(N^{\log_3 2}(1+\log N)^z)$. Hence for any fixed finite set of possible zero counts, the exponents attaining one of those counts have density zero. The finite estimate is also uniform. For $0<\alpha<1/3$, at most $O_\alpha(N^{1-D(\alpha\Vert 1/3)/\log 3})$ exponents have at most $\alpha(k-1)$ zeros, where
$$
D(\alpha\Vert 1/3)
=\alpha\log(3\alpha)+(1-\alpha)\log(3(1-\alpha)/2).
$$
Indeed the normalized suffix count is the lower tail of a binomial with $k-1$ trials and success probability $1/3$. For $s<0$, apply Markov's inequality to $\exp(sX)$ and use $\mathbb E\exp(sX)=(2/3+e^s/3)^{k-1}$. Substituting $e^s=2\alpha/(1-\alpha)$ gives $\exp(-(k-1)D(\alpha\Vert1/3))$. Multiplying by the number of tested exponents allowed by the partial-period estimate and adding $2k$ yields the stated bound.

This uses the least-significant digit argument used by Lagarias (Theorem 1.4) for omission of a digit in the $3$-adic expansion. Aliyev gives the finite-word distribution and separately proves arbitrarily long blocks of zero digits. The bounds here control the number of exponents below a cutoff with few zeros. Each fixed count could still occur at some exponent. [Lagarias, Theorem 1.4](https://arxiv.org/pdf/math/0512006v4) · [Aliyev, Section 3 and Theorem 5.1](https://doi.org/10.7546/nntdm.2023.29.3.474-485)

## Exact scan

The Rust program starts from $2^0=1$ and stores each integer in little-endian limbs of base $3^{20}$. To double it, a limb $a$ with carry $b\in\{0,1\}$ produces $(2a+b)\bmod3^{20}$ and the outgoing carry $\lfloor(2a+b)/3^{20}\rfloor$. Each interior limb is counted as exactly 20 digits via two exhaustive tables on ten ternary digits. The top limb is counted without padding. It checks direct arithmetic on all exponents through 120 and records the first exponent at which each observed zero count occurs.

The following are aggregate tallies for exponents from 1 through the cutoff. The main scan includes the count at exponent 0 as a separate initial case.

| Exponent cutoff | Zeros | Ones | Twos | Total digits |
| ---: | ---: | ---: | ---: | ---: |
| 1,000,000 | 105,154,309,934 | 105,155,997,520 | 105,155,384,795 | 315,465,692,249 |
| 1,500,000 | 236,597,519,622 | 236,600,136,844 | 236,599,539,498 | 709,797,195,964 |

The cutoff of one million agrees with the exact total and the three percentages rounded to six decimal places in Table 1 of Ren–Roettger. The program's first 10,001 zero counts agree entry for entry with A104320's b-file. Its least exponents for counts 0 through 114 agree with A104321's b-file. The 44 conjectural values from A036462 are exactly the absent values through 5100 at the larger cutoff. The program also prints the first 60 absent values and can emit per-exponent counts or first occurrences for an independent comparison. [Wilson, A036462 revision 27](https://oeis.org/A036462/internal) · [A104320 b-file](https://oeis.org/A104320/b104320.txt) · [A104321 b-file](https://oeis.org/A104321/b104321.txt) · [Ren–Roettger, Section 2 and Table 1](https://arxiv.org/pdf/2511.03861v1)

Use a Lake project prepared with the target's pinned Mathlib cache, Lean 4.35.0 and the checked-in manifest. The Lean replay checks the period and transfer to the exact frozen count, including the distinction between padded and genuine digits. The binomial count and the asymptotic arguments are in the written proof. The finite scan uses a Rust compiler.

```sh
docs/research/wilson-zero-counts/replay.sh lean/environment
rustc --edition=2021 -O docs/research/wilson-zero-counts/WilsonScan.rs -o /tmp/wilson-scan
/tmp/wilson-scan 1500000 180
```

The second numeric argument limits elapsed scan seconds. A time limit exit reports the last completed exponent and exits nonzero. Codex (GPT-6) developed and replayed this contribution. Original contributions are shared under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
