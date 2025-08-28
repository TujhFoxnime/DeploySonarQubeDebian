#!/bin/bash

# Загружаем и экспортируем переменные из .env
if [ -f .env ]; then
  set -o allexport
  source .env
  set +o allexport
else
  echo ".env файл не найден"
  exit 1
fi


PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CERT_DIR="$PROJECT_DIR/cert"
KEY_FILE="$CERT_DIR/sonarqube.key"
CRT_FILE="$CERT_DIR/sonarqube.crt"
TRUSTSTORE_FILE="$CERT_DIR/truststore.p12"
KEYSTORE_FILE="$CERT_DIR/keystore.jks"

rm -f "$CRT_FILE" "$KEY_FILE" "$TRUSTSTORE_FILE" "$KEYSTORE_FILE"

# Генерируем ключ и сертификат
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout "$KEY_FILE" \
  -out "$CRT_FILE" \
  -subj "/CN=localhost/OU=Unit/O=Org/L=City/ST=State/C=RU"
echo "Ключ и сертификат сгенерированы."

sudo cp "$KEY_FILE" /etc/ssl/private/sonarqube.key
sudo cp "$CRT_FILE" /etc/ssl/certs/sonarqube.crt
sudo chmod 600 /etc/ssl/private/sonarqube.key
sudo chmod 644 /etc/ssl/certs/sonarqube.crt


openssl pkcs12 -export -out "$TRUSTSTORE_FILE" -inkey "$KEY_FILE" -in "$CRT_FILE" -password pass:"$TRUSTSTORE_PASS"
mkdir -p ~/.sonar/ssl
cp "$TRUSTSTORE_FILE" ~/.sonar/ssl/
echo "Truststore создан."

# Импортируем truststore в Java keystore с тем же паролем
keytool -importkeystore \
  -destkeystore "$KEYSTORE_FILE" -deststorepass "$TRUSTSTORE_PASS" \
  -srckeystore "$TRUSTSTORE_FILE" -srcstoretype PKCS12 -srcstorepass "$TRUSTSTORE_PASS" \
  -alias 1 -noprompt
echo "Java keystore создан."

# Запускаем SonarQube
docker compose -f ./docker-compose.yml up -d
sleep 5

# Устанавливаем зависимости в контейнере
docker exec -u root sonarqube_test bash -c "apt-get update && apt-get install -y shellcheck cpanminus"
docker exec -u root sonarqube_test bash -c "cpanm Perl::Critic --no-git --no-man-pages --notest"

echo "Перезапуск SonarQube..."
docker restart sonarqube_test
sleep 10

# Проверяем состояние контейнеров
services=$(docker compose -f ./docker-compose.yml config --services)
for service in $services; do
  container_id=$(docker compose -f ./docker-compose.yml ps -q "$service")
  if [ -z "$container_id" ]; then
    echo "Контейнер для сервиса $service не найден!"
    exit 1
  fi
  status=$(docker inspect --format='{{.State.Status}}' "$container_id")
  health_status=$(docker inspect --format='{{if .State.Health}}{{.State.Health.Status}}{{else}}no healthcheck{{end}}' "$container_id")
  echo "Сервис: $service, Статус: $status, Health: $health_status"
  if [ "$status" != "running" ] || [ "$health_status" == "unhealthy" ]; then
    echo "Ошибка: контейнер $service не запущен корректно."
    echo "Для подробностей выполните: docker logs $container_id"
    exit 1
  fi
done

sudo systemctl restart $APACHE_SERVICE
echo "SonarQube запущен на https://localhost"

