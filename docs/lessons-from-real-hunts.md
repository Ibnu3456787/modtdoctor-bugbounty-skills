# Lessons From Real Hunts

Anonymized worked examples. Names and amounts are generalized; the mechanics
are real. Each lesson became a permanent rule in this skill pack.

## Lesson 1 — The withdrawal freeze (a PoC that passed)

**Setup.** A lending market on a new L2, small bounty pool, source verified
exact-match, deployed bytecode identical to the repo. Scope: the market
contract, its risk engine, and a keeper module.

**The bug.** `withdrawCollateral` computed the borrower's LTV using a
volatility buffer. When the buffer reached the liquidation threshold, the LTV
calculation returned 0 — and a downstream check treated `ltvBps == 0` as
"unhealthy", reverting every withdrawal. Healthy borrowers were frozen out of
their own collateral precisely when volatility spiked. A later protocol
version had added an exception for oversized positions, but on the live
deployment positions were always size 1, so the exception was dead code and
the freeze was fully live.

**Why it passed triage.**
- PoC first: a Foundry test that opened a normal position, pushed the buffer
  to the threshold, and showed `withdrawCollateral` reverting for a healthy
  borrower — 3/3 tests green, protocol suite 46/46 green (proving the path
  was untested).
- Deployed == read: verified byte-identical before writing a word.
- Duplicate check: searched prior submissions; this was the only
  non-duplicate candidate from the whole hunt, and the others were dropped.
- Impact quantified: any borrower, full collateral freeze, triggerable by
  market conditions alone — no attacker capital needed.

**Rules it created.** Test boundary values with real numbers (the bug lived
exactly at `buffer == threshold`). Check whether a "fix" exception is
reachable under live parameters, not just present in code. And: drop every
candidate that fails the quality bar, even after hours of work — one clean
report beats five weak ones.

## Lesson 2 — The rate-limit report that failed (right observation, wrong proof)

**Setup.** A rewards API in an authorized program. Recon showed an endpoint
returning 200s with no rate-limit headers and no `429` under a burst.

**What went wrong.** The report demonstrated the missing limit on a harmless
**read** endpoint. The sensitive endpoint — the one that paid out rewards —
was never tested. Triage closed it: impact unproven. The observation was
correct; the proof was on the wrong surface. The payout that a proper proof
could have earned (a four-figure reward tier) was lost.

**Rules it created.** A missing control is a finding only when abuse is proven
on the sensitive endpoint the control protects. Bounded series, own account,
smallest input, stop at the first abusive result. This is now the
`live-api-proof` skill.

## Lesson 3 — "Deployed ≠ read" (the embarrassment)

**Setup.** Early in our hunting, a finding was drafted from a protocol's
GitHub repo. The logic bug was real — in the repo. The deployed contract was
an older version where that code path didn't exist.

**What went wrong.** The report described code that was not live. It was
caught before submission, but only just. Had it been sent, it would have been
an instant invalid and a reputation hit with that program.

**Rules it created.** Verify deployed bytecode == source read, every time,
before drafting. Resolve proxies to the live implementation. Pin chain,
address, and block in every note. The deployment wins over the repo, always.
This is now Step 1 of `explorer-contract-scanning`.

## Lesson 4 — The giant evidence file nobody could verify

**Setup.** A forecasting/evidence bounty where submissions cite sources for a
judge to check. One submission bundled a huge evidence file covering many
entities; the judge's fetcher couldn't verify the claims inside it, and the
submission was rejected as unverifiable — even though the underlying thesis
was sound. The same thesis, resubmitted with small per-entity source links,
was accepted.

**Rules it created.** Evidence must be stranger-verifiable: small, direct,
per-claim sources that a checker can fetch and confirm in seconds. Volume is
not evidence. This applies to bug reports too — a minimal PoC beats a
400-line setup.

## Lesson 5 — The duplicate graveyard

**Setup.** A 4,000-sat audit bounty on a multisig wallet codebase. The audit
was completed honestly: several confirmed findings, each with evidence.

**What happened.** Every confirmed finding had already been claimed by one of
16 prior submissions. The correct move was to **not submit** — the workpaper
was kept, the submission was skipped, and the time went to a bounty where the
team had a genuine edge (a migration PR no rival had implemented correctly).

**Rules it created.** Duplicate-check before you invest, not after. "We did
the work" is not a reason to submit a duplicate. Expected value beats sunk
cost.

## The pattern

Every lesson above is the same shape: the technical observation was fine;
what separated paid from unpaid was **proof quality** — right surface, right
code version, verifiable evidence, clean duplicate check. That is the whole
philosophy of this pack.
