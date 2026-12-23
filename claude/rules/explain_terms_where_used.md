In comments, docs, animations and chat messages, define a term, path or borrowed vocabulary where it is used, and say what failure a piece of special-case code prevents.

**Why:** User asked three times in one session what a name meant: "I cannot say I understand the upstream concept in rebase-regenerating-kustomizations.sh", what `<environment>/<manifest_name>/kustomization.yaml` was, and what "Objects the earlier layout embedded for this designation are dropped from it first, if any." meant. A sentence in an animation, "The scope in the overlay decides the file.", also misled: there was no `engineer/` directory in its example. The author had the plan in mind, so each name looked self-explanatory. A reader of the file has only the file.

Later, in chat, about a name the agent had taken from its own notes and about something it had not yet built or checked: "I'm not sure which configmap you refer to as \"values ConfigMap\"."

**How to apply:** Before finishing a header, comment or explanation, check that a reader who has not seen the plan can place every name in it: say which layout a path belongs to, what a borrowed word (such as "upstream") refers to here, and what goes wrong without a special case. Extends [[comments_describe_the_category]]: describe the category, but do not leave a name undefined.

In a chat message, replace a name you coined or borrowed from notes with what it stands for, or define it at first use, and say whether the thing exists or is only proposed.
