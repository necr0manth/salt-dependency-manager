# salt-dependency-manager

Materializes a pinned, ordered repository graph and writes Salt `file_roots` and `pillar_roots` for one environment. Root projects pin this formula as a Git submodule. It manages only its own drop-in for each selected Salt side.

## Input

[`pillar.example`](pillar.example) shows the `salt_dependency_manager` mapping. `schema` is `1`, `saltenv` labels the environment, `sides` selects `master`, `minion` or both, and `repository_order` sets precedence. `install_path` is the default checkout directory. `repositories` describes local absolute paths or Git URLs and revisions, with optional `update` and `git_options`. Root paths are relative to each checkout and can be empty. See [the formula](salt_dependency_manager/init.sls) for defaults and allowed Git options.

## Commands

- `git submodule update --init` checks out the project's pinned manager.
- `sudo ./dependencies.sh` installs this repository's roots on the current machine using a sibling `salt-local-bootstrap` checkout.
- `sudo bash ../salt-local-bootstrap/salt-local-bootstrap.sh --prepare-salt-ssh "$PWD"` publishes the controller roots separately from local installation.
- `sudo salt-call --local state.apply salt_dependency_manager saltenv=example_dependencies pillarenv=example_dependencies` runs the manager once the example bootstrap roots are configured.
- `sudo salt-call --local state.apply saltenv=example pillarenv=example` uses the generated roots in a separate Salt process. A repeat manager apply should make no changes.
