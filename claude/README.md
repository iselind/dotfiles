# Claude configuration

## How to install Claude Code

Claude Code is installed separately. The dotfiles repo only manages the
config files — not the binary itself.

### Install Claude Code

```bash
curl -fsSL https://claude.ai/install.sh | bash
```

### Verify

```bash
claude --version
```

## The rules, skills and plugins that steer how Claude works for me. `setup.sh`
symlinks them into `~/.claude/`, so they are version-controlled and follow me
between machines. Skills have their own guide: [skills/README.md](skills/README.md).

## The way of working

The problem this answers: I focus too much on the how and too little on the
why and the what, which derails Claude and keeps me attached to it while it
works. The aim is to work at a higher level and stay in the loop at one point
only: confirming that Claude has understood the task.

The full description is the doc "Ways of Working with AI" in my Claude Docs. The
short form:

1. **Start.** A ticket gets its own worktrees under
   `~/code/worktrees/<Jira ticket>/<repo>/`, and Claude starts in the worktree of the repository it works on.
2. **Understand.** Claude reads the ticket, the epic, the repos and their open
   PRs. It separates the why, the what and the how, turns the how into
   conventions, marks assumptions as assumptions, and writes the why, what, done-when and
   fence into the ticket.
3. **Confirm.** Nothing is built until I confirm the understanding. This is the
   one gate.
4. **Iterate.** Each branch closes part of the gap between today and the goal,
   and stops at a PR boundary. When the gap is empty, the task is done.
5. **Consolidate.** Corrections and clarifications from the work are promoted
   into the repo's docs before the PR is created, and the transcripts that
   taught them are deleted.
6. **Open the PR.** As a draft, without asking where opening it cannot deploy
   unapproved.

Four stances run through all of it:

- The ticket holds the why, the what and the fence, not a `docs/plans/*.md`
  file. Each branch finds the gap fresh against the ticket.
- A branch never crosses a PR boundary, the point where changes have to be
  deployed before work can continue.
- A change is supported by a test or by authoritative documentation findable
  through the repo's docs, even if that is just a URL.
- Session transcripts are the record of what the work taught. What survives
  goes to the ticket or the repo's docs, and the transcripts are then deleted.

## What supports each step

| Step | In place | Not built yet |
|---|---|---|
| Start | rule: [worktrees_outside_repos](rules/worktrees_outside_repos.md), script `shell/bin/worktree`: `task` starts Claude in the new worktree once the user accepts the offer, `add` only creates it | |
| Understand | skills `task-master`, `shape-ticket`, `refine`, hook `plugins/guards` (blocks `/task-master` in a session that already has history, so it starts after `/clear`) | |
| Confirm | step 3 of `task-master`, rules: [separate_why_what_and_how](rules/separate_why_what_and_how.md), [confirm_understanding_before_work](rules/confirm_understanding_before_work.md) | a hook that enforces the gate, if a rule proves too weak |
| Iterate | `task-master` (finds the gap, scopes the branch, runs the `implement-branch` agent), rules: [branch_never_crosses_the_pr_boundary](rules/branch_never_crosses_the_pr_boundary.md), [intent_lives_in_the_ticket](rules/intent_lives_in_the_ticket.md), [change_support_evidence](rules/change_support_evidence.md) | |
| Consolidate | skills `prepare-pr`, `consolidate-docs` | |
| Open the PR | rules: [work_inside_the_fence](rules/work_inside_the_fence.md), [flag_irreversible_deploys_in_prs](rules/flag_irreversible_deploys_in_prs.md) | a check that `prepare-pr` ran |
| Review | skills `review`, `fix-pr-comments` | |

The split follows one idea. Rules hold stances that are always true, skills hold
procedures that need judgment, and hooks and scripts hold what must happen every
time. Rules are advisory, so a rule alone is a weak guarantee for anything that
must not be skipped. A plugin bundling the parts comes later, once they stop
changing.

## Phase agents

Phases of the work are moving into agents in `agents/` that run as subagents of
one orchestrating session, which is the only one I talk to. An agent cannot ask
while it runs. The task's fence is its delegation boundary: inside it the agent
decides and notes the decision, and outside it, or on anything not covered
before, it stops and reports. The agent's definition points at the skill that
holds the procedure, so the procedure stays in one place and the skill still
works when run directly.

Every phase agent ends with the same report:

```
Status: done | stopped
Reached: how far it got
Needs from the user: each item with its kind (clarification or choice outside
  the fence), the question, the options, and what it blocks
Decided inside the fence: the decisions it made
Discrepancies: expected against found, and how it was resolved
Changed: the files and commits
```

The orchestrating session puts what I decide into the next phase. Where this is
heading, and what is still unverified, is in the doc's "Phase agents" section.
`task-master` runs `agents/implement-branch.md` once the user has confirmed a
branch's scope. Before a PR is created the `prepare-pr` skill runs
`agents/consolidate-docs.md`, then the `review` skill.
It reads the transcripts in `~/.claude/projects/<this directory>/` that are newer
than where the branch left the default branch (all of them on the default
branch, the active session's too), promotes what deserves it into the repo's
docs, and `prepare-pr` then deletes those transcripts, the active session's
included.

## Where a change goes

| It is | It goes in |
|---|---|
| A stance that holds in every task | `rules/` |
| A procedure with judgment, tied to one recurring task | a skill (see [skills/README.md](skills/README.md)) |
| Something that must happen every time, or can be checked mechanically | a hook or a script |
| Knowledge about one repo | that repo's docs |
| A worry not yet a rule, skill or plan | [concerns.md](concerns.md) |

A correction from me means the repo's docs did not guide toward the right
choice. Fix the docs first. Add a rule here only when the pattern cannot live in
any one repo (see [rules/document_patterns_globally_and_locally.md](rules/document_patterns_globally_and_locally.md)).

## Editing the plugins

A session that has a plugin loaded cannot edit that plugin's own files: auto
mode's classifier gives no verdict on those edits, so they are skipped, from the
main session and from a subagent alike. The `claude` function in `shell/bashrc`
loads every directory in `plugins/` with `--plugin-dir`. To change a plugin, start
a session with `command claude`, which skips that function, and start a normal
`claude` session again afterwards. That is the observed behaviour (2026-11-30),
not a documented one.

A session also keeps the hooks it loaded at start. After a plugin's `hooks.json`
changes, restart the CLI; until then the session runs the old hooks, and a hook
script that was deleted shows as `not found` at every event that fires it.

## Layout

```
rules/      always-on stances, one per file, each with a Why and a How to apply
skills/     procedures; see skills/README.md
agents/     phase agents that run without asking and end with a phase report
concerns.md open concerns about how Claude is set up to work
```

## Still open

The open questions of the way of working are kept at the end of the doc, not
repeated here: checking that parallel tickets don't touch the same areas, how
consolidation chooses which doc in which repo receives an entry, whether one
pass over a whole transcript finds what matters, whether the
confirmation gate needs a hook, and whether the ticket can fully replace plan
files.
