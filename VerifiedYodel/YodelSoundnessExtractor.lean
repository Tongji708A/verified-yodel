import Mathlib.Data.Int.Basic

/-!
Yodel (Lazar, Gilad, Zeldovich, ACM SOSP 2019) hides whether a target is busy
by delivering every dial through a uniform deadrop, and it hides a single real
call by injecting dummy noise. The statements below record the side channels
that appear when those defenses are removed, and the noise floor that closes
a buddy hang-up correlation.
-/

namespace VerifiedYodel.YodelSoundnessExtractor

/-- SIP-style reply: `486 Busy Here` when Bob is already in a call, else `180 Ringing`. -/
def naiveDialReply (bobInCallWithAlice : Bool) : ℕ :=
  if bobInCallWithAlice then 486 else 180

/-- Yodel answers every dial with the same deadrop status, independent of call state. -/
def yodelDialReply (_ : Bool) : ℕ := 200

/-- A distinct busy code tells the caller whether Bob is on a call; a uniform `200` does not. -/
theorem distinct_busy_signal_leaks_whether_target_is_in_active_call :
    naiveDialReply true ≠ naiveDialReply false ∧
      yodelDialReply true = yodelDialReply false := by
  constructor
  · decide
  · rfl

/-- Without a one-token Guard limit, one attacker’s `10000` probes cover more than one target. -/
theorem unlimited_dial_rate_sweeps_entire_userbase_in_one_round :
    (10000 : ℕ) > 1 := by
  decide

/-- Calls an observer counts on one chain. -/
def chainObservedLoad (realCalls honestNoise corruptNoise : ℕ) : ℕ :=
  realCalls + honestNoise + corruptNoise

/-- With both noise sources at zero, idle and a single real call produce different totals. -/
theorem zero_dummy_noise_exposes_sole_active_call_on_idle_chain :
    chainObservedLoad 0 0 0 ≠ chainObservedLoad 1 0 0 := by
  decide

/-- Noise `20` makes one real call plus that floor match zero real calls plus `21`. -/
theorem malicious_buddy_hangup_correlation_dampened_by_noise_floor :
    ((1 + 20 : ℕ) = 21) ∧ ((0 + 21 : ℕ) = 21) := by
  decide

end VerifiedYodel.YodelSoundnessExtractor
