#!/bin/bash
env_file="$(dirname "$0")/../.env"
load_env() {
  if [[ -f "$env_file" ]]; then
    set -a
    source "$env_file"
    set +a
  else
    echo ".env файл не найден"
    exit 1
  fi
}
load_env



read -p "Введите project_key проекта: " input_project_key
if [[ -n "$input_project_key" ]]; then
  project_key="$input_project_key"
fi

read -p "Введите путь к исходным файлам проекта для анализа (относительный или абсолютный): " sources_path
if [[ ! -d "$sources_path" ]]; then
  echo "Путь к исходникам не найден: $sources_path"
  exit 1
fi


sonar-scanner \
  -Dsonar.projectKey="$project_key" \
  -Dsonar.sources="$sources_path" \
  -Dsonar.token="$token" \
  -Dsonar.host.url=http://localhost:9000

