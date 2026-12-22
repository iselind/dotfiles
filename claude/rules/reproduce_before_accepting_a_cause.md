Do not present an inferred root cause of a failure as the cause until a controlled comparison has reproduced it: the same input on two versions, or the same step with one variable changed. Say which of the two you have.

**Why:** In CORE-955 a chart promotion to production failed with `invalid reference: missing registry or repository`. The agent inferred a Helm version difference from the error text and an existing comment, and proposed a pin. The user answered: "I cannot accept that is a valid fix. Other repos deploy helm charts just fine without it. I cannot see any reason why core-platform could not." and, about the log: "I think the log is contradictory". Reproducing it settled it: the same chart pushed to the same address with Helm 4.3.2 got past parsing and with 4.3.3 gave the exact error, with no AWS access needed. An explanation that was only read from the code carried no weight against a working counterexample.

**How to apply:**
- Before proposing a fix for a CI or deploy failure, reproduce the failure locally if it can be done without touching live systems, and compare against the case that works.
- Look for a counterexample to your own explanation (a run or repository where it should have failed and did not) and report what the search covered and did not cover.
- When a log appears to contradict itself, find which component prints each line and what each term refers to. Here "repository" meant the ECR repository in one line and the path part of an OCI address in the other.
- When the cause is inferred and no comparison is possible, say it is inferred. See [[change_support_evidence]] for the evidence that supports a change.
