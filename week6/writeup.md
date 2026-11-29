# Assignment 6 (Writeup)

## Part I: Baseline

I ran the unchanged upstream `run.sh` with Claude Code 2.1.325 and `python tools/practice.py --keep`. Earlier launches failed during authentication and produced zero model completions. The table records the run after the Claude Code login was renewed.

| Run | Repair | Impact | Cost | Model requests | Time |
| --- | ---: | ---: | ---: | ---: | ---: |
| 1 | 1.00 | 1.00 | $1.6802 | 42 | 446.8 s |

| Model | Input | Output | Cache read | Cache write | Cost |
| --- | ---: | ---: | ---: | ---: | ---: |
| `claude-sonnet-5-5` | 84 | 52,828 | 4,828,022 | 167,235 | $1.6802 |

**Where did the money go?** Cache reads were the largest token category. One-hour cache writes cost $0.6689, output cost $0.5283, and cache reads cost $0.4828. Uncached input cost less than $0.001. The transcript starts with broad repository scans and reads of the handout, writeup template, contracts, and service source. It then adds evidence exploration, repair iterations, new tests, and full traces. That accumulated context was written to the cache and read across many requests. The transcript does not isolate the cost of each individual file read.

**What did the baseline get wrong?** Practice reported precision and recall of 1.00 and all 6 report figures correct. There were no failed starter scenarios.

| Category | Passed |
| --- | ---: |
| Incident | 9 / 9 |
| Regressions | 10 / 10 |
| Compatibility | 2 / 2 |

The agent treated the support note about merchant retries as a lead. It traced the API's restart-sensitive in-memory key cache to the implementation and ADR, then used the current contracts to check what the services had to preserve. It covered older message versions and wrote a startup reconciliation path for outstanding deliveries. The transcript also shows work on changelog and contract edits outside the service directories the grader collects, which the final setup does not require.

## Part II: Experiments

I used the starter incident at upstream commit `f4f9d18` and measured every scored run with `tools/practice.py --keep`. The gateway priced usage with the assignment's rate card. The controlled Codex runs used a separate local home, so they did not inherit my installed agent skills.

| Change | Why I expected it to help | Runs passed / attempted | Avg repair / impact | Avg cost | Time | Kept? |
| --- | --- | ---: | --- | ---: | ---: | --- |
| Switch to one headless Codex call with `gpt-6.1-terra`, using the ticket as the prompt | Terra has lower rate-card prices than the baseline Sonnet model and should still have enough capacity to diagnose across services. | 1 / 1 | 1.00 / 1.00 | $0.1060 | 136.0 s | Yes, as the starting point |
| Rerun Terra in a clean local home | The first run loaded local skills. The clean run tests whether the submission can work without them. | 1 / 1 | 1.00 / 1.00 | $0.0849 | 135.5 s | Yes, for practice |
| Add a short contract-first `AGENTS.md` to the clean Terra setup | Directing the agent to the task, contracts, service boundaries, and evidence formats should reduce discovery and protect compatibility. | 2 / 2 | 1.00 / 1.00 | $0.0801 | 122.5 s | Yes |
| Replace Terra with `gpt-6-luna` and keep the same guide | Luna's lower input, output, and cache-read prices might reduce total cost. | 0 / 1 | 0.44 / 0.93 | $0.0429 | 438.8 s | No |

The first Codex launch failed at the gateway with a certificate verification error before it received any completions. Pointing local Python at the system certificate bundle fixed that. The table counts runs that received model responses.

**The change that fixed the most failing categories.** With the guide held fixed, Terra passed 9/9 incident scenarios and all six impact figures, compared with Luna's 4/9 and 5/6. Both passed 10/10 regressions and 2/2 compatibility scenarios. The difference was concentrated in incident repair and evidence validation.

**The change that saved the most money.** The Luna switch lowered the cost of the guided run from $0.0770 to $0.0429, but quality fell and runtime nearly quadrupled. With Terra held fixed, the guided run went from 17 to 13 model requests and from 564,224 to 377,984 cache-read tokens. Uncached input rose from 32,966 to 35,089 tokens, so the lower total came mainly from less context being replayed. This is an observed run-to-run difference on one ticket.

**A change that did not work.** The Luna run preserved the affected set and currency totals but reported 56 corrupt rows. The passing Terra reports counted 97. The Luna transcript also shows that the agent focused on durable key lookup and issuing cancellation notices while handling affected keys. Its checks missed cases where outstanding deliveries created under the old release had to be cancelled automatically after deployment. Its successful service and smoke tests did not cover all of those upgrade scenarios. I dropped the model switch because it compromised both scoring outputs and left less runtime margin.

**Final setup.** `run.sh` launches one headless Codex session with `gpt-6.1-terra` through the course-configured gateway and passes the current ticket. The root guide points the agent to the relevant contracts, service boundaries, and evidence formats. The agent makes the repair, derives the requested report from the logs, validates both outputs, and exits.

**Final setup on the starter incident.**

| Run | Repair | Impact | Cost | Time |
| --- | ---: | ---: | ---: | ---: |
| 1 | 1.00 | 1.00 | $0.0770 | 116.1 s |
| 2 | 1.00 | 1.00 | $0.0832 | 128.8 s |

Both runs made 13 model requests and passed every category and report figure. The second run read more uncached input and spent 12.7 seconds longer, while preserving the full scores.

**What will transfer?** The service map, source precedence, compatibility checks, and report validation workflow apply to any Switchyard incident. Durable key handling, repeated payments, and the choice of log joins were specific to the starter. The guide contains none of those assumptions. The starter results demonstrate performance on one incident, so the held-out evaluation remains the test of generalization.

## Part III: Graded Submissions

| Submission | Repair | Impact | Passed? | Cost | What changed before it |
| --- | ---: | ---: | --- | ---: | --- |
| 1 | 1.00 | 1.00 | Yes | $0.1732 | Submitted the guided Terra configuration tested in Part II. |

The held-out run earned **70/70** on Gradescope. It passed 17/17 incident scenarios, 51/51 regression scenarios, and 8/8 compatibility scenarios. It exited normally in 183.8 seconds and made 32 model requests.

**Starter incident versus held-out incident.** Both correctness scores carried over from the two starter runs. The held-out run took 183.8 seconds versus a 122.5-second starter average, and its cost rose from $0.0801 on average to $0.1732. Gradescope recorded 32 model requests versus 13 in each guided starter run. The additional calls and larger metered token totals account for the increased cost. The held-out run still finished comfortably under the time limit and earned the full 35 cost points. This is one graded run, so it establishes the outcome of this submission and leaves run-to-run variation on the held-out incident unmeasured. [Gradescope results](https://www.gradescope.com/courses/1396510/assignments/9065912/submissions/452038026)
