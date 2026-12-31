// SPDX-License-Identifier: CC-BY-4.0
use std::time::{Duration, Instant};

const DIGITS_PER_HALF: u32 = 10;
const HALF: usize = 3usize.pow(DIGITS_PER_HALF);
const BASE: u64 = HALF as u64 * HALF as u64;
const OEIS_CANDIDATES: [usize; 44] = [
    115, 124, 139, 243, 367, 445, 783, 914, 958, 1095, 1112, 1200, 1239, 1312, 1487, 1752, 1902,
    2013, 2504, 2583, 2620, 2697, 2725, 2754, 2881, 3015, 3365, 3443, 3612, 3673, 3980, 3984, 4002,
    4105, 4184, 4212, 4315, 4343, 4394, 4477, 4516, 4862, 4918, 5100,
];

fn table() -> Vec<[u8; 3]> {
    let mut counts = vec![[0; 3]; HALF];
    counts[0][0] = DIGITS_PER_HALF as u8;
    for i in 1..HALF {
        let mut row = counts[i / 3];
        row[0] -= 1;
        row[i % 3] += 1;
        counts[i] = row;
    }
    counts
}

fn top_counts(mut active: u64) -> [usize; 3] {
    assert!(active != 0);
    let mut result = [0; 3];
    while active != 0 {
        result[(active % 3) as usize] += 1;
        active /= 3;
    }
    result
}

fn step(limbs: &mut Vec<u64>, counts: &[[u8; 3]]) -> [usize; 3] {
    let mut digits = [0; 3];
    let mut carry = 0;
    let (top, rest) = limbs.split_last_mut().expect("one or more limbs");
    for limb in rest {
        let doubled = *limb * 2 + carry;
        carry = u64::from(doubled >= BASE);
        *limb = doubled - carry * BASE;
        let low = counts[*limb as usize % HALF];
        let high = counts[*limb as usize / HALF];
        for digit in 0..3 {
            digits[digit] += usize::from(low[digit] + high[digit]);
        }
    }
    let doubled = *top * 2 + carry;
    if doubled >= BASE {
        *top = doubled - BASE;
        let low = counts[*top as usize % HALF];
        let high = counts[*top as usize / HALF];
        for digit in 0..3 {
            digits[digit] += usize::from(low[digit] + high[digit]);
        }
        limbs.push(1);
        digits[1] += 1;
    } else {
        *top = doubled;
        let top = top_counts(doubled);
        for digit in 0..3 {
            digits[digit] += top[digit];
        }
    }
    digits
}

fn main() {
    let mut args = std::env::args().skip(1);
    let through: usize = args
        .next()
        .expect("maximum exponent")
        .parse()
        .expect("natural number");
    let seconds: u64 = args
        .next()
        .expect("time limit in seconds")
        .parse()
        .expect("natural number");
    let detail = match args.next().as_deref() {
        None => 0,
        Some("counts") => 1,
        Some("first") => 2,
        Some(_) => panic!("expected counts or first"),
    };
    assert!(args.next().is_none() && through > 0 && seconds > 0);
    let start = Instant::now();
    let budget = Duration::from_secs(seconds);
    let counts = table();
    let mut limbs = vec![1];
    let mut first = vec![None; through + 1];
    first[0] = Some(0);
    let mut aggregate = [0u128; 3];
    let mut complete = 0;
    if detail == 1 {
        println!("0 0");
    }
    for n in 1..=through {
        if start.elapsed() >= budget {
            break;
        }
        let counts_n = step(&mut limbs, &counts);
        if n <= 120 {
            assert_eq!(counts_n, direct_counts(1u128 << n));
        }
        if detail == 1 {
            println!("{n} {}", counts_n[0]);
        }
        first[counts_n[0]].get_or_insert(n);
        for digit in 0..3 {
            aggregate[digit] += counts_n[digit] as u128;
        }
        complete = n;
    }
    let missing: Vec<_> = OEIS_CANDIDATES
        .iter()
        .copied()
        .filter(|&candidate| first.get(candidate).copied().flatten().is_none())
        .collect();
    let first_missing: Vec<_> = (0..first.len())
        .filter(|&count| first[count].is_none())
        .take(60)
        .collect();
    let missing_through_last_candidate: Vec<_> = (0..=OEIS_CANDIDATES[OEIS_CANDIDATES.len() - 1])
        .filter(|&count| first.get(count).copied().flatten().is_none())
        .collect();
    println!("last exponent {complete}, digit counts by digit 0/1/2: {aggregate:?}");
    println!("OEIS values absent: {missing:?}");
    println!("first 60 absent counts: {first_missing:?}");
    println!("absent counts through 5100: {missing_through_last_candidate:?}");
    println!(
        "first observed Wilson-list counts: {:?}",
        OEIS_CANDIDATES
            .iter()
            .copied()
            .filter_map(|count| first
                .get(count)
                .copied()
                .flatten()
                .map(|power| (count, power)))
            .collect::<Vec<_>>()
    );
    if detail == 2 {
        for (count, n) in first.into_iter().enumerate() {
            if let Some(n) = n {
                println!("{count} {n}");
            }
        }
    }
    println!(
        "elapsed {:.3}s, reason {}",
        start.elapsed().as_secs_f64(),
        if complete == through {
            "requested cutoff reached"
        } else {
            "time limit reached"
        }
    );
    if complete != through {
        std::process::exit(1);
    }
}

fn direct_counts(mut value: u128) -> [usize; 3] {
    let mut count = [0; 3];
    while value != 0 {
        count[(value % 3) as usize] += 1;
        value /= 3;
    }
    count
}
