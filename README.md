# ModtDoctor Bug Bounty Skills

A field-tested skill pack for **authorized** Web3 bug bounty hunting, smart-contract
auditing, and on-chain contract scanning — distilled from real hunts, real
rejections, and real payouts by the ModtDoctor Team.

These are agent skills (Markdown `SKILL.md` files) you can drop into Claude Code,
Cursor, or any AI-agent setup that reads skill files — or simply read them as
methodology docs for your own manual workflow.

> **Authorized testing only.** Everything here assumes you are working inside a
> published bug bounty program, an audit engagement, or on your own contracts.
> Read the program scope first, test only what the scope allows, use only your
> own accounts and funds, and never touch other users' assets or data.

## What's inside

| Skill | What it does |
|---|---|
| [`web3-bug-hunting`](skills/web3-bug-hunting/SKILL.md) | The 10 DeFi bug classes that account for most critical findings, grep-first hunting patterns, the "read all sibling functions" rule, Foundry PoC discipline, and the 7-Question Gate that kills weak findings before you waste a submission. |
| [`explorer-contract-scanning`](skills/explorer-contract-scanning/SKILL.md) | How to scan a deployed contract from an explorer: verify the deployed bytecode matches the source you read, resolve proxies, enumerate role holders, and run deep `eth_getLogs` event scans that don't silently drop data. |
| [`live-api-proof`](skills/live-api-proof/SKILL.md) | Turn a "missing control" observation into a bounded, reportable proof on the sensitive endpoint it should protect — the step most hunters skip, and the reason their reports get closed as informational. |
| [`security-audit`](skills/security-audit/SKILL.md) | A defensive, source-first audit workflow: trust-boundary analysis, coverage-led hunting, independent verification, severity calibration, and a findings format that separates confirmed from needs-validation. |
| [`on-chain-safety-rails`](skills/on-chain-safety-rails/SKILL.md) | Always-on rails for any on-chain action: key hygiene, user-funds-only, simulate-before-broadcast, confirm-before-sign, minimal approvals, fail closed. |
| [`verify-crypto-leads`](skills/verify-crypto-leads/SKILL.md) | Evaluate a pasted crypto/NFT lead (mint, claim, airdrop) without acting on it: verify contract, price, market, and payout claims on-chain, then give a plain-language verdict. |
| [`bounty-methodology`](skills/bounty-methodology/SKILL.md) | The competitive layer: read the judging method before building, watch rivals, optimize in measured loops, audit your submission before sending, and turn every result into a reusable lesson. |

Plus playbooks in [`docs/`](docs/):

- [`explorer-scan-playbook.md`](docs/explorer-scan-playbook.md) — step-by-step contract scan you can run end to end.
- [`lessons-from-real-hunts.md`](docs/lessons-from-real-hunts.md) — anonymized worked examples: a withdrawal-freeze PoC that passed, a rate-limit report that failed, and the "deployed ≠ read" embarrassment.
- [`report-template.md`](docs/report-template.md) — the full report package: PoC, duplicate check, quantified impact, severity.

## The quality bar (the one rule that ties it together)

A finding is reportable only when **all four** are true:

1. **Proven on the sensitive surface** — a PoC that demonstrates the abuse on the
   endpoint/function the missing control should protect, not on a harmless read.
2. **Duplicate-checked** — public disclosures, prior submissions, and known-issue
   lists searched before you write.
3. **Deployed code == code you read** — the bytecode on-chain matches the source
   your finding is based on.
4. **Quantified impact + severity** — who loses what, how much, under which
   preconditions, scored honestly.

Miss one and the finding is dropped, not submitted. This bar is why our reports
survive triage.

## Install

### Option A — clone and copy (works everywhere)

```bash
git clone https://github.com/Ibnu3456787/modtdoctor-bugbounty-skills.git
cd modtdoctor-bugbounty-skills
./install.sh            # copies skills/ into ~/.claude/skills
```

`install.sh` accepts a target directory if your agent keeps skills elsewhere:

```bash
./install.sh ~/.config/my-agent/skills
```

### Option B — install a single skill

```bash
cp -r skills/explorer-contract-scanning ~/.claude/skills/
```

### Option C — read-only (no agent)

Just read the `SKILL.md` files and the `docs/` playbooks. They are written to be
usable by a human hunter with Foundry, an explorer, and a terminal.

## Usage examples

- "Audit this lending market contract for withdrawal-freeze bugs" → `web3-bug-hunting` + `explorer-contract-scanning`.
- "Is this free-mint link legit?" → `verify-crypto-leads`.
- "This API has no rate limit on the claim endpoint — is it a finding?" → `live-api-proof`.
- "Review this codebase for security issues" → `security-audit`.
- Any transaction at all → `on-chain-safety-rails` first.

## Requirements

- Foundry (`forge`/`cast`) for PoCs and fork tests.
- A block explorer (Etherscan-family, Blockscout, Sourcify) for source verification.
- Two independent RPC endpoints for any fact you intend to put in a report.

## License

MIT — see [LICENSE](LICENSE). The `web3-bug-hunting` skill builds on bug-class
research from the open-source [Agentic Bug Hunter](https://github.com/awarexone/Agentic-Bug-Hunter)
toolkit (MIT); credit to its authors.

## Contributing

Found a better pattern or a bug class we missed? Open an issue or PR with the
evidence standard above: a claim, a PoC, and a duplicate check.
