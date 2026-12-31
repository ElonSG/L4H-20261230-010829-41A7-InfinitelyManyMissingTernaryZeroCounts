-- SPDX-License-Identifier: CC-BY-4.0
import TernaryTarget

namespace WilsonSuffix

def paddedTail : ℕ → ℕ → List ℕ
  | 0, _ => []
  | k + 1, n => n % 3 :: paddedTail k (n / 3)

theorem paddedTail_mod (k n : ℕ) :
    paddedTail k (n % 3 ^ k) = paddedTail k n := by
  induction k generalizing n with
  | zero => rfl
  | succ k ih =>
    rw [pow_succ', paddedTail, paddedTail, Nat.mod_mul_right_mod, Nat.mod_mul_right_div_self, ih]

theorem paddedTail_take (k n : ℕ) (hn : 3 ^ k ≤ n) :
    paddedTail k n = (Nat.digits 3 n).take k := by
  induction k generalizing n with
  | zero => simp [paddedTail]
  | succ k ih =>
    have hn0 : n ≠ 0 := Nat.ne_of_gt ((by positivity : 0 < 3 ^ (k + 1)).trans_le hn)
    have hdiv : 3 ^ k ≤ n / 3 := (Nat.le_div_iff_mul_le (by decide)).2
      (by simpa only [pow_succ] using hn)
    rw [paddedTail, Nat.digits_eq_cons_digits_div (by decide) hn0,
      List.take_succ_cons, ih _ hdiv]

/-- Aliyev's period lifting for the least-significant ternary digit block. -/
theorem power_period_shift (k : ℕ) :
    ∃ c : ℕ, c % 3 = 1 ∧ (2 : ℕ) ^ (2 * 3 ^ k) = 1 + 3 ^ (k + 1) * c := by
  induction k with
  | zero => exact ⟨1, rfl, rfl⟩
  | succ k ih =>
    obtain ⟨c, hc, he⟩ := ih
    let a : ℕ := 3 ^ k
    have ha : 3 ^ (k + 1) = 3 * a := pow_succ' _ _
    have hb : 3 ^ (k + 1 + 1) = 3 * (3 * a) := by rw [pow_succ', ha]
    refine ⟨c + 3 * a * c ^ 2 + 3 * a ^ 2 * c ^ 3, ?_, ?_⟩
    · simp [Nat.add_mod, Nat.mul_mod, hc]
    · rw [ha, hb, show 2 * (3 * a) = (2 * 3 ^ k) * 3 by simp [a]; omega,
        pow_mul, he, ha]
      ring

/-- Equality of digit blocks repeats exactly on the known suffix period. -/
theorem suffix_period (k n m : ℕ) :
    (2 : ℕ)^n % 3^(k+1) = (2 : ℕ)^m % 3^(k+1) ↔
      n % (2 * 3^k) = m % (2 * 3^k) := by
  let u := ZMod.unitOfCoprime (n := 3^(k+1)) 2 ((by decide : Nat.Coprime 2 3).pow_right _)
  have hu (j : ℕ) : u ^ j = 1 ↔ (2 : ℕ)^j ≡ 1 [MOD 3^(k+1)] := by
    rw [← ZMod.natCast_eq_natCast_iff, Nat.cast_pow, Nat.cast_one, Nat.cast_two]
    exact Units.ext_iff
  have horder : orderOf u = 2 * 3^k := by
    apply orderOf_eq_of_pow_and_pow_div_prime (by positivity)
    · obtain ⟨c, _, hc⟩ := power_period_shift k
      rw [hu, hc]
      exact (Nat.left_modEq_add_iff.mpr (dvd_mul_right _ _)).symm
    · intro l hl hld he
      rcases hl.dvd_mul.mp hld with htwo | hthree
      · have h : l = 2 := (Nat.prime_two.eq_one_or_self_of_dvd _ htwo).resolve_left hl.ne_one
        subst l
        have hmod := (hu _).1 he
        have hmod3 := hmod.of_dvd (dvd_pow_self 3 (Nat.succ_ne_zero k))
        rw [Nat.mul_comm, Nat.mul_div_cancel _ (by decide : 0 < 2)] at hmod3
        obtain ⟨j, hj⟩ := (by decide : Odd (3 : ℕ)).pow (n := k)
        have h4 : ((2 : ℕ)^2) ≡ 1 [MOD 3] := by decide
        have hh := (h4.pow j).mul_right 2
        rw [hj, pow_add, pow_mul, pow_one] at hmod3
        have hbad : ¬ ((2 : ℕ) ≡ 1 [MOD 3]) := by decide
        have hh' : (2 : ℕ) ≡ (2 ^ 2) ^ j * 2 [MOD 3] := by
          simpa only [one_pow, one_mul] using hh.symm
        exact hbad (hh'.trans hmod3)
      · have h : l = 3 :=
          (Nat.prime_three.eq_one_or_self_of_dvd _ (hl.dvd_of_dvd_pow hthree)).resolve_left hl.ne_one
        subst l
        cases k with
        | zero => norm_num at hthree
        | succ k =>
          have hmod := (hu _).1 he
          rw [show 2 * 3^(k+1) / 3 = 2 * 3^k by
            rw [pow_succ, ← Nat.mul_assoc, Nat.mul_div_cancel _ (by decide : 0 < 3)]] at hmod
          obtain ⟨c, hc, heq⟩ := power_period_shift k
          rw [heq] at hmod
          have hdvd := Nat.left_modEq_add_iff.mp hmod.symm
          rw [pow_succ] at hdvd
          have hcdvd := Nat.dvd_of_mul_dvd_mul_left (by positivity : 0 < 3^(k+1)) hdvd
          have hzero := Nat.mod_eq_zero_of_dvd hcdvd
          omega
  have hnm : u ^ n = u ^ m ↔
      (2 : ℕ)^n % 3^(k+1) = (2 : ℕ)^m % 3^(k+1) := by
    rw [← ZMod.natCast_eq_natCast_iff', Nat.cast_pow, Nat.cast_pow,
      Nat.cast_two]
    exact Units.ext_iff
  rw [← hnm, pow_inj_mod, horder]

def admissibleResidues (k z : ℕ) : Finset ℕ :=
  (Finset.range (3 ^ k)).filter fun r => r % 3 ≠ 0 ∧ (paddedTail k r).count 0 ≤ z

def exponentsWithFewZeros (N k z : ℕ) : Finset ℕ :=
  (Finset.range N).filter fun n => 2 * k ≤ n ∧ wilsonZeroCount n ≤ z

/-- Transfer an at-most count for padded suffixes to genuine zeros in the frozen count.
The hypothesis on exponent classes is the full-period property of the suffix blocks. -/
theorem genuine_zeros_bound (N k z P : ℕ) (hk : 0 < k)
    (hperiod : ∀ n m : ℕ, (2 : ℕ)^n % 3^k = (2 : ℕ)^m % 3^k → n % P = m % P) :
    (exponentsWithFewZeros N k z).card ≤
      (N / P + 1) * (admissibleResidues k z).card := by
  let f : ℕ → ℕ × ℕ := fun n => (n / P, 2^n % 3^k)
  rw [← Finset.card_range (N / P + 1), ← Finset.card_product]
  apply Finset.card_le_card_of_injOn f
  · intro n hn
    have h := Finset.mem_filter.mp hn
    have hN := Finset.mem_range.mp h.1
    have hn' : 3 ^ k ≤ (2 : ℕ) ^ n := by
      calc
        3 ^ k ≤ 4 ^ k := Nat.pow_le_pow_left (by decide : 3 ≤ 4) k
        _ = 2 ^ (2 * k) := by rw [pow_mul]; rfl
        _ ≤ 2 ^ n := Nat.pow_le_pow_right (by decide) h.2.1
    have htail : (paddedTail k ((2 : ℕ) ^ n % 3 ^ k)).count 0 ≤ wilsonZeroCount n := by
      rw [paddedTail_mod, paddedTail_take _ _ hn']
      exact (List.take_sublist _ _).count_le 0
    refine Finset.mem_product.mpr ⟨Finset.mem_range.mpr (Nat.lt_succ_of_le
      (Nat.div_le_div_right hN.le)), Finset.mem_filter.mpr ⟨Finset.mem_range.mpr
        (Nat.mod_lt _ (by positivity)), ?_, htail.trans h.2.2⟩⟩
    obtain ⟨j, rfl⟩ := Nat.exists_eq_succ_of_ne_zero hk.ne'
    change ((2 : ℕ) ^ n % 3 ^ (j + 1)) % 3 ≠ 0
    rw [pow_succ', Nat.mod_mul_right_mod]
    intro hzero
    have hdiv : 3 ∣ (2 : ℕ) ^ n := Nat.dvd_of_mod_eq_zero hzero
    have hbad := Nat.prime_three.dvd_of_dvd_pow hdiv
    exact (by decide : ¬3 ∣ (2 : ℕ)) hbad
  · intro n _ m _ he
    exact Nat.ext_div_mod (congrArg Prod.fst he) (hperiod _ _ (congrArg Prod.snd he))

theorem genuine_zeros_bound_at_period (N k z : ℕ) :
    (exponentsWithFewZeros N (k + 1) z).card ≤
      (N / (2 * 3^k) + 1) * (admissibleResidues (k + 1) z).card :=
  genuine_zeros_bound _ _ _ _ (Nat.succ_pos _) (fun n m => (suffix_period k n m).1)

/-- Small genuine counts and the suffix bound at the first nonconstant suffix length. -/
theorem examples :
    (List.range 12).map wilsonZeroCount = [0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 1, 1] ∧
    (admissibleResidues 3 1).card = 16 := by
  decide +kernel

#print axioms paddedTail_take
#print axioms power_period_shift
#print axioms suffix_period
#print axioms genuine_zeros_bound
#print axioms genuine_zeros_bound_at_period
#print axioms examples

end WilsonSuffix
