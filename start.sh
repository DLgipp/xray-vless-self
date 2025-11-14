#!/bin/bash
set -e

read -p "Email certs: " CERTBOT_EMAIL
read -p "Domain: " CERBOT_DOMAIN
read- p "Кол-во ключей: " COUNT

if ! [[ "$COUNT" =~ ^[0-9]+$ ]]; then
    echo "Ошибка: нужно ввести число"
    exit 1
fi

cat > "$ENV_FILE" <<EOF
CERTBOT_EMAIL=$CERBOT_EMAIL
CERTBOT_DOMAIN=$CERTBOT_DOMAIN
COUNT=$COUNT

bash ./add_user.sh
docker compose build
docker compose run -d
