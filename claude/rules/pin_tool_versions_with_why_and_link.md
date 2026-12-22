When a tool is pinned to a version to work around an upstream bug, put a comment at every pin that says why it is pinned and links the upstream issue, and treat the pin as a stopgap. Find every use of the tool, not only the one that failed.

**Why:** In CORE-955 the user said, about pinning the Helm CLI in a promotion action that had failed on Helm 4.3.3: "let's pin all use of the helm CLI for now. We need to add a clear comment at each why it's pinned and link to the GitHub issue (#33022)", and earlier: "even if we were to pin now, that could only ever become a short-term fix. At some point we'll want/need to leave for newer versions for some reason." A pin without its reason looks arbitrary and is not removed when the bug is fixed. Pinning only the failing step leaves the other uses on whatever the runner image has, and that moves without notice.

**How to apply:**
- Grep for every place the tool is installed or run (workflows, actions, scripts, Makefile) before pinning, and pin or justify each one.
- Say in the comment which version is pinned, the symptom, and the issue link. Point to where the rule is documented instead of listing the other pins, since a list goes stale (see [[comments_describe_the_category]]).
- Say what a pin is for: a pin that exists only for parity with other pins says so.
- Record the longer-term direction, such as not depending on the tool for that step, as a ticket.
