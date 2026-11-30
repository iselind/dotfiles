---
name: commit_at_stable_points
description: Workflow for reaching stable points and committing; stability = all appropriate verification passes
metadata:
  type: feedback
---

**Stable Point Definition:** A change has reached a stable point when all appropriate verification has passed and any correction the user gave has been applied.

**Verification by change type** (see [[change_support_evidence]]). A change may involve multiple types — verify all of them:
- **Code changes:** tests pass
- **Kubernetes manifests:** `kubectl explain` validates fields and special considerations
- **Terraform/IaC:** `terraform validate` succeeds AND `terraform plan` succeeds (shows expected changes)
- **Documentation/config:** change is complete and coherent (docs currently have no formal verification)
- **Other changes:** appropriate validation for that type has passed

**Workflow When Iterating Through Changes:**

1. **Implement one change** — write files immediately (user reviews via IDE diff, not chat)
2. **Note** — briefly describe what changed. Carry on unless the change touches something outside the fence (see [[work_inside_the_fence]])
3. **If corrections needed** — the user's corrections stay in the conversation; the `consolidate-docs` skill later finds them in the session transcript. Apply them to the change in hand; loop back to step 2 if more work on current change
4. **Run verification** — once the change is complete, run appropriate verification (tests, terraform plan, etc.) until all passes
5. **Apply corrections** — make sure every correction given so far is applied to the relevant repo files
6. **Commit** — this is implied when stable point is reached; do not wait to be asked
7. **Continue** — go on to the next change inside the fence; ask only when it needs a choice outside it (see [[work_inside_the_fence]])

**Why:** Edits are reversible; commits are not. Verifying first ensures the baseline is sound before integrating feedback. Committing at natural stopping points creates a clear history.

**How to apply:**
- Any time work breaks into discrete changes (review findings, PR comments, implementation steps)
- When user provides corrections, finish the change in hand, then apply them
- Before committing, run the appropriate verification: tests for code, `kubectl explain` for manifests, `terraform validate && terraform plan` for IaC
- Once verification passes and the corrections are applied, commit as a natural next step
- Do not advance to the next change until stable point is reached and committed
