In docs, keep a paragraph to one topic, and use a list where it covers several items. When a paragraph you are editing has grown to cover several topics, split it in a separate commit that changes no wording. Follow the file's existing line wrapping.

**Why:** User asked "can we perhaps split such long paragraphs?" and then for a rule, after a merge conflict in a documentation paragraph that was one line of about 3,000 characters: two edits to unrelated sentences in it collided. A character limit was not chosen, since hard-wrapping a file that does not wrap today makes noisy diffs.

**How to apply:** Before committing a documentation edit, look at the paragraph it landed in. Split by topic, not by length. A lead-in may be added where a list needs one; report that the other wording is unchanged only after comparing the text before and after.
