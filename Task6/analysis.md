# Отчёт по результатам анализа Kubernetes Audit Log

## Подозрительные события

1. Доступ к секретам:
   - Кто: system:serviceaccount:secure-ops:monitoring
   - Где: namespace=kube-system
   - Почему подозрительно: Service account из неизвестного namespace пытается получить доступ к системным секретам

2. Привилегированные поды:
   - Кто: minikube-user
   - Комментарий: Создан привилегированный под 'privileged-pod' в namespace secure-ops. Это позволяет контейнеру получить доступ к хостовой системе.

3. Использование kubectl exec в чужом поде:
   - Кто: minikube-user
   - Что делал: Выполнял команды в поде 'coredns-*' в namespace kube-system

4. Создание RoleBinding с правами cluster-admin:
   - Кто: minikube-user
   - К чему привело: Назначение роли 'cluster-admin' service account monitoring - полный доступ к кластеру

5. Удаление audit-policy.yaml:
   - Кто: admin
   - Возможные последствия: Попытка отключить аудит для скрытия дальнейших действий