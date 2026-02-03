#!/bin/bash

echo "Проверяю kubectl..."

# Шаг 1: наличие команды
if ! command -v kubectl &> /dev/null; then
    echo "[ERROR] kubectl не найден в PATH"
    echo "Убедитесь, что kubectl установлен и добавлен в переменную окружения PATH"
    exit 1
fi
echo "[OK] kubectl найден: $(command -v kubectl)"

# Шаг 2: версия kubectl
echo "[INFO] Версия kubectl:"
kubectl version


# Шаг 3: подключение к кластеру
echo "[INFO] Проверяю подключение к кластеру..."
if ! kubectl cluster-info &> /dev/null; then
    echo "[ERROR] Не удалось подключиться к кластеру"
    exit 1
fi
echo "[OK] Подключение к кластеру успешно"

# 1. Проверка API
echo "[INFO] Проверка API поддерживает Network Policies?"
kubectl api-resources | grep -i networkpolicies
if [ $? -eq 0 ]; then
  echo "✅ API поддерживает Network Policies"
else
  echo "❌ API НЕ поддерживает"
  exit 1
fi

echo

# 2. Проверка CNI
echo "2. Проверка CNI plugins:"
kubectl get pods -A | grep -E 'cni|calico|cilium|weave|flannel'
if [ $? -eq 0 ]; then
  echo "✅ CNI найден"
else
  echo "❌ CNI не найден"
  exit 1
fi


# Шаг 4: ВЫполняем подключение ролей к пользователям
echo "[INFO] Раздаем поды"
find ./Pods/ -name "*pod.yaml" | while read file; do
  kubectl apply -f "$file"
done
echo "[OK] Выполнено."

# Шаг 4: ВЫполняем подключение ролей к пользователям
echo "[INFO] Раздаем сервисы"
find ./Pods/ -name "*service.yaml" | while read file; do
  kubectl apply -f "$file"
done
echo "[OK] Выполнено."

# Шаг 4: ВЫполняем подключение ролей к пользователям
echo "[INFO] подключаем networkPolicies"
find ./NetworkPolicies/ -name "*-np.yaml" | while read file; do
  kubectl apply -f "$file"
done
echo "[OK] Выполнено."

