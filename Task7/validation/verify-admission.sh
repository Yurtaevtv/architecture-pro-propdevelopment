# Проверка статуса всех constraints
kubectl get constraints -o wide

# Проверка всех violations
kubectl get GKHostPath,GKPrivileged,GKReadOnlyFileSystem,GKRequireNonRoot -o yaml