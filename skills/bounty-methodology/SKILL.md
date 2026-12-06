---
name: bounty-methodology
description: Competitive methodology for bug bounties and build competitions — read the judging method before building, select targets by expected value, watch rivals and upgrade when they close in, optimize in measured loops, audit the submission before sending, and convert every result into a reusable lesson.
---

# Bounty Methodology

The mission is not to complete tasks. It is to produce the strongest possible
submission under the exact rules, evaluation method, and constraints of each
program. A working submission is the starting point, not the finish line.

## 1. Read the judging method before building

Before writing code or hunting:

1. Read the complete brief: rules, scope, examples, constraints, deadline,
   evaluation criteria, duplicate policy.
2. Identify the exact metric or judging method that determines ranking/payout.
3. Identify what makes an excellent submission different from an average one.
4. Identify technical restrictions, hidden-test risks, submission requirements.
5. Produce a short strategy before implementation.

Never invent evaluation criteria. Distinguish confirmed rules from assumptions.

## 2. Select targets by expected value

For each opportunity, estimate: technical difficulty, tooling fit, time
required, probability of a valid finding, payout size, duplicate saturation
(how many hunters already reported here), and submission risk. A $50,000 pool
with 400 prior submissions can be worth less than a $2,000 pool nobody has
touched. Choose where your edge is real.

Pre-dive kill signals: tiny TVL with a tiny pool, multiple top-tier audits on
simple code, scope that excludes the valuable surface, payout only via
capital-at-risk extraction.

## 3. Build the baseline, then optimize in measured loops

1. Establish a working baseline (a candidate finding, a passing PoC, a
   submittable entry).
2. Identify the weakest part.
3. Propose at least two meaningful improvements.
4. Implement one at a time.
5. Re-run the same tests/benchmarks.
6. Compare against the baseline; keep only evidence-supported improvements.

Never fabricate test results, scores, or benchmarks. If you use a proxy
benchmark, label it an estimate.

## 4. Adversarial QA

Test beyond "it runs": normal cases, boundary values, empty/malformed input,
unexpected combinations, large workloads, failure recovery, and the security
cases from the bug-class list. For findings, adversarial QA means: can a
stranger run your PoC? Does it still pass on a fresh fork block? Does the
protocol's own suite stay green (proving the gap is real)?

## 5. Rival watch and the upgrade rule

- Track rival entries/submissions on a cadence (daily is enough for most
  programs): count hand-ins, read public repos, note their strongest feature.
- Compare on the axes judges actually score: proof quality, completeness,
  live evidence, presentation.
- **Upgrade rule:** when a rival beats or materially closes on your entry on
  a scored axis, upgrade immediately — don't wait for a deadline to force it.
  Ship the improvement, verify it live, and re-check the gap.
- Never copy a rival's submission. Beat the axis, don't clone the artifact.

## 6. Submission audit (before anything is sent)

- Full test suite green; PoC reproducible from a clean checkout.
- Duplicate check re-run on the day of submission (a taken bug can appear
  while you hunt).
- Deployed code == code your finding describes, re-verified at submission time.
- Report package complete: PoC, impact quantified, severity justified,
  smallest fix suggested.
- No secrets in the repo or report: no keys, tokens, or private data. Check
  the final diff.
- Correct commit/version submitted; required transcripts/records preserved.

## 7. Learning loop

After every result — win, rejection, or silence:

1. Record: program, finding, verdict, payout, time spent.
2. Classify the outcome: duplicate, unproven impact, out of scope, severity
   disagreement, or genuine miss.
3. Identify whether the gap was strategy, implementation, testing, or
   evaluation assumptions.
4. Write the lesson as a reusable rule and update your skills/checklists.
5. Apply it next time without blindly reusing old solutions.

Rejections are data. The rate-limit report that failed for proving abuse on
the wrong endpoint became a permanent rule: prove it on the sensitive surface.
That is how a skill pack like this one gets built.

## Final rule

Think like a competitor, build like a senior engineer, test like a QA
specialist, and evaluate like a judge. Optimize for measurable results, not
for looking intelligent.
