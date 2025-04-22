#! /bin/bash
set -xe

# === Шаг 1: Авторизация в Docker-регистре ===
sudo docker login -u ${CI_REGISTRY_USER} -p ${CI_REGISTRY_PASSWORD} ${CI_REGISTRY}

# === Шаг 2: Создание сети Docker ===
sudo docker network create -d bridge sausage_network || true

# === Шаг 3: Удаление старого контейнера ===
sudo docker rm -f sausage-backend || true

# === Шаг 4: Запуск нового контейнера ===
sudo docker run --rm -d --name sausage-backend \
     --env SPRING_DATASOURCE_URL="${SPRING_DATASOURCE_URL}" \
     --env SPRING_DATASOURCE_USERNAME="${SPRING_DATASOURCE_USERNAME}" \
     --env SPRING_DATASOURCE_PASSWORD="${SPRING_DATASOURCE_PASSWORD}" \
     --env SPRING_DATA_MONGODB_URI="${SPRING_DATA_MONGODB_URI}" \
     --network=sausage_network \
     "${CI_REGISTRY_IMAGE}/sausage-backend:${VERSION}"

# === Шаг 5: Обновление дескриптора сервиса ===
sudo cp -rf sausage-store-backend.service /etc/systemd/system/sausage-store-backend.service

# === Шаг 6: Удаление старого JAR-файла (если существует) ===
sudo rm -f /home/jarservice/sausage-store.jar || true

# === Шаг 7: Скачивание нового JAR-файла из Nexus ===
curl -u ${NEXUS_REPO_USER}:${NEXUS_REPO_PASS} \
     -o sausage-store.jar \
     ${NEXUS_REPO_URL}/repository/${NEXUS_REPO_BACKEND_NAME}/com/yandex/practicum/devops/sausage-store/${VERSION}/sausage-store-${VERSION}.jar

# === Шаг 8: Перемещение JAR-файла в целевую директорию ===
sudo cp ./sausage-store.jar /home/jarservice/sausage-store.jar || true

# === Шаг 9: Обновление конфигурации systemd ===
sudo systemctl daemon-reload

# === Шаг 10: Перезапуск сервиса ===
sudo systemctl restart sausage-store-backend