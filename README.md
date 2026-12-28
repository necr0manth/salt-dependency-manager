# salt-dependency-manager

Salt formula for materializing a complete, ordered repository graph and writing
the Salt roots for one environment. The formula is intended to be pinned as a
submodule of a root project and applied in a dedicated bootstrap Salt process.

## Contract

The only input is the compiled `salt_dependency_manager` Pillar mapping:

```yaml
salt_dependency_manager:
  schema: 2
  saltenv: example
  sides: [minion]
  repository_order: [project, salt_lib]
  repositories:
    project:
      source: local
      state_roots: ['.']
      pillar_roots: []
    salt_lib:
      source: git
      url: git@github.com:necr0manth/salt-lib.git
      ref: 547c56d52c756a941d64c22bf98d7d038fcc88ac
      mode: force
      state_roots: ['.']
      pillar_roots: []
```

`schema` must be `2`. `saltenv` names the generated root environment. `sides`
is a non-empty unique list containing `minion`, `master`, or both.
`repository_order` must list every repository ID exactly once and determines
root precedence.

Every repository entry requires an explicit absolute `path` in the compiled
Pillar. Paths are machine-specific and are therefore kept in the ignored
`dependency_pillars/local.sls` override, which is loaded after the tracked
dependency declaration:

```yaml
salt_dependency_manager:
  repositories:
    project:
      path: /root/project
    salt_lib:
      path: /root/salt-lib
      mode: verify
```

A `local` repository requires an existing absolute `path` and is never cloned
or updated.

A `git` repository requires `url`, an absolute `path`, and `mode`:

- `force` checks out the requested `ref` even when the current checkout is
  newer or has diverged, forcing a reset/checkout to the pinned revision.
- `verify` checks that the existing path is a Git repository with the expected
  repository URL and leaves it unchanged. When the path is missing, it clones
  the repository and installs the selected `ref`.

The local override may also override `sides` or other declaration fields. The
tracked dependency pillar never contains machine paths or install paths.
Repositories default to `ref: HEAD`, `state_roots: ['.']`,
`pillar_roots: ['pillar']`, `update: true`, and `git_options: {}`. Root arrays
may be empty. Roots must be relative, must exist after materialization, and may
not escape the repository lexically or through symlinks.

`git_options` accepts only Salt 3008 `git.latest` options: `branch`, `user`,
`password`, `force_clone`, `submodules`, `bare`, `mirror`, `remote`,
`fetch_tags`, `sync_tags`, `depth`, `identity`, `https_user`, `https_pass`,
`refspec_branch`, `refspec_tag`, and `output_encoding`. Manager-owned `name`,
`target`, `rev`, `update_head`, `force_checkout`, `force_fetch`, `force_reset`,
`require`, state requisites, global options, and unknown keys are rejected.

## Ownership and execution

For each selected side the formula owns exactly:

```text
/etc/salt/<side>.d/50-salt-dependency-manager-<saltenv>.conf
```

The file contains only the generated `file_roots` and `pillar_roots`. The
formula does not set `file_client`, add arbitrary roots, manage services, or
restart daemons. For each unselected side it removes only the exact manager
file above. It does not clean up any other configuration.

Bootstrap and normal state execution are separate processes because Salt does
not reload roots written during an already running state compilation:

```console
salt-call --local --retcode-passthrough \
  --file-root salt-dependency-manager \
  --pillar-root dependency_pillars \
  state.apply salt_dependency_manager
salt-call --local --retcode-passthrough state.apply saltenv=example pillarenv=example
```

Applying the dependency state repeatedly is idempotent when repositories and
the generated configuration are already at their declared state.
