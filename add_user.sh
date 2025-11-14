#!/bin/bash
set -e

CONFIG="./xray/config.json"
CLIENTS_FILE="./xray/clients.txt"
LINKS_FILE="./xray/vless_links.txt"
ENV_FILE="./.env"

# Проверяем наличие jq
if ! command -v jq >/dev/null; then
    sudo apt install -y jq
fi

# Проверяем .env
if [ ! -f "$ENV_FILE" ]; then
    echo ".env файл не найден: $ENV_FILE"
    exit 1
fi

# Загружаем переменные CERTBOT_DOMAIN
export $(grep -v '^#' "$ENV_FILE" | xargs)

if [ -z "$CERTBOT_DOMAIN" ]; then
    echo "CERTBOT_DOMAIN не найден в .env"
    exit 1
fi

if ! [[ "$COUNT" =~ ^[0-9]+$ ]]; then
    echo "Ошибка: нужно ввести число"
    exit 1
fi

echo ""
echo "Добавляю $COUNT клиентов..."
echo ""

echo "" >> "$CLIENTS_FILE"
echo "=== Добавление клиентов: $(date '+%Y-%m-%d %H:%M:%S') ===" >> "$CLIENTS_FILE"

echo "" >> "$LINKS_FILE"
echo "=== VLESS ссылки: $(date '+%Y-%m-%d %H:%M:%S') ===" >> "$LINKS_FILE"

for (( i=1; i<=COUNT; i++ ))
do
    UUID=$(uuidgen)
    echo "Клиент $i: $UUID"

    # Добавление клиента в config.json
    jq --arg uuid "$UUID" '
      .inbounds[0].settings.clients += [{"id": $uuid}]
    ' "$CONFIG" > "${CONFIG}.tmp"

    mv "${CONFIG}.tmp" "$CONFIG"

    # Записываем UUID
    echo "Клиент $i — UUID: $UUID" >> "$CLIENTS_FILE"

    # Генерируем VLESS ссылку
    VLESS="vless://$UUID@$CERTBOT_DOMAIN:443?encryption=none&security=tls&type=ws&host=$CERTBOT_DOMAIN&path=/ws&fp=chrome&sni=$CERTBOT_DOMAIN&pbk=none&sid=none#$i"

    # Сохраняем ссылку
    echo "$VLESS" >> "$LINKS_FILE"
done

echo ""
echo "Готово."
echo "UUID сохранены в: $CLIENTS_FILE"
echo "VLESS ссылки сохранены в: $LINKS_FILE"
