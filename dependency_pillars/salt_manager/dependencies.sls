salt_dependency_manager:
  schema: 1
  saltenv: dependency_manager
  sides: [master, minion]
  install_path: /var/cache/salt-local-bootstrap/dependency_manager
  repository_order: [manager]
  repositories:
    manager:
      source: local
      state_roots: ['.']
      pillar_roots: []
