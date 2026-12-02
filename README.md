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
  `correct` and `sharpen`.
- [blader/humanizer](https://github.com/blader/humanizer) and
  [pbakaus/impeccable](https://github.com/pbakaus/impeccable).

## Published skills

- [wellkept](skills/wellkept/README.md): turns the mistakes agents keep making in
  a repo into checks that fail the build. Not maintained; it points to `correct`.

## License

MIT
