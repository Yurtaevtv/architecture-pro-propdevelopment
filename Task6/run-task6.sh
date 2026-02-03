#!/bin/bash

# Полностью удаляем Minikube
minikube delete #--all --purge

# Создаем директории на хосте для автоматического копирования
mkdir -p ~/.minikube/files/etc/ssl/certs
mkdir -p ~/.minikube/files/var/log/kubernetes/audit

# Копируем политику в директорию для Minikube
cp audit-policy.yaml ~/.minikube/files/etc/ssl/certs/audit-policy.yaml

# Запускаем Minikube с аудитом
minikube start \
  --extra-config=apiserver.audit-policy-file=/etc/ssl/certs/audit-policy.yaml \
  --extra-config=apiserver.audit-log-path=-

echo "====== запускаем сценарий ======"
sh simulate-incident.sh

echo "=== Проверяем логи аудита ==="
kubectl logs kube-apiserver-minikube -n kube-system | grep audit.k8s.io/v1 > audit.log

echo "=====запускаем парсер логов==== "
sh audit-filter.sh