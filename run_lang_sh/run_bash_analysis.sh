#!/bin/bash

env_file="$(dirname "$0")/../.env"

# загрузка переменных из .env
load_env() {
  if [[ -f "$env_file" ]]; then
    set -a
    source "$env_file"
    set +a
  fi
}


load_env

# запрос project_key
read -p "Введите project_key проекта: " input_project_key
if [[ -n "$input_project_key" ]]; then
  project_key="$input_project_key"
fi

language="bash"


# запрос пути к исходникам
read -p "Введите путь к исходным файлам проекта для анализа (относительный или абсолютный): " sources_path
if [[ ! -d "$sources_path" ]]; then
  echo "Путь к исходникам не найден: $sources_path"
  exit 1
fi


echo "Используем truststore:"
keytool -list -keystore $HOME/.sonar/ssl/truststore.p12 -storetype PKCS12 -storepass changeit
echo


# запуск SonarQube
sonar-scanner \
  -Dsonar.projectKey="$project_key" \
  -Dsonar.sources="$sources_path" \
  -Dsonar.language="$language" \
  -Dsonar.token="$token" \
  -Dsonar.host.url=http://localhost:9000

