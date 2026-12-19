# skills

Agent skills from several upstream sources, pinned to commits and patched locally,
then rolled out to each host as a single git repo.

`skills/` is **generated**. Don't edit it by hand, except when you're making a patch (see below).

| Path | What |
|---|---|
| `sources.conf` | Upstream skills: repo, full commit SHA and path (git-config format) |
| `patches/<name>/*.patch` | Local changes, applied in filename order on top of upstream |
| `local/<name>/` | Skills of your own, copied as is |
| `skills/` | Output: upstream + patches + local |

## Add an upstream skill
```sh
git config -f sources.conf skill.<name>.repo https://github.com/owner/repo
git config -f sources.conf skill.<name>.ref  <full-sha>
git config -f sources.conf skill.<name>.path path/to/skill-dir
./sync.sh && git add -A && git commit
```

## Update upstream
```sh
./sync.sh bump <name>     # move to upstream HEAD and rebuild; fails loudly if a patch no longer applies
git diff skills/          # review what changed upstream
```

## Patch an upstream skill
```sh
$EDITOR skills/<name>/SKILL.md
mkdir -p patches/<name>
git diff -- skills/<name> > patches/<name>/0001-what-it-does.patch
./sync.sh                 # check it applies cleanly from scratch
```
Each new patch is relative to the already-patched state, so number patches in order.

## Install on a host
```sh
git clone git@github.com:gerbenvds/skills.git ~/src/skills
~/src/skills/install.sh                                   # symlinks into ~/.claude/skills
~/src/skills/install.sh ~/.claude/skills ~/.agents/skills # or several agent dirs
```
To update: `git -C ~/src/skills pull && ~/src/skills/install.sh`. The install script removes stale links and never touches real directories.

## Automation
[`update-upstream.yml`](.github/workflows/update-upstream.yml) runs every Monday, and on demand from the Actions tab:
- It bumps every source to upstream HEAD and opens or updates **one PR** (`bot/update-upstream`) with compare links. Review the diff and merge it yourself. Upstream prompt changes never land without review.
- If a bump breaks a patch, that source stays at its old pin and the run opens or updates **an issue** with the error.
