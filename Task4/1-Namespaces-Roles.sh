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

# Шаг 4: Создаем пространства имен
echo "[INFO] Создаем пространства имен"
kubectl apply -f ./Namespaces/namespaces.yaml
if ! kubectl get namespaces -l company=prop-development &> /dev/null; then
    echo "[ERROR] Не удалось создать пространства имен"
    exit 1
fi
echo "[OK] Выполнено. Список созданных пространств имен"
kubectl get namespaces -l company=prop-development

# Шаг 5: Добавялем роли
echo "[INFO] Добавляем роли"
find ./Roles -name "*role.yaml" | while read file; do
  echo "Применяю $file..."
  kubectl apply -f "$file"
done
echo "[OK] Выполнено. Роли добавлены"
