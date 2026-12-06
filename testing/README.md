# How this planner was tested

Two riders with the same goal and the same ride, the way the judges will test it. Both opened with "I want to get back to riding 100 km in the new year", and both were aiming at the same local 100 km ride on Saturday 27 March 2027.

- **Rider A** (`A-halfway-lots-of-time.md`) rides indoors three times a week, rode 55 km outside two weeks ago, and is free all day on Saturdays.
- **Rider B** (`B-zero-almost-no-time.md`) hasn't been on a bike since the twins were born in 2022, and has 40 minutes on Wednesdays and two hours on Sundays.

A is told the date is realistic and starts at 50–60 km. B is told it doesn't fit the time they have, starts at 15–25 km, and gets three ways forward.

**Setup.** Run on Sunday 6 December 2026 at commit `4f6aef1`. The planner was Claude Sonnet 5.5 in headless Claude Code with no tools, given the nine project files, the project instruction from the main README, and today's date. The rider was a second Sonnet 5.5 session playing a card in `riders/`, told to answer only what it was asked. This stands in for a claude.ai project; it is not the browser. The transcripts are unedited.

**Since then.** Commit `476355c` added three lines to `rules.md`: distances in miles when the rider uses miles; riding advice that waits on a doctor's check; and not saying how long someone's break was unless they said it. The last one comes from B's plan, which says "after three years" when B only said 2022. These two riders were not re-run after it.
