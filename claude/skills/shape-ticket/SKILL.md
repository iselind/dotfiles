---
name: shape-ticket
description: >
  Use when a Jira ticket's why, what and fence need to be checked or written before work starts or continues on it: whether the ticket says what it is for, what it must deliver, how to tell it is done, what is in scope, what it must have and avoid, and where the authoritative sources are.
argument-hint: "[CORE-NNN]"
user-invocable: true
---

# Shape a ticket

A ticket is ready to work from when it holds its shape: the why, the what, when it is done, the fence and the sources. The ticket is where this lives, so work can stop after any branch and be picked up later by finding the new gap against it. This skill checks a ticket against that shape and fixes what is missing. A ticket that already has the shape is left untouched, and the skill says so.

The shape is about the ticket as it stands, not about the repos at a commit. The gap between the ticket and the repos goes stale and is found again for every branch, so it is not part of the shape.

---

## When to ask

Both this skill and `task-master` ask the user as little as possible. Before asking anything, look in the repos' docs at `origin/main` (README, `CONVENTIONS.md`, ADRs, `docs/`, and the repo's `CLAUDE.md`) for guidance on the question. When they answer it, follow them and name the document in the ticket as a source; when they bear on it without settling it, let them pick the most plausible answer. Only then apply the test.

A question is scope-changing, and so worth asking, when the plausible answers differ in at least one of these:

- which repositories the work changes;
- whether anything running in a cluster, or managed for one by Terraform or GitOps, changes;
- which items "Done when" would list, or the method one of them uses;
- whether something that others may depend on is removed or changed.

If the answers differ in none of them, pick the most plausible, mark it as an assumption in the ticket, and go on. If they differ in one, ask a single question, with the options, once the docs have been checked.

---

## 1. Read the ticket

Use the ticket key from the argument or the conversation. Read the ticket in full, including comments, and the epic if one is attached. Tickets were often written before this shape existed, so the shape may be present under other words, or spread over comments.

Name the repos the ticket concerns from its text and the Jira development info. `git fetch origin` in each, and read them at `origin/main` (`git show origin/main:<path>`), never the working tree.

## 2. Verify

Check each part and give a verdict of present, vague or missing, with the ticket text that backs it. The Why can also be a means (see the checks below).

| Part | Present when |
|---|---|
| Why | States what the work is for, and what would be wrong if it were done in a way that defeats that. |
| What | States the outcome the work must deliver, so it can be told apart from a way of getting there. |
| Done when | States what is observable when the whole task is finished, across all its branches, so the gap can be told to be empty. Each item names how it is checked (a command and its expected output, a test, behaviour in a deployed environment, a documented source). Describes what is observable, not what to do. Where nothing measurable exists, it says so and says who judges. |
| Scope | Bounds the work, so it is clear what is not part of it. |
| Must have | Lists what the result requires, each item checkable. |
| Must avoid | Lists what the result must not do, each item checkable. |
| Good to have | Lists what is welcome but optional, or says there is none. |
| Task-specific conventions | States the shape any valid solution must follow, beyond the repo's own conventions. |
| Sources | Links the reference material the work rests on, such as documentation and repositories to read from. A repository listed here is not one the work changes; step 5 says where it does. |

Four checks cut across the table:

- **Why as a means.** A stated why can itself be a way of serving a higher purpose, such as "so we can migrate X". Ask "what is that for?" of it. If the ticket, its epic or the linked sources answer with something other than the stated why, the Why is a means, and step 3 peels it.
- **How as conventions.** A how in the ticket (a named file, a chosen mechanism, a step list) is one way of meeting the what. Keep it as a convention only if every valid solution must follow it. Otherwise it is an example, and is marked as one.
- **Done when is not Must have.** Must have is what the result requires. Done when is how to tell that all of it is there. Do not invent a measure: when none exists, write "judged by the user" (or whoever decides) and mark it as such.
- **Facts and assumptions.** A statement that is known to be true is a fact. One that is not may be an artificial or unwarranted constraint. Assumptions are marked as assumptions in the ticket.

If every part is present and the Why is not a means, report that and stop. Do not rewrite a ticket that is already in shape.

## 3. Peel the why

Only when the Why is vague, missing or a means. Skip it otherwise. It only reads; nothing is written until step 4.

1. Start from the stated why, or from the what if there is no why.
2. Ask "what is that for?". Answer it from the sources first: the ticket's comments, the epic and its goal, linked documents, ADRs in the repos. Record each rung with its source.
3. When the sources run out, do not ask. Take the most plausible answer, mark the rung as an assumption, and go on. Ask only when the test in "When to ask" says so.
4. Stop at the first of these, and say which one it was:
   - the answer is the user's own call, or outside this ticket's authority (record it as an assumption);
   - the answer is a fact that needs no justification;
   - the answer repeats an earlier rung;
   - five rungs. Five is a guide, not a quota.
5. Classify each rung as a fact (it has a source) or an assumption (it rests on someone's word or on inference), and mark assumptions as assumptions.
6. Check the What against the deepest rung that is inside the ticket's fence. Give each structurally different What that would serve the same why in one line, without evaluating them. If the What looks wrong, too big or too small for the why, say so in the ticket as a finding, and do not change the scope silently. If a deeper why appears than the one the ticket states, keep the stated level, note the deeper one as a finding, and ask only when the test in "When to ask" says so.

What goes into the ticket's Why is the rungs that tell a valid solution from one that defeats the purpose, usually the nearest purpose and the one above it, with assumptions marked. The rest of the chain stays in the session.

## 4. Fix

Draft only the parts that are vague, missing or a means, from the ticket, its comments, the repos and the result of step 3. Do not invent requirements. Where the ticket and repos cannot answer, write the most plausible content and mark it as an assumption. Ask, one question at a time, only when a part cannot be drafted without a guess that the test in "When to ask" calls scope-changing.

Write the result into the description under these headings, and keep any text that already holds a part:

```
## Why
## What
## Done when
## Fence
### Scope
### Must have
### Must avoid
### Good to have
### Conventions
## Sources
```

Write the description change without showing it first, and report afterwards what was written. A comment is posted the same way. The ticket stays editable, so a correction is made there. Jira descriptions and comments are Markdown, not wiki markup. Do not put branch names in the ticket; the GitHub integration links them.

Intent belongs in the ticket and not in a `docs/plans/*.md` file. If a plan file already holds the why, what or fence for this ticket, say so, and offer to move it into the ticket.

## 5. Assess where the work lands

Only when the ticket has no comment whose first line begins "Assessment as of" (the heading may be bold). An existing assessment is a dated snapshot and is left alone, even when it is old.

Post one comment with that heading and the date, saying in short prose:

- which repositories the work is likely to change, as far as the ticket and the repos tell, and which of them are not known yet. A repository the ticket only links as reference material is not one the work changes;
- whether a cluster-affecting change is expected: whether what runs in a cluster, or what Terraform or GitOps manages for one, changes. Say "expected", "probable" or "none expected", with the reason;
- anything that has to be settled first and decides either answer.

Base it on the ticket and the repos at `origin/main`, and say what was not checked. Do not frame it around a branch, and write it as text, not as labels or fields. Post it without showing it first, and say that it was posted.

## 6. Mark the ticket as shaped

When every part of the shape is present, either because it already was or because step 4 fixed it, and nothing is left open, the ticket gets one comment so that later readers, such as the `coordinate` skill, can tell it is shaped without re-reading it:

```
Shaped by <owner> shape-ticket
```

`<owner>` is the display name of the user running the skill (from `atlassianUserInfo`). Nothing else goes in the comment: Jira records who wrote it and when, there is no label, and no commit or repo state is recorded, since the shape is about the ticket and not the repos. Post it without showing it first, and say that it was posted.

Before posting, look for an earlier comment that starts with "Shaped by". If one exists, do not post another, even when the description has changed since: a marker that has gone stale is left alone, and the next time the ticket is shaped is when it matters. A ticket with parts still open gets no marker.

## 7. Stop

Report which parts were present, which were fixed, whether the assessment and the marker were posted, and which are still open, with the open questions. Do not start the gap analysis or any implementation; those are separate steps.
