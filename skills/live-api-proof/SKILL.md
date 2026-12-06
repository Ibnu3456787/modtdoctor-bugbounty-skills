---
name: live-api-proof
description: Prove a missing control on the sensitive endpoint it should protect during an authorized live API bug bounty hunt, before calling it a finding or dropping it. Use when an observation (missing rate limit, missing auth check, missing validation) needs to become a reportable proof.
---

# Prove a Missing Control on the Sensitive Endpoint

## Start only on an authorized live hunt

- Hunt a live API only when the program explicitly authorizes that testing.
- Read the program scope, reward pool, severity tiers, report channel, and
  duplicate rules before you probe anything.
- Use only your own fresh accounts and your own data for every probe.
- Never probe another user's account, another user's data, or a funded account
  without explicit approval for that cost.
- Stop when the program forbids the test, when the test needs money, or when
  the step is not approved.

## Turn an observation into a bounded proof

- Treat a missing header, a missing `429`, or a quiet read endpoint as an
  **observation**, never as a finding.
- Name the **sensitive endpoint** the missing control should protect: a claim
  endpoint, a reward endpoint, a deposit endpoint, a withdrawal endpoint.
- Run a small bounded series on that sensitive endpoint with your own account
  and the smallest input that can show the abuse.
- Set the bound before you start — a few calls just past the stated limit —
  and stop at the first result that shows the abuse.
- Record the request, response code, response body, time, and account used for
  each attempt in the series.
- Never run an open-ended burst against a sensitive endpoint, and never retry
  a failed attempt to force a result.
- Stop the proof when the bounded series shows the control holds, and record
  that the control holds on that endpoint.

## Classify only after the sensitive test

- Call a missing control a finding only when the bounded series on the
  sensitive endpoint shows real abuse or real loss of control.
- Keep the finding as unproven when the sensitive test is blocked; name the
  exact blocker and the one decision that would unblock it.
- Never close an observation as "not a finding" only because a read endpoint
  returned 200s with no rate-limit header — the read endpoint is not where the
  control matters.
- Never copy another hunter's public report or a taken bug; check public
  announcements for a taken bug before you report.

## Report with the full package or drop it

- Build the full package before reporting: reproduction on the sensitive
  endpoint, clean duplicate check, quantified impact, severity with a CVSS
  score.
- Drop the candidate when any part of the package is missing, and record why
  it dropped in one line.
- Send a report only under the rule set for that program; confirm with a human
  before sending unless direct reporting was explicitly authorized.

## The lesson this skill exists for

A real hunt once produced a correct observation — an endpoint with no rate
limit — and the report was closed unpaid. The reason: the proof demonstrated
the missing limit on a harmless read endpoint, never on the reward-claim
endpoint the limit existed to protect. The observation was right; the proof
was on the wrong surface, so the impact was unproven and the finding died.
Prove abuse where the money is, or don't call it a finding.
