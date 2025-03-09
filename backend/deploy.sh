#!/bin/bash
set -xe

# Копируем файл службы на сервер
scp ./backend/sausage-store-backend.service ${DEV_USER}@${DEV_HOST}:/tmp/
ssh ${DEV_USER}@${DEV_HOST} "sudo cp /tmp/sausage-store-backend.service /etc/systemd/system/"

# Удаляем старый JAR-файл (если есть)
ssh ${DEV_USER}@${DEV_HOST} "sudo rm -f /home/jarservice/sausage-store.jar || true"

# Скачиваем новый JAR-файл из Nexus
curl -u ${NEXUS_REPO_USER}:${NEXUS_REPO_PASS} -o sausage-store.jar ${NEXUS_REPO_URL}/${NEXUS_REPO_BACKEND_NAME}/com/yandex/practicum/devops/sausage-store/${VERSION}/sausage-store-${VERSION}.jar

# Копируем новый JAR-файл на сервер
scp ./sausage-store.jar ${DEV_USER}@${DEV_HOST}:/home/jarservice/sausage-store.jar

# Обновляем конфиг systemd и перезапускаем сервис
ssh ${DEV_USER}@${DEV_HOST} "sudo systemctl daemon-reload && sudo systemctl restart sausage-store-backend"