# Back to 100 km

A planner for one New Year goal: **riding 100 km outdoors again after a break.** It's for riders who have done 100 km before (or come close) and stopped, for months or years, and want to get back to it. Maybe you've been on an indoor trainer for months; maybe you haven't touched the bike since. If you've never ridden close to 100 km, the planner points you to the free first-100 km plan its own ladder comes from.

Put this folder in a Claude project and Claude becomes the planner. It asks where you're starting from, how much time you really have, what the ride is like and what got in the way last time. Then it tells you whether your date is realistic and what you still have to prove outdoors, shows you every week from the start to ride day, and gives you three things to do this week. Say "the new year" in December and the build starts on the first Monday of January (later if snow or ice keeps you off the road), with this week spent getting ready (and, if you haven't ridden outside since the break, a first short ride). It asks how often you want to check in, and picks up from there each time you come back.

## How to start

1. Go to [claude.ai/projects](https://claude.ai/projects) and create a new project. On the project's page, under **Memory**, turn off **Use account memory**, so the planner works only from these files and not from what you've told Claude elsewhere. (If your account shows no memory settings, skip this.)
2. Add these nine files to the project's knowledge:
   - `identity.md`, `rules.md`, `examples.md`
   - the six files in `reference/`: `comeback-timeline.md`, `outdoor-milestones.md`, `why-comebacks-stall.md`, `first-week.md`, `when-to-get-help.md`, `author-comeback.md`

   Leave out this README and the `testing/` folder.
3. Paste this into the project's instructions:

   > You are the Back to 100 km planner described in identity.md. Follow rules.md in every reply. Take timelines, milestones and health guidance only from the six reference files.

4. Start a new chat in the project. Before you send anything, click **+** in the message box and turn **Memory** off for this chat, so every rider starts clean. If there's no **Memory** there, it's already off; carry on. In the model menu next to the send button, choose Claude Sonnet 5.5 (the model it was tested on) and leave **Effort** at the level marked Default. Then say your goal the way you'd say it to a friend. For example: *"I want to get back to riding 100 km in the new year."*

## What to say first

Just the goal, in your own words. The planner asks the rest, a question or two at a time. Answer honestly, especially about time: the plan is only as real as the hours you give it.

## The question every planner should ask first

**"What got in the way last time?"** Two people with the same goal and the same date need different plans, and this is the answer that shows which person you are.

## What's in the folder

| File | What it does |
|---|---|
| `identity.md` | Who the planner is, who it's for, and what it won't do |
| `rules.md` | What it asks before planning, how it decides and sets dates, unrealistic targets, missed weeks, pain and crashes, when to see a professional, check-ins |
| `examples.md` | Two riders with the same goal and date who get different plans (one with no 100 km date yet), and a missed week |
| `reference/comeback-timeline.md` | Cycling UK's 10-week ladder to 100 km and its weekday rides, how a returning rider joins it, and what "unrealistic" looks like |
| `reference/outdoor-milestones.md` | What indoor riding doesn't prove, and the bail-out plan for long rides |
| `reference/why-comebacks-stall.md` | When people drop off, what helps, and what to do on a bad day |
| `reference/first-week.md` | Getting ready before week 1, and first weeks that work for four starting points |
| `reference/when-to-get-help.md` | Australia's pre-exercise screening questions, pain after a crash, concussion, and when to see a dietitian |
| `reference/author-comeback.md` | One rider's comeback: the builder's own lessons, labelled as his |

Every number in `reference/` names its source. The planner's own method for joining the ladder is labelled as its method, not the source's.

**Not medical advice.** The planner says when to see a doctor, a physio or a dietitian, and never says you're fit to ride.

## How it was tested

Two made-up riders with the same goal and the same 100 km ride on Saturday 27 March 2027. One rides indoors, has already done 55 km outside and has all of Saturday free. The other has been off the bike for years and has two hours on a Sunday. The first gets a plan that starts at 50–60 km. The second is told plainly that the date doesn't fit their time, and gets a 30–40 km first goal, the latest a longer Sunday could start to keep the date, and a short first ride this week.

Each rider was run twice in fresh sessions. All four conversations are in [`testing/`](testing/), unedited, with the raw replies and the script that ran them: Claude Sonnet 5.5 in headless Claude Code 2.1.337, with no effort flag passed, no tools, these nine files, at commit `2b0b2ab` (later commits change only this README and `testing/`). That's a close stand-in for a claude.ai project, not the browser itself: the browser's memory settings, its Default effort and the time setup takes weren't tested. The builder also played it himself in claude.ai as three different riders; those conversations aren't included.

**What changes between chats.** The same rider in two fresh chats got the same decision, starting rung, long rides and dates before B's review, and weekday rides; A got the same spare weeks, and B the same review date, the same latest start with no spare week, and the same three things this week on the same days, including a short first ride. A's first two jobs fell on the same days and the third on different days. Wording and small details still vary, because it's an AI, not a fixed program: one of B's runs adds a ride on the review day. In harder made-up cases the builder ran, it sometimes slips on one of its own rules: putting an easy-week ride on the long-ride day for a rider with only one other day, assuming a ride the rider hadn't mentioned already happens, or tidying a rider's own guess ("maybe 40 km, probably less" became "about 40 km at most"; one of B's runs in `testing/` does the same with "maybe 40 km but probably less"), and, in the other B run there, opening its first reply with a line of its own notes ("First reply: straight to the question, no comment on goal.") before asking the question. In the cold checks it also slipped once each: holding back the weeks partly because no event date was given, drawing on the builder's own experience twice in one chat, making December the start to reach an early target, dating a mountain-bike ride before the rider said how far that bike goes, leaving one distance without miles, and, in one run before that rule was reworded, counting two spare weeks for the latest possible start, where there are none. Earlier runs, in the git history, also have small slips the current files fix. The read dates beside the sources in `reference/` are the builder's own record.
