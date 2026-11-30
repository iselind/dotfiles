When a web fetch returns only summaries or fragments of a page, say so at once and ask the user for the text. Do not refetch the same URL and do not reconstruct the page from the fragments.

**Why:** User said, after the same URL was fetched repeatedly: "why do you refetch the same URL over and over again? That is very wasteful..." and "you should have said that you couldn't fetch the entire page". Refetching returns the same fragments, and a reconstruction presents guesses as the page's content.

**How to apply:** After one partial fetch, stop fetching that URL, tell the user what came back and what is missing, and ask for a paste of the text.
