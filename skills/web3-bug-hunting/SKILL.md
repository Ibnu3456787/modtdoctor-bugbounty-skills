---
name: web3-bug-hunting
description: Smart-contract bug hunting for authorized bug bounty programs — the 10 DeFi bug classes behind most critical findings, grep-first patterns, the sibling-function rule, Foundry PoC discipline, and the 7-Question Gate for triage. Use for any Solidity/Rust contract audit or Immunefi-style hunt.
---

# Web3 Bug Hunting

> Authorized testing only: hunt inside a published program scope or on code you
> own. Read the scope, reward tiers, and duplicate rules before you read code.

## The 10 bug classes

Ranked by how often they produce critical/high findings in public DeFi bounties:

1. **Accounting state desync** — phantom yield, early-return skips, state updated
   in the wrong order, totals that drift from the sum of parts.
2. **Access control** — missing modifier on a *sibling* function, existence check
   instead of ownership check, a modifier that silently no-ops, uninitialized proxy.
3. **Incomplete code path** — create/deposit has a reverse (refund, state cleanup)
   that update/cancel forgot to mirror.
4. **Off-by-one & boundary** — `>` vs `>=` at period, time, and array boundaries;
   the last chunk/position behaves differently from the rest.
5. **Oracle / price manipulation** — missing staleness check, missing confidence
   interval, short TWAP window, single-source price.
6. **ERC4626 vault attacks** — first-depositor inflation, transfers that don't
   move the lock record with the shares.
7. **Reentrancy** — single, cross-function, cross-contract, and read-only
   reentrancy; check-effects-interactions order.
8. **Flash-loan attacks** — spot-price reads from reserves or `slot0` inside the
   same transaction as the manipulation.
9. **Signature replay** — signed hash missing nonce, chainId, or contract address.
10. **Proxy / upgrade** — storage collision, uninitialized implementation,
    `delegatecall` to a user-controlled address.

## THE ONE RULE: read all sibling functions

If `vote()` has a modifier, check `poke()`, `reset()`, `harvest()`. The missing
modifier on the sibling **is** the bug. Most access-control criticals are not
"no auth anywhere" — they are "auth everywhere except one function the author
added later." Grep for every external/public function and tabulate which guard
each one carries; the odd one out is your lead.

## Pre-dive kill signals (check before deep review)

- TVL under ~$500K and no bounty pool to match — low expected value.
- Two or more top-tier audits on a simple, small codebase — heavily picked over.
- Scope excludes the interesting surface (e.g. only the frontend, only new code
  with no value at risk).
- The program pays only for on-chain extraction with your own capital at risk —
  that is a different risk class; price it before you start.

## Hunting workflow

1. **Map the value flows.** Where does value enter, sit, and leave? Every bug
   that matters moves value or freezes it.
2. **Grep the bug classes.** Search for the patterns above (unguarded setters,
   `transferFrom` without balance checks, `block.timestamp` comparisons,
   `unchecked` blocks, external calls before state writes).
3. **Tabulate guards per function.** Build the sibling table; investigate gaps.
4. **Trace one full lifecycle** per asset: deposit → accrue → withdraw → cancel/
   expire. Incomplete reverse paths hide in the cancel/expire legs.
5. **Check boundaries with numbers.** Test the exact threshold values (0, 1,
   max, threshold−1, threshold, threshold+1), not just happy-path amounts.
6. **Write the PoC before the report.** A finding without a running PoC is a
   hypothesis. Use Foundry; fork mainnet when the bug depends on live state.

## Foundry PoC discipline

- One test file per finding, named after the bug (`WithdrawFreeze.t.sol`).
- The PoC must show the **abuse or loss**, not just a revert: assert the victim's
  balance/state before and after.
- Keep the PoC minimal: set up only the state the bug needs. Triage teams run
  your PoC; a 400-line setup with unrelated fixtures gets skimmed or rejected.
- Run the protocol's own test suite too — your PoC passing while their suite
  stays green proves the bug is untested territory, which strengthens the report.
- Fork tests: pin the fork block number in the PoC so it stays reproducible.

## The 7-Question Gate (run BEFORE writing any report)

1. Is the vulnerable code **in scope** and **deployed** as read?
2. Can an **unprivileged** attacker trigger it (no admin keys, no special role)?
3. Is the impact **concrete** — funds lost/frozen, state corrupted — not "could
   theoretically"?
4. Have I **proven** it with a PoC that a stranger can run?
5. Is it a **duplicate** of a public disclosure, prior submission, or known issue?
6. Does the exploit need **unrealistic preconditions** (e.g. the market must be
   in a state that cannot occur)?
7. Is the **severity** I claim matched to the demonstrated impact, not the
   imagined maximum?

Any "no" on 1–6 kills or downgrades the finding. Question 7 sets the tier.
Weak findings submitted anyway burn your reputation and your submission slots.

## Report rules

- PoC is mandatory at every severity on most platforms — prove, don't theorize.
- Quantify: how much value, whose, how fast, repeatable or one-shot.
- Suggest the smallest fix that closes the hole, with a regression test idea.
- Never submit without a final human confirmation pass over the full package
  (PoC + duplicate check + impact + severity).
- Never hunt outside published scope; never test with real user funds.
