#!/bin/bash

# Определяем текущий активный цвет
if [ "$(docker inspect --format='{{.State.Running}}' backend-blue 2>/dev/null)" == "true" ]; then
  CURRENT=blue
  NEXT=green
elif [ "$(docker inspect --format='{{.State.Running}}' backend-green 2>/dev/null)" == "true" ]; then
  CURRENT=green
  NEXT=blue
else
  CURRENT=none
  NEXT=blue
fi

echo "Current active container: $CURRENT"

# Останавливаем предыдущий NEXT-контейнер, если он существует
docker stop backend-$NEXT 2>/dev/null || true
docker rm backend-$NEXT 2>/dev/null || true

# Собираем новый образ (можно использовать build или pull)
docker-compose build backend-$NEXT

# Запускаем новый контейнер
docker-compose up -d backend-$NEXT

# Ждём, пока контейнер станет healthy
until [ "`docker inspect --format='{{.State.Health.Status}}' backend-$NEXT`" == "healthy" ]; do
  echo "Ожидание здоровья контейнера backend-$NEXT..."
  sleep 5
done

echo "Контейнер backend-$NEXT готов!"

# Останавливаем старый контейнер
if [ "$CURRENT" != "none" ]; then
  docker-compose stop backend-$CURRENT
fi

echo "Деплой завершён. Новый активный контейнер: $NEXT"