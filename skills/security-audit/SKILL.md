---
name: security-audit
description: Defensive, source-first security audit workflow for codebases, APIs, services, and smart contracts. Use for security reviews, vulnerability research, and audit reports. Finds vulnerabilities that violate a real trust boundary, with source evidence, safe reproduction, priority, and the smallest effective fix.
---

# Security Audit

Find vulnerabilities that violate a real trust boundary, then give owners the
source evidence, safe reproduction, priority, and smallest effective fix. A
candidate without a concrete affected principal, resource, or security outcome
is not a confirmed finding.

## Operating modes

- **Guidance mode** — security questions, focused reviews, methodology,
  triage of specific findings. Use only the relevant parts; don't run the
  full workflow or create artifacts automatically.
- **Full audit mode** — the user explicitly asks to audit/pen-test a codebase
  or wants a comprehensive review with report artifacts. Run all six phases.

If the request could be either, ask one focused question first.

## Execution safety (both modes)

- Source inspection is read-only.
- Run target-controlled builds/tests/processes only inside an OS-enforced
  sandbox: no external network (isolated loopback only if needed), empty
  environment from an explicit allowlist, read-only target and toolchain,
  writes confined to an assigned scratch directory, explicit CPU/memory/time
  limits.
- Use dummy principals, fixtures, and secrets. Never probe deployed
  endpoints, other users' data, or live control planes from an audit.
- If every sandbox control cannot be enforced, do not execute target code:
  report the missing capability as a needs-validation blocker with a safe
  validation plan.

## Core principles

### Require a boundary and a result
For every candidate, name: the lower-trust principal, the accepted input or
action, the intended control, the crossed boundary, the affected principal or
resource, and the concrete observed result. Do not elevate a missing best
practice, guessed deployment behavior, or self-impact into a finding.

### Use bounded local evidence
Static analysis establishes the source path. Sandboxed local tests resolve
behavior: a minimal harness, an existing unit test, a small fixture. Stop at
the minimum effect that proves the boundary crossing — a wrong return value,
an unauthorized dummy record, a policy difference. Don't extend the check
beyond the minimum result.

### Respect source visibility
Deployment controls, proxy behavior, provider settings, and identity policy
are real controls. If they matter and aren't in the repo, don't assume their
presence or absence — mark the candidate `needs_validation` with the exact
missing fact and a safe way to obtain it.

### Separate priority from certainty
Only `confirmed` records receive severity. `needs_validation` means a
source-grounded hypothesis is blocked by a missing fact — it has no severity.
Calibrate:

- **critical** — unauthenticated code execution, full data-store access, or
  takeover of arbitrary accounts.
- **high** — an explicit security control fully defeated with real
  consequences: auth bypass, cross-tenant read/write, stored script execution
  affecting others, authenticated code execution, unauthenticated remote stop
  of a shared service.
- **medium** — a real boundary violation with limited blast radius or
  uncommon preconditions.
- **low** — disclosure of non-secret internals, or minimal gain for sustained
  effort.
- **informational** — confirmed but minimal impact; a prerequisite inside a
  larger finding.

The high/medium discriminator: does the demonstrated result **fully defeat**
an explicit control for an action with real consequences, or only weaken it?
If you can't state the concrete damage, the severity is lower than it feels.

### Recommend the smallest effective fix
Name the invariant the code must enforce and the narrowest source change that
enforces it at the last trusted decision point, with a regression test. The
audit describes fixes; it does not modify target source.

## Full audit workflow (six phases)

1. **Reconnaissance** — map source, trust boundaries, build paths; build a
   deterministic coverage ledger (units = surface × boundary × attack class).
2. **Coverage-led hunting** — work the ledger in priority order; each hunter
   returns structured candidates, not prose.
3. **Candidate validation** — every candidate gets a fresh, independent
   verifier who re-derives the claim from source.
4. **Structured output** — `findings.json` with `confirmed` /
   `needs_validation` / `rejected` records; validate the schema and the
   coverage claim mechanically.
5. **Independent record verification** — fresh eyes re-check every confirmed
   record's source claims before the report is written.
6. **Target-neutral report** — derive the human report from the records, so
   prose and data can never disagree.

Run profiles change breadth, never the evidence bar: `quick` (one hunter wave,
one critic pass), `standard` (the workflow as written), `deep` (per-subsystem
units, critic waves to a clean pass, separate validation and verification).
A scoped or quick run must present itself as partial coverage.

## Anti-patterns

1. Checklist deviations presented as vulnerabilities.
2. Defense-in-depth advice with no reachable boundary violation.
3. Live or shared-environment testing where bounded local evidence suffices.
4. Guessing provider/proxy/browser/deployment behavior not present in source.
5. Treating intended same-principal authority or self-impact as a finding.
6. Reporting a parser or runtime effect stronger than the observed effect.
7. Prose-only hunter results that can't be deduplicated or verified.
8. Assigning severity to `needs_validation` records.
9. Writing the report before independent verification.
10. Claiming complete coverage from one pass — no one pass is complete.
