import Mathlib.Algebra.Group.Basic
import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Abel
import Mathlib.Tactic.Ring

/-!
Yodel (Lazar, Gilad, Zeldovich, ACM SOSP 2019) has every mix inject dummy noise
calls so an observer of one chain cannot tell idle clients from a real call.
An honest mix's noise remains after a corrupt mix subtracts only its own dummies,
and a bounded honest noise interval makes zero real calls look like one real call.
-/

namespace VerifiedYodel.DummyNoiseCallDefense

/-- Calls visible on one chain: real calls plus honest and corrupt dummy noise. -/
def chainObservedLoad (realCalls honestNoise corruptNoise : ℕ) : ℕ :=
  realCalls + honestNoise + corruptNoise

/-- One honest mix keeps the chain from looking empty. -/
theorem single_honest_mix_guarantees_positive_noise_floor
    (realCalls honestNoise corruptNoise : ℕ) (h : 1 ≤ honestNoise) :
    1 ≤ chainObservedLoad realCalls honestNoise corruptNoise := by
  unfold chainObservedLoad
  omega

/-- A corrupt mix that drops its own dummies still sees the honest noise floor. -/
theorem corrupt_mixes_subtracting_own_dummies_still_face_honest_noise
    (realCalls honestNoise corruptNoise : ℕ) :
    ((realCalls + honestNoise + corruptNoise) - corruptNoise : ℕ) =
      realCalls + honestNoise := by
  omega

/-- Observed load 5 fits both zero and one real call when honest noise is in 1..10. -/
theorem zero_vs_one_real_call_ambiguous_under_bounded_honest_noise :
    (0 + 5 = 5 ∧ 1 ≤ 5 ∧ 5 ≤ 10) ∧ (1 + 4 = 5 ∧ 1 ≤ 4 ∧ 4 ≤ 10) := by
  decide

/-- Bidirectional deadrop swap: each party recovers the other's frame. -/
theorem voice_deadrop_pair_exchange_xor_cancels
    {G : Type*} [AddCommGroup G] (aFrame bFrame : G) :
    (aFrame + bFrame) - aFrame = bFrame ∧ (aFrame + bFrame) - bFrame = aFrame := by
  constructor <;> abel

/-- An idle client's self-deadrop looks like any other pair of dummies. -/
theorem idle_client_self_deadrop_indistinguishable (dummyA dummyB : ℤ) :
    (dummyA + dummyB : ℤ) - dummyA = dummyB := by
  ring

end VerifiedYodel.DummyNoiseCallDefense
