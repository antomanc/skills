# skills

My agent skills setup: the global skill set I install on every machine, plus the
skills I published.

## The pack

[`pack.toml`](pack.toml) lists the agents and the skills to install globally, by
source, with no version pins. [`bootstrap.sh`](bootstrap.sh) installs each source
at latest, then runs `skills update -g` to refresh everything already tracked.

```sh
git clone https://github.com/antomanc/skills && cd skills
./bootstrap.sh
```

To add or drop a skill, edit the pack and re-run the script. The script never
uninstalls: remove a dropped skill with `npx skills remove <name> -g`. Pin the
CLI only if you need to: `SKILLS_VERSION=1.9.0 ./bootstrap.sh`.

Current sources:

- [mattpocock/skills](https://github.com/mattpocock/skills): grilling, triage,
  issue-driven implementation, TDD, code review.
- [cursor/plugins](https://github.com/cursor/plugins/tree/main/pstack) (pstack):
  `correct`, `reframe` and `sharpen`.
- [blader/humanizer](https://github.com/blader/humanizer) and
  [pbakaus/impeccable](https://github.com/pbakaus/impeccable).

## How I use it

Issues are the unit of work: every change goes through the issue tracker.

| When | Skill |
| --- | --- |
| Once per repo | `/setup-matt-pocock-skills` (issue tracker and labels) |
| A bug report or request arrives | `/triage` turns it into a ready issue |
| I need the right terminology | `/reframe` teaches the terms and rewrites my description |
| The idea is vague | `/sharpen` rewrites the prompt, then `/grill-me` until the plan holds |
| The plan holds | `/to-tickets` splits it into vertical slices |
| Too big for one session | `/wayfinder` keeps a map of decisions as issues |
| A ticket is ready | `/implement #N` (runs `tdd`, commits, runs `code-review`) |
| The context fills up | `/handoff`, then a fresh session, instead of compacting |
| A session went badly | `/retro` |
| The same mistake comes back | `/correct` turns it into a check that fails |
| Public text or UI | `/humanizer`, `/impeccable` |

`diagnosing-bugs`, `research`, `pr`, `wizard`, `domain-modeling` and
`writing-for-agents` fire on their own when the task fits.

## Published skills

- [wellkept](skills/wellkept/README.md): turns the mistakes agents keep making in
  a repo into checks that fail the build. Not maintained; it points to `correct`.

## License

MIT
