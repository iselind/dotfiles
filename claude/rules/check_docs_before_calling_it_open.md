Before recording a decision or question as "open", look in the repository's docs (README, CONVENTIONS, ADRs, domain guides) for an answer. Record it as open only when the docs do not settle it.

**Why:** In CORE-955 a mirror for `terraform_automation_token` was written down as an open question in `core-services/CLAUDE.md`, although the repository's docs already answered it. The open item sent the user a question they had already settled in writing, and it stayed in the doc as a false statement of what was undecided.

**How to apply:** When about to write "open question", "undecided" or "TBD" in a ticket, plan, doc or message, search the repo docs for the subject first, and say in the note what was searched. If a doc answers it, record the answer and point to the doc. If a doc partly answers it, record what is settled and keep only the remainder open (see [[intent_lives_in_the_ticket]], [[separate_why_what_and_how]]).
