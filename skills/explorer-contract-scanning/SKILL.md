---
name: explorer-contract-scanning
description: Scan a deployed smart contract from a block explorer — verify deployed bytecode matches the source you read, resolve proxies and implementations, enumerate role holders and privileged functions, and run deep eth_getLogs event scans with chunking and client-side topic filtering. Use before trusting any contract claim or writing any on-chain finding.
---

# Explorer Contract Scanning

The most expensive mistake in on-chain hunting is analyzing the wrong code:
the repo version, an old implementation, or a lookalike contract. This skill is
the discipline that prevents it.

## Step 0 — Pin the target

Record, before anything else: chain ID, contract address, block number you are
reading at, and the explorer URL. Every fact in your notes carries that pin.
Addresses get redeployed and proxies get upgraded; an unpinned note is useless
a week later.

## Step 1 — Verify the deployed code is the code you read

1. Get the runtime bytecode: `cast code <address> --rpc-url <rpc>`.
2. Get the verified source from the explorer (Etherscan-family, Blockscout) or
   Sourcify. Prefer **exact match** verification; treat "similar match" and
   unverified source as untrusted.
3. Confirm the verified source compiles to the deployed bytecode (the explorer
   does this for exact matches; for safety, compare the bytecode hash).
4. If source is unverified: decompile/disassemble for orientation only, and
   mark every conclusion "unverified source" — never present it as fact.
5. If the repo and the deployment disagree, **the deployment wins**. Note the
   diff; a repo-only bug that isn't deployed is not a finding.

## Step 2 — Resolve the proxy chain

- Check for proxy patterns: EIP-1967 implementation slot
  (`0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc`),
  beacon slot, UUPS `proxiableUUID`, transparent proxy admin slot.
- Read the slots directly: `cast storage <proxy> <slot>`.
- Identify who can upgrade: proxy admin, beacon owner, or an `upgradeTo`
  function guarded by a role. Record the upgrade authority and any timelock.
- Scan the **implementation's** code for logic bugs and the **proxy's** storage
  layout for collision bugs. Verify the implementation source separately.
- Check upgrade history: `Upgraded` events show how often logic changed and
  whether the current implementation is the one your notes describe.

## Step 3 — Enumerate privileged surface

- List every function that moves value or changes state, and its guard
  (`onlyOwner`, role checks, multisig, timelock).
- For role-based systems (e.g. OpenZeppelin AccessControl), enumerate holders:
  scan `RoleGranted`/`RoleRevoked` events over the contract's full history and
  fold them into the current holder set. Also read role admin relationships.
- For each privileged address, classify it: EOA, multisig (note threshold),
  timelock (note delay), or another contract. A single EOA holding mint +
  pause + upgrade is itself a reportable centralization fact in many programs.
- Check whether pause/upgrade levers have ever been used; unused levers are
  latent risk, used levers show operational behavior.

## Step 4 — Deep event scans with eth_getLogs

Event history is where role changes, upgrades, mints, and burns live. Do it
properly:

- **Chunk the range.** Most RPCs cap `eth_getLogs` by block span or result
  count. Split [deployBlock, head] into chunks (e.g. 10k–100k blocks, tuned to
  the provider) and iterate; record chunk count and any chunk that errored.
- **Filter topics client-side.** Some RPCs/proxies leak logs that don't match
  the requested topic filter. Never trust the filter alone: re-check
  `topics[0]` (and indexed args) in your own code before counting an event.
- **Track completeness.** Log `chunks_ok / chunks_total`. A scan that silently
  dropped 3% of chunks can miss the one `RoleGranted` that matters. Retry
  failed chunks at smaller sizes; report coverage honestly ("64,971/64,971
  chunks, 43 events").
- **Fold events into state.** Events are a journal: apply grants/revokes,
  upgrades, pauses in block order to derive current state, then cross-check
  against live `eth_call` reads (`hasRole`, `owner`, `paused`).
- **Mind reorgs at the head.** For recent blocks, re-read after a few
  confirmations before treating an event as final.

## Step 5 — Dual-source verification

Any fact that will appear in a report or a verdict gets checked on **two
independent RPCs** (or RPC + explorer). Balances, role holders, bytecode
hashes, event counts. If the two disagree, stop and find out why — one of them
is stale, filtered, or lying, and your report would inherit the error.

## Step 6 — Write the scan report

Structure that triage teams and teammates can verify in minutes:

1. Target pin (chain, address, block, explorer link).
2. Verification status (exact match / similar / unverified; bytecode hash).
3. Proxy map (proxy → implementation, upgrade authority, timelock).
4. Privileged surface table (function → guard → holder → holder type).
5. Event-scan summary (range, chunk coverage, event counts by type).
6. Findings or "no findings" with the evidence trail for each claim.
7. Coverage statement: what you did **not** scan, stated plainly.

## Red flags that stop the scan

- Bytecode doesn't match any verified source → conclusions are provisional.
- Implementation slot changed mid-scan → re-pin and restart the affected steps.
- RPC returns inconsistent data across providers → resolve before reporting.
- The address is a lookalike (same name/symbol, different address) → verify
  against the project's official channels before proceeding.
