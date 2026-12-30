import Mathlib

def wilsonZeroCount (n : ℕ) : ℕ :=
  (Nat.digits 3 (2 ^ n)).count 0

def wishpool_target_prop : Prop :=
  Set.Infinite {z : ℕ | ∀ n : ℕ, wilsonZeroCount n ≠ z}
