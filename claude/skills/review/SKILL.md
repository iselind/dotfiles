---
name: review
description: >
  Review the current branch, fix the findings that need no decision and put
  the rest to the user. Use when the user asks to review a branch, or to work
  through review findings. Also use it before creating a pull request for
  the branch, and before pushing commits to update an open pull request.
user-invocable: true
---

# Review skill

**Keep this in mind throughout, and after any interruption.** The phases are: 1 find,
2 fix, 3 `extract-adr`, 4 hand skipped items to the ticket, 5 conventions audit and retro, 6 round
assessment. If you are unsure which phase you are in, read the conversation and the branch's commits
to find out. Decide inside the branch's purpose and the repository's conventions, and say what you
decided; ask the user only when a finding needs a behaviour rule nobody specified, a choice between
options, or a clarification. The `prepare-pr` skill runs this skill after it has consolidated the docs, before a pull request is created.

Current branch: !`git branch --show-current`

<!-- git log origin/main..HEAD shows commits reachable from HEAD but not from origin/main,
     equivalent to using an explicit merge-base with `..`. git diff origin/main...HEAD
     (three dots) diffs from the merge-base to HEAD, equivalent to the two-dot form with
     an explicit merge-base. Both avoid command substitution which is blocked by the
     permission system. -->
Branch commits (vs main): !`git log origin/main..HEAD --oneline`

Changed files: !`git diff origin/main...HEAD --stat`

The three lines above are computed in the session's working directory. If the work is in a git worktree elsewhere (see `~/.claude/rules/worktrees_outside_repos.md`), they show the main checkout's branch and an empty diff: say so, and run the same git commands in the worktree, with `git -C <worktree>`, before relying on them.

## Your job

Review the branch, find issues, and fix them. Fixes go everywhere: code, comments, tests, documentation, README.md, CLAUDE.md, or CONVENTIONS.md. The skill also maintains a learning loop through conventions: patterns discovered during review may become conventions, and conventions are audited to stay accurate.

Complete the phases below in order.

---

## Phase 1 — Review

**Step 1 — Establish the purpose**

State the branch's purpose, as briefly as it can be said clearly. A clear purpose matters more than a single sentence. Take it from the ticket named in the branch name or the pull request description. If none of these gives a clear purpose, stop and ask the user for it rather than inferring it from the diff: a review without a clear purpose produces findings that are off. If the user already confirmed the purpose earlier in this session, state it and continue; otherwise show the statement to the user, wait for confirmation or a correction, and only then continue. Step 3 tests findings against it.

**Step 2a — Unbiased environmental anchoring**

Spawn an agent in parallel using the Agent tool. The agent has no session context — it reads the diff cold — and it does not use the purpose from Step 1, so you may launch it while you wait for the user to confirm that purpose. Use this prompt:

> You are reviewing a branch. Run `git diff origin/main...HEAD` to read the diff, then read the changed files in full.
>
> **Environmental anchoring:** Review by traversing outward through the codebase graph: start from the branch changes, understand context by examining related patterns/resources, and stop when signal-to-noise drops (typically within 2-3 steps). Do the changes make sense in the context of the codebase? Are they anchored in existing patterns and infrastructure?
>
> **Convention placement:** As you traverse, also verify: Are conventions documented at the appropriate level in the directory hierarchy? A convention buried too deep or too high won't be discoverable when it matters.
>
> Missing documentation is NOT a stop criterion — if something is hard to verify due to missing docs, that's a gap to report. DO stop at hypotheticals — if you're making assumptions about behavior you can't verify even with available information, that's noise.
>
> **Verify with the repository's own tools.** Where a claim can be settled by running something read-only, run it instead of inferring: the linters and test suites the repository documents, template or manifest renderers, schema validators. Do not run anything that changes state, such as a deploy, a push or a write to a live system. In each finding, say whether you verified it this way or only read the code.
>
> Report ONLY issues that need attention — do not comment on code that is working correctly. Return a plain list of findings, with no cap on the count. For each: one-line description, file and approximate location, why it matters, a severity (high / medium / low), and a short theme label (for example "terminology", "cross-repo scope", "convention placement") so related findings can be grouped later.

**Why the agent reads cold.** The agent does not have what this session knows: the user's corrections, the decisions made, the purpose. That is its value. A later reader of the branch, a human reviewer or the automated review on the pull request, lacks the same things, so whatever confuses the agent can confuse them. A finding from it can be wrong, because it did not know something the session does, and the question it raises is still valid: it shows where the branch does not explain itself to someone outside the session. Step 3 treats a wrong finding with that in mind.

**Step 2b — Convention verification**

Load `CONVENTIONS.md` from the repo root and any directory-specific `CONVENTIONS.md` files that apply to the changed code. Read the full diff and all changed files yourself. Verify the changed code against the patterns documented in those files.

Also read the list of deleted files, not only the added and modified ones. For each deleted file, confirm that the branch's stated purpose accounts for the deletion, and that nothing the file carried, such as a resource a running environment uses, is lost with it. A deletion that the purpose does not explain is a finding, even when the diff of the other files looks right.

If no `CONVENTIONS.md` exists, look for `docs/CONVENTIONS.md` and the guides it links to (for ADRs and plans, e.g. `docs/plans-and-adrs.md`). Also read every `CLAUDE.md` and `README.md` in the directories of the changed files and in their parent directories, since a repository often keeps its conventions there instead, and check each against the new behavior: a document that governs a changed directory can contradict the branch without appearing in the diff. List the directories by walking up from each changed file, not by listing subdirectories. Tell the user which files you are using in place of `CONVENTIONS.md`, and use them wherever this skill says `CONVENTIONS.md`.

Classify each finding into the categories in `CONVENTIONS.md` (Bug, Security, Gap, Suggestion, Cleanup, etc.). If you find an issue pattern that is *not* covered by any convention in the repo, flag it as a potential convention: this pattern should potentially become one.

**Review scope:**

When a finding exceeds review scope, stop accumulating review items. Signs:
- It questions a core design decision the branch depends on, not just a consequence
- Resolving it would require changes significant enough to invalidate already-resolved review items
- It is iteration work on the architecture, not a bounded quality issue

A review is for bounded quality findings. Iteration work that reshapes the architecture belongs in the ticket.

Present the finding to the user and ask how to proceed. Typical handling:
- Put the finding in a comment on the ticket, and say afterwards what it says
- Set aside the review items that depend on it, and say so in the report
- Continue with independent items that do not depend on the scope-exceeding issue

**Step 3 — Record the findings**

Wait for the Step 2a agent to complete. Combine its findings with your Step 2b findings — deduplicate where they overlap, and classify each into the categories in `CONVENTIONS.md`.

**Settled-decision check.** Before recording a finding, check it against decisions already made: the repo's ADRs, OPEN documents and plans, and any decision the user has made in this session. A finding that restates a settled decision is dropped, or rewritten as a confirmation that the decision holds. Do not record it as an open item. The 3a agent has no session context by design, so this check belongs to the orchestrator.

**Purpose check.** Check each finding against the purpose from Step 1. A finding that argues for something the purpose rules out, such as an opt-out for a check whose point is to fail early, is dropped, or rewritten as a confirmation that the purpose holds. A finding that asks whether the branch achieves its purpose stays.

**Unspecified-behavior check.** A finding whose fix would pin down, test or document a behavior rule that no ticket, plan, document or user statement specified is a decision for the user, not a mechanical fix, even when the fix itself is small. Typical cases are what happens on update, removal, collision or deletion, and what the code does with data it did not create. The rule may be one the author chose silently while implementing. Record such a finding as a question about the rule, put the behavior before the branch next to it (look at the base branch, not at memory), and write no test or prose for the rule until the user has settled it.

**Verify before recording.** Re-read the cited location and confirm the claim against the file. Also re-read at the source each premise the finding rests on, including the terms it uses to describe the code, such as "reusable", "cluster-scoped" or "required": a finding can quote the right line and still describe it wrongly. Then check that the consequence the finding draws follows from what the file shows: a quote can be accurate while the conclusion built on it is not, as when a finding says a document is tied to one provider but the document names only provider-neutral values. A finding whose own claim does not hold is dropped and noted in the report, not recorded. A claim that the reviewed documents make and that does not hold, such as a constraint, a reason or a statement of fact, is itself a finding: record it and name the claim that fails. When two statements contradict each other, establish which one fails and why, and record that statement, not the contradiction.

**A dropped finding still asks a question.** A finding dropped as settled, ruled out by the purpose, or wrong on verification is wrong about the branch, but the question it raised may remain. Ask what, in the branch's comments, names, documents or commit messages, would have let a reader without this session see why the finding does not hold. Where nothing says so, record that as a mechanical item for Phase 2 and fix the text, not only the finding (see `~/.claude/rules/fix_the_trigger.md`). Where the branch already says it, name where in the report.

**Use the repository's terms.** Name things in a finding with the words the repository's documents give them. Before using a word that has an established sense there, such as "placeholder", "fallback" or "condition", check how the documents use it, and do not apply it to something else. If a finding needs a distinction the documents do not draw, say so in the finding and propose the word, instead of borrowing one that means something different.

**Group, do not cap.** Do not drop findings to keep the list short. Cluster the verified findings into groups:
- Each group is a theme, with one item per group and one sub-bullet per finding.
- Rank groups by impact (Pareto): the few groups that remove most of the risk come first. Lower-ranked groups stay on the list and are deferred, not dropped.
- A group is well-sized when its resolution is one decision: it can be stated in one sentence and needs one question to the user. If a group needs two independent decisions, split it.
- What a group's entry says depends on whether it needs a decision. An entry never contains a "Decision:" line, options, or a recommended fix: those belong to Phase 2, after the user has engaged with the problem.
  - A mechanical group needs no decision. Its entry states the problem and stops: no stand-in sentence such as "No decision needed".
  - A group that needs the user to decide states the question and the behavior before the branch. A fix that pins down a behavior rule nobody specified is never mechanical (see the unspecified-behavior check above), so it is this kind.
- Items that change the same concept belong in one group. Items that only share a file do not.
- Soft limit: about five sub-bullets is a prompt to check the decision test above, not a rule. A group with more sub-bullets that all serve one decision stays whole.

List the groups for the user, numbered, with a lettered sub-bullet for each finding.

If no new issues were found, run a secondary pass: explicitly identify the top 3 worst findings you can locate (even if minor — test gaps, brittleness, usability concerns, design inflexibilities). Present them ranked by severity with context about why they're not blocking. This gives the user visibility into what's present even in a clean review, and demonstrates the review actually looked critically. If there are existing open items, skip to Phase 2. If there are no open items at all, skip to Phase 3.

Tell the user which items were found (N–M), then go on to Phase 2.

---

## Phase 2 — Work through open issues

**Before starting Phase 2, read `CONVENTIONS.md` from the repo root (and any directory-specific ones that apply) — do not skip this step.**

**Work inside the fence** (see `~/.claude/rules/work_inside_the_fence.md`). Treat every item as open until its fix is made and verified. Resolve the items that need no decision from the user without stopping between them, and commit after verification passes, one commit per group or per kind of change. Ask the user about any group that needs a decision (see the unspecified-behavior check in Phase 1): set those aside, and put their questions to the user together, one per group, once the other items are done.

Work through the open items in ascending order. An item is a group: work through its sub-bullets together, and ask one question per group, not one per sub-bullet. If a sub-bullet turns out to need a separate decision while you work through the group, split it into its own item before going on.

**For each item:**

1. State the item number and describe the problem: what is wrong, where it is, and why it matters. For a group, name each sub-bullet briefly. A group that needs the user to decide ends with the one question the decision comes down to, and is set aside for the batch of questions. A mechanical group goes straight to step 3, and nothing says whether a decision is needed: not "No decision needed", and not a rewording of it.

2. Choose the fix. For a group the user decided, start from their answer. Prefer structural fixes over scattered per-instance changes — if a single change point (e.g. a shared function, a global redirect, a convention) can replace many individual changes, choose that first. If there are alternatives and the fence settles the choice, take that one and say why in the commit message; if the fence does not settle it, ask.

For collision or uniqueness bugs (two items competing for the same key, filename, or slot), consider both the disambiguation approach (make the key more specific) and the consolidation approach (merge into a shared container with a separator or composite) before proposing. One is not always better than the other.

3. Fix the issue. Read the relevant files first. Make the minimal, focused change. Apply the guidance in `CONVENTIONS.md` throughout. If the defect is a pattern, such as a wording, a reference, a term or a path, search the whole branch for other instances and fix them in the same edit, so the same defect does not come back as a separate finding in the second pass.

   If the fix changes a rule, such as a criterion, a condition or a requirement, search the whole repository for other statements of it, not only the branch. Files the branch never touched can still state the old rule. Search for what the rule is about, not only its old wording, since each place may word it differently.

   If the fix writes prose that states what code covers or does, such as a scope, an "every" or "all", or a rule, verify each such claim against the code before writing it. When the prose states a rule, check it against every code path that implements it, so its exceptions are in the text from the start.

   If the fix writes a comment or prose that states why code is written a certain way, the reason must come from somewhere other than your own guess. If it is evident from the code or its surroundings, state it. If it is not, look for a record (commit history, a document), then ask the user, who may know it. If nobody knows it, the text states only what the code does, and the missing reason is reported to the user as an open question, so it is not lost and not invented.

   If the fix writes new prose, comments or names, check them against the purpose from Step 1 as well, not only against the finding. A purpose can rule out wording that the surrounding text still uses: a purpose of environment-neutrality, for example, rules out new text that names a provider's mechanism, even when the sentence it replaces did. Existing text outside the fix stays as it is, unless cleaning it up is the purpose.

4. Verify the fix with the tests or checks that apply to the change.

5. Commit in the branch's style (look at recent commits for the pattern) once verification passes. Then go on to the next item.

   Do not add a "what type of feedback surfaced in the PR review?" reflection after each item — you are already running the review skill; the question is circular.

When the open items are done, report how each was resolved, and put the questions for the groups that need a decision.

**After all items — second pass**

Re-read every document edited during Phase 2. Check whether fixes introduced new issues. If found, add them to the list and work through them the same way, repeating the pass after each round until it is clean. An issue that needs a decision goes to the user with the other questions; one that is not worth fixing is reported as skipped, with the reason.

When the pass is clean, say so and go on to Phase 3 (extract-adr).

---

## Phase 3 — Extract architectural decisions

Move directly into `/extract-adr`. Do not ask for permission — this is a natural continuation of the review.

**Important:** Phase 3 runs before Phase 4 deliberately. The review's resolutions and the commit messages of its fixes may contain ADR-worthy material, and extract-adr may add findings that go back through Phase 2.

extract-adr runs its own mandatory retrospective before returning.

---

## Phase 4 — Hand skipped items to the ticket

Before closing the review, note internally:
- How many findings fall into each category: Bug, Security, Gap (heavyweight) vs Suggestion, Cleanup, Overlap, Premature design, Minor, Verification (lightweight).
- For each heavyweight finding, whether its fix was self-contained or disturbed shared infrastructure, a convention, or a load-bearing abstraction.

You will need both in Phase 6.

If open items remain (extract-adr may have added new ones), return to Phase 2 and work through them using the normal review workflow. There is no need to re-run extract-adr afterward.

The conversation ends, and with it the record of any item reported as skipped or postponed. Move each of them to a comment on the ticket, and tell the user where it went and what it says.

---

## Phase 5 — Retrospective and conventions audit

Before running retro review, audit the conventions:

**Conventions audit:**
- Did 3a discover patterns in the codebase (beyond the actual branch changes) that should become conventions?
- Were there cases in 3b where you verified against a convention that works well? Note that — it's working.
- Were there cases in Phase 2 fixes where the pattern wasn't yet documented in conventions? Those are candidates for adding, but only if the convention would have prevented a finding in this review and is a rule about this repository's documents. Do not derive one from a single instance, or from the user's own skills or memory.
- Did any convention fail you — did you verify against it, but the code still had problems? That convention may need refinement.
- Are conventions at the right level in the directory hierarchy, or should any be moved?

Update `CONVENTIONS.md` (and any directory-specific ones) based on what you learned. Commit those changes before moving to retro.

**Important:** The actual work is fixing code, comments, and documentation (which includes CONVENTIONS.md as a documentation artifact). The conventions audit is infrastructure that supports the review process — it identifies patterns worth codifying. Do not let the audit eclipse the primary work of improving the branch.

Then move directly into retro review. Do not ask for permission — this is a natural continuation of the review.

---

## Phase 6 — Round assessment

Using the finding counts noted in Phase 4, assess whether another review round is warranted.

Present the heavyweight findings (Bug, Security, Gap) by number and one-line description. State your preliminary assessment: whether those findings were substantial enough — affecting correctness, requiring an undocumented design decision, or exposing a security issue — to warrant another round, or whether they were isolated and contained. If this is the second or later round and findings were markedly less substantial than the previous round, note that.

The more useful framing is not just "were findings substantial?" but "do these findings suggest there is another meaningful layer to discover — something a fresh context would likely find?" Iterative discovery, structural churn, and fixes that touched many locations are indicators that more may remain. Contained, well-bounded fixes with systematic coverage are indicators that the layer is clean.

A useful test: did any fix disturb shared infrastructure, a convention, or a load-bearing abstraction in a way that could propagate to adjacent code? If yes, that's a ripple-effect signal. If every fix was local and self-contained, that's a clean-convergence signal regardless of severity.

Wait for the user to confirm, correct, or add context.

After the user responds, state the verdict:

- **Warranted:** "Another round is warranted — [one sentence on what drove it]. Use /clear to reset context, run review to start the next round."
- **Not warranted:** "No further rounds needed — [one sentence on why]."
