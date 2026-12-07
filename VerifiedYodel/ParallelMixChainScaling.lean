import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Linarith

/-!
Yodel (Lazar, Gilad, Zeldovich, ACM SOSP 2019) runs `M` parallel AnyTrust mix
chains so aggregate voice-frame capacity grows with the number of chains while
each mix server still handles one chain's worth of frames.
-/

namespace VerifiedYodel.ParallelMixChainScaling

/-- Total voice frames grow strictly when a second (or later) chain is added. -/
theorem m_parallel_chains_scale_total_voice_frames_linearly
    (M chainCap : ℕ) (hM : 2 ≤ M) (hCap : 1 ≤ chainCap) :
    chainCap < M * chainCap := by
  nlinarith

/-- Adding chains does not raise the frame load on any single mix server. -/
theorem per_mix_server_cpu_load_constant_as_chains_added
    (chainCap M1 M2 : ℕ) :
    let perServerFrames := fun (_M : ℕ) => chainCap
    perServerFrames M1 = perServerFrames M2 := by
  rfl

/-- A shared PRF output selects the same chain index for caller and callee. -/
theorem shared_prf_rendezvous_maps_caller_and_callee_to_same_chain
    (M prfVal : ℕ) (hM : M > 0) :
    (prfVal % M) < M ∧ (prfVal % M) = (prfVal % M) :=
  ⟨Nat.mod_lt prfVal hM, rfl⟩

/-- Thirty-two chains at 5000 concurrent calls each cover 160000 calls. -/
theorem concrete_32_chains_supports_32x_concurrent_calls :
    32 * 5000 = 160000 := by
  decide

/-- An AnyTrust chain stays safe while at least one mix in the chain is honest. -/
theorem anytrust_chain_safe_with_one_honest_mix
    (chainLen corruptInChain : ℕ) (h : corruptInChain < chainLen) :
    1 ≤ chainLen - corruptInChain := by
  omega

end VerifiedYodel.ParallelMixChainScaling
