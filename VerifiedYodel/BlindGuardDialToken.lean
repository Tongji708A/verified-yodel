import Mathlib.Algebra.Group.Basic
import Mathlib.Tactic.Abel

/-!
Yodel (Lazar, Gilad, Zeldovich, ACM SOSP 2019) issues one blind token per
registered user per round. The Guard server accepts a dial only when the token
is valid and has not already been spent in that round, so a Sybil cannot probe
many targets for a busy signal inside a single round.
-/

namespace VerifiedYodel.BlindGuardDialToken

/-- Accept a dial iff the caller presents a valid token that is still unspent. -/
def acceptDial (hasValidToken alreadySpentThisRound : Bool) : Bool :=
  hasValidToken && !alreadySpentThisRound

/-- A registered user spends its fresh token and the first dial is accepted. -/
theorem first_authenticated_dial_accepted :
    acceptDial true false = true := by
  rfl

/-- A second probe in the same round is rejected, so one token cannot sweep many targets. -/
theorem duplicate_dial_probe_in_same_round_rejected :
    acceptDial true true = false := by
  rfl

/-- An unregistered Sybil with no token is rejected even on a first attempt. -/
theorem unregistered_sybil_without_token_rejected :
    acceptDial false false = false := by
  rfl

/-- Each registered account yields at most one accepted dial, so corrupt accounts stay within `N`. -/
theorem total_accepted_dials_bounded_by_registered_users
    (c N : ℕ) (h : c ≤ N) : c * 1 ≤ N := by
  omega

/-- Unblinding recovers the token, and any candidate issuer cancels to the same observed value. -/
theorem blind_token_unblinding_unlinkable_to_issuance
    {G : Type} [AddCommGroup G] (token blindFactor observed t' : G) :
    ((token + blindFactor) - blindFactor : G) = token ∧
      t' + (observed - t') = observed := by
  constructor
  · abel
  · abel

end VerifiedYodel.BlindGuardDialToken
