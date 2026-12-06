# Explorer Scan Playbook

A step-by-step contract scan you can run end to end with Foundry's `cast`, an
explorer, and two RPC endpoints. Estimated time: 20–45 minutes for a typical
protocol contract set.

## 0. Pin the target

```bash
CHAIN_ID=56
ADDR=0x...            # contract under review
RPC1=https://...      # primary RPC
RPC2=https://...      # independent second RPC
BLOCK=$(cast block-number --rpc-url $RPC1)
```

Write down chain, address, block, explorer URL. Every note below references
this pin.

## 1. Bytecode and verification

```bash
cast code $ADDR --rpc-url $RPC1 | cast keccak   # runtime bytecode hash
cast code $ADDR --rpc-url $RPC2 | cast keccak   # must match
```

- Open the address on the explorer. Record: verified? exact match or similar?
  compiler version, optimization settings.
- Cross-check on Sourcify (`sourcify.dev`) for an independent exact-match.
- If unverified: `cast disassemble` for orientation; mark conclusions
  provisional. Do not report findings from unverified source as fact.

## 2. Proxy resolution

```bash
# EIP-1967 implementation slot
cast storage $ADDR 0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc --rpc-url $RPC1
# EIP-1967 admin slot
cast storage $ADDR 0xb53127684a568b3173ae13b9f8a6016e243e63b6e8ee1178d6a717850b5d6103 --rpc-url $RPC1
# Beacon slot
cast storage $ADDR 0xa3f0ad74e5423aebfd80d3ef4346578335a9a72aeaee59ff6cb3582b35133d50 --rpc-url $RPC1
```

- Non-zero implementation slot → scan the implementation's source; record the
  upgrade authority (admin slot holder, beacon owner, or role-guarded
  `upgradeTo`).
- Pull `Upgraded` events to see upgrade cadence and confirm the current
  implementation is the one you're reading.

## 3. Privileged surface

```bash
# list functions from the verified ABI, then read guards in source
cast call $ADDR "owner()(address)" --rpc-url $RPC1        # if Ownable
cast call $ADDR "paused()(bool)" --rpc-url $RPC1          # if Pausable
```

Build a table: function → guard → holder → holder type (EOA / multisig N-of-M /
timelock with delay / contract). For AccessControl systems, enumerate holders
from events (next step) and confirm with `hasRole` calls.

## 4. Deep event scan

```bash
# chunked log scan with client-side topic filtering (pseudo-flow)
# for each chunk [from, to]:
#   logs = eth_getLogs(address=ADDR, fromBlock=from, toBlock=to)
#   keep only logs where topics[0] == keccak256("RoleGranted(bytes32,address,address)")
#   record chunk ok/failed; retry failures at half size
```

Rules that keep the scan honest:

- Chunk size tuned to the provider (start 50k blocks; halve on errors).
- **Always re-filter `topics[0]` client-side** — some RPCs leak unmatched logs.
- Report coverage: `chunks_ok/chunks_total`, total events, range scanned.
- Fold events in block order (grants minus revokes = current holders), then
  cross-check the folded state against live reads.
- Events to always pull: `RoleGranted`, `RoleRevoked`, `Upgraded`, `Paused`,
  `Unpaused`, `OwnershipTransferred`, plus protocol-specific mint/burn events.

## 5. Dual-source verification

Re-run every report-bound fact on RPC2: bytecode hash, owner, role holders,
balances, event counts. Investigate any disagreement before writing.

## 6. Report

Use the structure in the `explorer-contract-scanning` skill: pin, verification
status, proxy map, privileged table, event summary with coverage, findings
with evidence, and an explicit "not scanned" list.

## Worked micro-example (what good output looks like)

> Target: lending market v10, chain 4663, block 129,941,871.
> Source: exact match on explorer + Sourcify; deployed bytecode hash equals
> compiled hash. Proxy: none (direct deployment).
> Privileged: `setRiskParams` → GOVERNOR role → timelock (7-day delay) →
> multisig 7-of-8. `pause` → PAUSER role → single EOA (never used).
> Event scan: blocks 0–129,941,871, 64,971/64,971 chunks, 43 events:
> 3 minters, 3 burners, 2 `Upgraded` (same implementation), 0 pauses.
> Conclusion: privileged surface is timelock-gated except pause; pause EOA is
> a centralization note, not a finding under this program's scope.

Numbers like chunk coverage and event counts are what make a scan
stranger-verifiable — the standard your reports should meet.
