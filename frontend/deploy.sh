#! /bin/bash
#Если свалится одна из команд, рухнет и весь скрипт
set -xe
#Перезаливаем дескриптор сервиса на ВМ для деплоя
#Переносим артефакт в нужную папку
curl -u ${NEXUS_REPO_USER}:${NEXUS_REPO_PASS} -o sausage-store.tar.gz ${NEXUS_REPO_URL}/repository/${NEXUS_REPO_FRONTEND_NAME}/${VERSION}/sausage-store-${VERSION}.tar.gz
sudo cp ./sausage-store.tar.gz /home/student/sausage-store.tar.gz||true #"<...>||true" говорит, если команда обвалится — продолжай
#Распаковываем архив
tar -xvzf sausage-store.tar.gz
#Копируем папку фронтенд в сборку
sudo cp -r frontend /opt/sausage-store/static/dist/
#Рестарт службы nginx
sudo systemctl restart nginx
