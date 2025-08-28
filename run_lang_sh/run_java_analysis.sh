#!/bin/bash
env_file="$(dirname "$0")/../.env"

load_env() {
  if [[ -f "$env_file" ]]; then
    set -a
    source "$env_file"
    set +a
  fi
}

load_env



echo "Token loaded: $token"
if [[ -z "$token" ]]; then
  echo "Ошибка: переменная token не загружена. Проверьте файл .env"
  exit 1
fi

read -p "Введите project_key проекта: " input_project_key
if [[ -n "$input_project_key" ]]; then
  project_key="$input_project_key"
  save_env_var "project_key" "$project_key"
fi

read -p "Введите путь к бинарным файлам проекта для анализа (обычно target/classes или build/classes): " binaries_path
if [[ ! -d "$binaries_path" ]]; then
  echo "Путь к бинарным файлам не найден: $binaries_path"
  exit 1
fi

read -p "Введите путь к исходным файлам проекта для анализа (относительный или абсолютный): " sources_path
if [[ ! -d "$sources_path" ]]; then
  echo "Путь к исходникам не найден: $sources_path"
  exit 1
fi

sonar-scanner \
  -Dsonar.projectKey="$project_key" \
  -Dsonar.sources="$sources_path" \
  -Dsonar.java.binaries="$binaries_path" \
  -Dsonar.token="$token" \
  -Dsonar.host.url=http://localhost:9000

