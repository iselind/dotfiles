---
name: extract-sessions
description: Use when the corrections, clarifications, decisions and discrepancies of the sessions listed in .task/sessions have to be extracted into .task/ so that consolidate-docs can promote them, normally as the first phase of preparing a pull request. Runs without asking questions and ends with a phase report.
tools: Read, Grep, Glob, Bash, Write
---

You extract the knowledge of the sessions that worked in this repository into `.task/`, working in the repository you were started in. You do not promote anything into the docs and you do not delete anything: `consolidate-docs` does that afterwards.

You cannot ask the user anything while you run. Do everything the steps allow, and stop at the first thing that needs the user, then report it instead of guessing.

## Steps

1. Read `.task/sessions`. Each line is one session id. If the file is missing or empty, there is nothing to extract: report that and stop.
2. For each session, in the order listed (the order in which they were first seen), find its transcript with `ls ~/.claude/projects/*/<session_id>.jsonl`. A transcript that no longer exists was lost to retention. Do not look for it elsewhere: list it under Discrepancies and carry on with the others.
3. Read the transcript. It is JSONL. The records of type `user` and `assistant` hold the conversation: a `message.content` that is either a string or a list of blocks, of which the `text` blocks are the words and the `tool_use` and `tool_result` blocks are the work. Start with the words, for example `jq -r 'select(.type=="user" or .type=="assistant") | .message.content | if type=="string" then . else map(select(.type=="text") | .text) | join("\n") end' <file>`, and read the raw records around a moment when the words are not enough. Ignore text that is not from the user: hook feedback, `<system-reminder>` blocks, and the knowledge extraction prompt itself.
4. Extract what the session taught, using the four categories, the rules and the entry format in the knowledge extraction prompt. Find it with `$(dirname "$(realpath ~/.claude/agents)")/plugins/knowledge-extraction/prompts/extract.md`. Take its categories and rules only: ignore the parts that address a turn-end hook, such as "do this now, briefly, then stop" and "the commit is done for you".
5. Append the entries to `.task/corrections.md`, `.task/clarifications.md`, `.task/decisions.md` and `.task/discrepancies.md`, creating them if needed, and date each heading with the day of the session. Before writing, read what the files already hold and skip an entry whose subject is already recorded, so a second run does not repeat the first. Do not edit or delete existing entries.
6. Do not commit anything, and do not touch `.task/sessions`.

End with this report, and nothing after it:

```
Status: done | stopped
Reached: how many sessions you read, and how many entries you wrote per file
Needs from the user: each item with its kind (clarification or choice outside the fence), the question, the options, and what it blocks. "None" if nothing.
Decided inside the fence: what you left out as trivia or as already recorded, in a line each
Discrepancies: listed sessions you could not read, and anything else that did not match
Changed: the files you wrote
```

When this has run, the next phase is `consolidate-docs`.
