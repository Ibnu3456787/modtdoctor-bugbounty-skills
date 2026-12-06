# Bug Bounty Report Template

Copy this structure for every submission. Every section is required — if you
can't fill one, the finding isn't ready (see the quality bar in the README).

---

## Title

`[Severity] One-line impact — root cause in the affected function/endpoint`

Example: `[Medium] withdrawCollateral freezes healthy borrowers when the
volatility buffer reaches the liquidation threshold (ltvBps == 0)`

## Summary

2–4 sentences: what is broken, who is affected, what they lose, and the
trigger condition. No jargon without a plain-language anchor.

## Affected scope

- Program / asset: (exact scope entry)
- Contract address / endpoint: (pinned: chain, address, block)
- Source verification: exact match / similar / unverified (with explorer link)
- Deployed == read: yes, verified by (bytecode hash / method)

## Root cause

The specific code path, with file + function + line references. Explain the
invariant the code intended to enforce and where it breaks. Quote the minimal
code excerpt (a few lines), not the whole file.

## Proof of concept

- PoC type: Foundry test / fork test / bounded API series
- How to run: exact command, pinned fork block if applicable
- Expected result: the assertion that demonstrates loss/abuse
- Actual result: test output (pass count, protocol suite status)
- For API proofs: the request series on the **sensitive** endpoint, with
  request/response/time/account for each attempt

A stranger must be able to run this and see the bug in under five minutes.

## Impact

Quantified: whose funds/state, how much, how fast, repeatable or one-shot,
what preconditions an attacker needs (capital, role, market state), and
whether the trigger needs an attacker at all.

## Severity

Claimed tier + CVSS vector/score where the program uses it. Justify against
the **demonstrated** impact, not the theoretical maximum. State preconditions
honestly — triage downgrades overclaims and upgrades honest ones.

## Duplicate check

What you searched (public disclosures, prior submissions, known issues,
program announcements), when, and what you found. "No duplicates found" is a
claim — show the search.

## Suggested fix

The smallest change that enforces the invariant at the last trusted decision
point, plus a regression test that would have caught the bug.

## Disclosure notes

- Tested only within program scope, own accounts/funds only.
- No user funds touched; mainnet interaction (if any) limited to reads and
  simulations, or explicitly authorized by the program.
- AI assistance used: yes/no (declare per program rules).
