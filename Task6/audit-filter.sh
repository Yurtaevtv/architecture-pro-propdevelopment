#!/bin/bash

AUDIT_LOG="audit.log"
OUTPUT_FILE="audit-extract.json"

echo "Начинаем анализ аудит-лога..."

# Создаем JSON массив
echo "[" > "$OUTPUT_FILE"

# 1. Фильтруем доступ к секретам
echo "Анализ доступа к секретам..."
jq -c 'select(.objectRef.resource=="secrets" and .verb=="get")' "$AUDIT_LOG" >> "$OUTPUT_FILE"
echo "," >> "$OUTPUT_FILE"

# 2. Фильтруем привилегированные поды
echo "Анализ привилегированных подов..."
jq -c 'select(.objectRef.resource=="pods" and .verb=="create" and .requestObject.spec.containers[].securityContext.privileged==true)' "$AUDIT_LOG" >> "$OUTPUT_FILE"
echo "," >> "$OUTPUT_FILE"

# 3. Фильтруем exec команды
echo "Анализ exec команд..."
jq -c 'select(.objectRef.subresource=="exec" and .verb=="create")' "$AUDIT_LOG" >> "$OUTPUT_FILE"
echo "," >> "$OUTPUT_FILE"

# 4. Фильтруем изменения RBAC
echo "Анализ изменений RBAC..."
jq -c 'select(.objectRef.resource=="rolebindings" and .verb=="create")' "$AUDIT_LOG" >> "$OUTPUT_FILE"
echo "," >> "$OUTPUT_FILE"

# 5. Фильтруем действия с audit-policy
echo "Анализ действий с audit-policy..."
grep -i 'audit-policy' "$AUDIT_LOG" | jq -c . >> "$OUTPUT_FILE"

# Закрываем JSON массив
sed -i '$ s/,$//' "$OUTPUT_FILE"
echo "]" >> "$OUTPUT_FILE"

echo "Анализ завершен. Результаты сохранены в $OUTPUT_FILE"