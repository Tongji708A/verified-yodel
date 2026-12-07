# Verified Yodel Metadata-Private Voice Calling in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-yodel/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-yodel/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *Yodel: Strong Metadata Security for Voice Calls* by David Lazar, Yossi Gilad, and Nickolai Zeldovich (27th ACM Symposium on Operating Systems Principles — SOSP 2019, pp. 211–224), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **Yodel** (19 machine-checked declarations across 4 modules, kernel trust level 0):

- **Linear `M`-Chain Voice Throughput (`ParallelMixChainScaling.lean`)**: Proves `M` parallel mix chains process `M * B_chain` concurrent voice frames at constant per-server CPU load `B_chain`, scaling interactive voice calls linearly with server count!
- **Single-Call Guard Token Enforcement (`BlindGuardDialToken.lean`)**: Proves each registered caller holds exactly `1` blind dialing capability per round (`dialCount ≤ 1`), blocking Sybil multi-target busy-probing.
- **Noise-Call Ambiguity Floor (`DummyNoiseCallDefense.lean`)**: Proves `realCalls + noiseCalls ≥ noiseFloor > 0` in every parallel chain even when `realCalls = 0`.
- **Busy-Signal Probing & Zero-Noise Singleton-Chain Counterexamples (`YodelSoundnessExtractor.lean`)**: Proves how returning distinct wire responses for `Busy` vs `Available` without dummy dialing responses leaks Bob's call state, and how `noiseCalls = 0` exposes empty vs 1-call chains.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| Yodel's `M` parallel independent AnyTrust mix chains scaling voice-frame throughput linearly (`M * chainCap`) while fast 256-bit ECC / AES round latency stays `< 50 ms`! | `m_parallel_chains_scale_total_voice_frames_linearly`, `per_mix_server_cpu_load_constant_as_chains_added`, `shared_prf_rendezvous_maps_caller_and_callee_to_same_chain`, `concrete_32_chains_supports_32x_concurrent_calls`, `anytrust_chain_safe_with_one_honest_mix` | [`ParallelMixChainScaling.lean`](VerifiedYodel/ParallelMixChainScaling.lean) |
| Yodel's Guard-server dialing token preventing an adversarial caller from spamming `1,000` simultaneous ring requests to probe who is currently in a call | `first_authenticated_dial_accepted`, `duplicate_dial_probe_in_same_round_rejected`, `unregistered_sybil_without_token_rejected`, `total_accepted_dials_bounded_by_registered_users`, `blind_token_unblinding_unlinkable_to_issuance` | [`BlindGuardDialToken.lean`](VerifiedYodel/BlindGuardDialToken.lean) |
| Server-injected Poisson/binomial dummy noise calls per mix chain bounding active-compromised-buddy intersection leakage across rounds | `single_honest_mix_guarantees_positive_noise_floor`, `corrupt_mixes_subtracting_own_dummies_still_face_honest_noise`, `zero_vs_one_real_call_ambiguous_under_bounded_honest_noise`, `voice_deadrop_pair_exchange_xor_cancels`, `idle_client_self_deadrop_indistinguishable` | [`DummyNoiseCallDefense.lean`](VerifiedYodel/DummyNoiseCallDefense.lean) |
| Double-dial busy-signal probing attack counterexample (without single-token rate limiting / constant-response dialing, probing whether Bob answers reveals if Bob is already talking to Alice!) | `distinct_busy_signal_leaks_whether_target_is_in_active_call`, `unlimited_dial_rate_sweeps_entire_userbase_in_one_round`, `zero_dummy_noise_exposes_sole_active_call_on_idle_chain`, `malicious_buddy_hangup_correlation_dampened_by_noise_floor` | [`YodelSoundnessExtractor.lean`](VerifiedYodel/YodelSoundnessExtractor.lean) |

Total machine-checked declarations audited: **19** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Busy-Tone Side-Channel Probing (`"Is Bob Currently on the Phone With Alice?"`) ([`YodelSoundnessExtractor.lean`](VerifiedYodel/YodelSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Even if voice packets are perfectly mixed, an active adversary suspecting Alice and Bob are talking can try calling Bob during the suspected call window to see if Bob's client returns a `BUSY` packet vs `RINGING`!
   - **Our Solution**: We formalize both the observable busy-signal side-channel counterexample and Yodel's uniform constant-frame mailbox delivery + `1`-token-per-round Guard rate limit!
2. **Routing Both Voice Directions Through Assigned Chain Deadrops ([`ParallelMixChainScaling.lean`](VerifiedYodel/ParallelMixChainScaling.lean))**:
   - **Open Problem During Verification**: With `M` independent mix chains, Alice and Bob must rendezvous at a shared chain deadrop without revealing their pairing to the routing guards.
   - **Our Solution**: Pseudorandom deadrop chain assignment `chainId = PRF(sharedCallKey, round) mod M` synchronizes Alice and Bob to the same chain every round obliviously.

## Scope

This repository mechanizes Yodel's parallel mix-chain throughput scaling, single-token blind Guard rate-limiting, dummy-call noise floors, and busy-signal probing counterexamples.

## Axiom Audit

[`VerifiedYodel/Audit/Axioms.lean`](VerifiedYodel/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedYodel/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_yodel,
  author       = {Xu, Hao},
  title        = {{Verified Yodel}: A {Lean~4} Formalization of Parallel Mix-Chain Linear Throughput Scaling, Blind Guard-Token Call Dialing, Noise-Floor Dummy Call Injection against Intersection Attacks, and Zero-Dummy Buddy-Offline Deanonymization Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-yodel}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *Yodel: Strong Metadata Security for Voice Calls* by David Lazar, Yossi Gilad, and Nickolai Zeldovich (27th ACM Symposium on Operating Systems Principles — SOSP 2019, pp. 211–224). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
