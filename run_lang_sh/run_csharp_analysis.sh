#!/bin/bash
env_file="$(dirname "$0")/../.env"

# выгрузка токена из .env
load_env() {
  if [[ -f "$env_file" ]]; then
    set -a
    source "$env_file"
    set +a
  fi
}

# загрузка переменных из .env
load_env

echo "Token loaded: $token"
if [[ -z "$token" ]]; then
  echo "Ошибка: переменная token не загружена. Проверьте файл .env"
  exit 1
fi

# запрос project_key
read -p "Введите project_key проекта: " input_project_key
if [[ -n "$input_project_key" ]]; then
  project_key="$input_project_key"
  save_env_var "project_key" "$project_key"
fi

# запрос пути к бинарникам
read -p "Введите путь к скомпилированным сборкам проекта для анализа (например, bin/Debug/netX): " binaries_path
if [[ ! -d "$binaries_path" ]]; then
  echo "Путь к сборкам не найден: $binaries_path"
  exit 1
fi

# запрос пути к исходникам
read -p "Введите путь к исходным файлам проекта для анализа (относительный или абсолютный): " sources_path
if [[ ! -d "$sources_path" ]]; then
  echo "Путь к исходникам не найден: $sources_path"
  exit 1
fi

# запуск sonar-scanner для C#
sonar-scanner \
  -Dsonar.projectKey="$project_key" \
  -Dsonar.sources="$sources_path" \
  -Dsonar.cs.opencover.reportsPaths="$binaries_path/coverage.opencover.xml" \
  -Dsonar.dotnet.excludeTestProjects=true \
  -Dsonar.host.url=http://localhost:9000 \
  -Dsonar.login="$token"

