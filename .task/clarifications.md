
## 2026-11-12 — Stop hook output: "error" label and full prompt in the UI are unwanted
The user reported two concerns with the knowledge-extraction Stop hook: "the hook having executed and found stuff in .task/ would show up as a stop hook error. Calling it an error seem strange to me" and "the prompt produced on that 'error' is displayed in full in the CLI UI, which kind of obscures the UI's 'useful' output forcing me to scroll to see it."
Preference: hook output should not flood the CLI UI; the extraction prompt (currently sent whole as `reason` in `scripts/extract-on-stop.sh`) should be short or hidden. Claude Code labels any Stop block "Stop hook error", which the hook cannot change. A short `reason` pointing at `prompts/extract.md` was proposed; not yet decided or implemented.

## 2026-11-27 — Aim is to move toward the "Ways of Working with AI" doc; task-master is not on main
User: "let's move closer to the way of working described in the artifact 'Ways of Working with AI'. I've already added the definition of a PR boundary to the rules. the task-master skill mentioned is not on main today, it was on main a while back though". The doc (a Claude Docs artifact) is the target description; the PR-boundary rule is already done, and `task-master` has to be recovered from history, not read from main.

## 2026-11-27 — Worktree location does not matter, but it must show the Jira ticket
User: "I cannot say I care much in particular where exactly the worktrees end up, but it would be great if it was somehow clear which Jira ticket they belong to." Also on the glossary: "I agree that 'round' should be consistently called 'branch' instead as that's far more accurate."

## 2026-11-27 — Settle inconsistencies first; a concern comes before the rules work
User, after the layout and wording were fixed: "before we work on the rules and onward, I have a concern we should cover first". The concern itself has not been stated yet.

## 2026-11-27 — The ticket is the contract: why, what and fence live there; refine cannot be assumed to have run
User: "The concern is the intersection between separating the why, what, and how and where those are stored compared to the refine and task-master skills. What we want, I think, is the ticket reshaped - unless already in that shape - to make the why, what, and the fence clear so the ticket can be revisited to continue work by finding the new gap and how much of it we can do before we hit a PR boundary." And: "`refine` is something I use to improve tickets that are yet to be worked on ... If that were to get the ticket into the desired shape with regard to the what, why, and the fence as well, then that would be wonderful. We cannot assume that `refine` has touched a ticket before we start working on it though."

## 2026-11-27 — Work-start skill next, and the skills README is to be rewritten
User: "go straight to the work-start skill. We should also rewrite claude/skills/README.md as that's also a work in progress". The direction of the README rewrite has not been given yet.

## 2026-11-27 — What the README should do: steer skill writing and the way of working
User: "I'm not at all sure, a mix of A and B I guess. What I need from that readme is something steering the direction of how skills are written and the way of working. Perhaps that's something more appropriate for claude/README.md".

## 2026-11-27 — User now lets Claude work autonomously inside the fence; wants phase agents that report back
User: "I've recently started to ask Claude to not honor the 'keep me in the loop with one concern at a time' approach and let go of that control while still allowing Claude to ask for clarifications and have me make the choices when going outside the fence or what has previously been covered." And: "It would be great to have more of the skills in an agent shape as in they cannot ask while in the process. If something comes up that needs a choice or clarification, then the agent could report back how far it got and what they need from me. Then the process continue. That way I'm thinking different 'phases' of the work get to operate on a clean context." Also on the plugin: "Adjusting the knowledge-extraction plugin to work on SessionStop instead and perhaps create a prepare-pr thing that could do the SessionStop work as well prior to the consolidate-docs skill going to work". And: "somehow some form of foundation should take shape first before too much dreaming happens."

## 2026-11-27 — Subagents, consolidate-docs first, and ideas kept in the artifact
User: "subagents, and yes start with consolidate-docs. It would be great if the ideas and so on from this - and similar future sessions - got kept somewhere. I'm not sure if it's best in markdown files in dotfiles or in the artifact. I think I'm leaning more towards the artifact actually".

## 2026-11-30 — The user has never changed the auto-mode classifier settings
User: "I have no clue how to fiddle with the classifier settings, I don't think I've ever done that before". So a fix that depends on the user changing classifier or permission settings is not a workable default; a command they can run with `!`, or a manual paste, is.

## 2026-11-30 — Leave the branch untouched until the "no verdict" cause is understood
User: "Let's leave the branch's contents untouched until we figure this out. That 'no verdict' message suggest there were no .task/* at the time I'd say". Nothing is to be edited, committed or deleted for now.

## 2026-11-30 — The plugin has not changed since Nov 17
User: "Nothing in the knowledge extraction plugin has changed since Nov 17, so nothing in this session has altered it. Confirm". Confirmed from git: the plugin's last commits are all dated 2026-11-17 and nothing under `claude/plugins` changed in this session.

## 2026-11-30 — The user took the consolidate-docs agent out of claude/agents to test for interference
User: "I've fiddled in ~/code/dotfiles/claude/agents, sort of 'destroying the agent part. Hopefully to see if that part interferes." State seen afterwards: `claude/agents/consolidate-docs.md` deleted (uncommitted) and an untracked `claude/agents/foo.fd` of similar size; `~/.claude/agents` still links to that directory.

## 2026-11-30 — The user sees nothing odd about the plugin directory and suspects "claude" in the path
User pasted `ls -la claude/plugins/knowledge-extraction/` (README.md, .claude-plugin/, hooks/, prompts/, scripts/, tests/, nothing unusual) and said: "I see nothing odd about that directory ... The only thing I can think of is the fact that there is 'claude' in the path. Try editing /home/patrik/code/dotfiles/README.md, adding a word or something".

## 2026-11-30 — Hypothesis from the user: the loaded plugin is why edits to it are not judged
User: "I've deleted foo.fd now. Could the classifier's unwillingness stem from that plugin being loaded in this session? If so, perhaps we can unload the plugin, make the changes and then load it again?" The plugin is loaded by the `claude` function in `shell/bashrc` (lines 98-102), which adds `--plugin-dir` for every directory in `claude/plugins/` with a `.claude-plugin/plugin.json`; `command claude` skips it. The hypothesis fits all observations (only edits to the loaded plugin's own files were skipped; the same skill worked in other repos, which have no plugin source to edit) but is untested.
