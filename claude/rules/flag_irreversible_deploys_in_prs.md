A pull request whose deploy leaves something that another branch cannot simply undo, such as a Terraform state removal or a one-way setting, says so at the very top of its description, in a GitHub alert so that it catches the eye:

```markdown
> [!CAUTION]
> **Deploying this cannot simply be undone by another branch:** <what stays behind, and what it takes to get back>.
```

**Why:** A pull request can be deployed before it is merged, and whoever approves that deploy has to see what it leaves behind before approving. User said about the statement: "let's make sure it's highlighed so it catches the eye".

**How to apply:**
- When writing a description, go through what the branch deploys, and ask of each change whether deploying another branch afterwards restores the old state.
- Leave the alert out when everything can be restored that way, so that it keeps its meaning.
- When a later commit adds such a change, add the alert before pushing (see [[pr_text_before_push]]).
