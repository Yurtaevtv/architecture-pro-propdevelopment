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

# Шаг 4: ВЫполняем пользователям
echo "[INFO] Добавляем пользователей "
find ./Users -name "*user.yaml" | while read file; do
  echo "Применяю $file..."
  kubectl apply -f "$file"
done
echo "[OK] Выполнено. Пользователи добавлены"
kubectl get serviceaccounts -n users -l company=prop-development


