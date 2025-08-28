#!/bin/bash
set -e

echo "Обновление системы..."
sudo apt update && sudo apt upgrade -y


echo
echo "Установка [1/4]. Установка Docker..."
echo
sudo apt install -y apt-transport-https ca-certificates curl software-properties-common gnupg lsb-release
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
$(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt update

sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin

sudo systemctl start docker
sudo systemctl enable docker

echo
docker --version
echo


echo "Установка [2/4]. Установка Docker Compose..."
echo

# Удаляем старый docker-compose, если есть, чтобы не конфликтовал
if command -v docker-compose >/dev/null 2>&1; then
  sudo rm -f $(command -v docker-compose)
fi

# Путь для CLI плагинов Docker
DOCKER_CLI_PLUGINS_DIR=/usr/lib/docker/cli-plugins

sudo mkdir -p $DOCKER_CLI_PLUGINS_DIR

curl -SL https://github.com/docker/compose/releases/latest/download/docker-compose-linux-x86_64 -o $DOCKER_CLI_PLUGINS_DIR/docker-compose

sudo chmod +x $DOCKER_CLI_PLUGINS_DIR/docker-compose


echo
docker compose --version
echo


echo "Установка [3/4]. Установка Apache..."
echo
sudo apt install -y apache2
echo


echo "Включение модулей Apache для SSL и прокси..."
echo
sudo a2enmod ssl
sudo a2enmod proxy
sudo a2enmod proxy_http
echo


echo "Активация сайта sonarqube и перезапуск Apache..."
echo
sudo a2ensite sonarqube.conf
sudo systemctl restart apache2
echo


echo "Установка [4/4]. Установка OpenJDK 17..."
echo
sudo apt install -y openjdk-17-jdk
echo


echo "Установка завершена."
echo

