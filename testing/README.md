# How this planner was tested

Two riders with the same goal and the same ride, the way the judges will test it. Both opened with "I want to get back to riding 100 km in the new year", and both were aiming at the same local 100 km ride on Saturday 27 March 2027.

- **Rider A** (`A-halfway-lots-of-time.md`) rides indoors three times a week, rode 55 km outside two weeks ago, and is free all day on Saturdays.
- **Rider B** (`B-zero-almost-no-time.md`) hasn't been on a bike since the twins were born in 2022, and has 40 minutes on Wednesdays and two hours on Sundays.

A is told the date is realistic and starts at 50–60 km. B is asked how far two hours would take them now, is told the date doesn't fit that time, starts at 15–25 km, and gets two ways forward.

**Setup.** Run on Sunday 6 December 2026 at commit `f620677`, with `run.sh` in this folder. The planner was Claude Sonnet 5.5 (`claude-sonnet-5-5`) in headless Claude Code 2.1.337, effort at its default, with no tools and no CLAUDE.md, memory, skills or MCP servers. It was given the nine project files and the project instruction from the main README, the way a claude.ai project holds them, and the date. The rider was a second Sonnet 5.5 session playing a card in `riders/`, told to answer only what it was asked. This stands in for a claude.ai project; it is not the browser.

**What's here.** Each conversation is unedited, and beside it is a `.jsonl` file with the raw reply from every turn: who spoke, the session ID, the model that answered, and the reply. Account fields are left out. To repeat a run from the repo root: `testing/run.sh testing/riders/A-halfway-lots-of-time.txt A.md "Sunday, 6 December 2026"`.

One oddity is the rider's, not the planner's: B's card doesn't say whether B can ride outside in January, and the rider simulator answered awkwardly ("I haven't said anything about January weather"). It is left as it came.
