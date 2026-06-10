# Dockerfile для проекта kt2
FROM openjdk:17-jdk-slim

LABEL maintainer="your_email@example.com"
LABEL project="kt2"
LABEL version="1.0.0"

# Установка рабочей директории
WORKDIR /app/kt2

# Установка дополнительных инструментов
RUN apt-get update && apt-get install -y \
    vim \
    curl \
    htop \
    && rm -rf /var/lib/apt/lists/*

# Копирование исходного кода (будет через volume)
COPY ./src /app/kt2/src

# Компиляция приложения
RUN mkdir -p /app/kt2/out && \
    javac -d /app/kt2/out /app/kt2/src/Main.java

# Установка точки входа
CMD ["java", "-cp", "/app/kt2/out", "Main"]

# Открытие портов
EXPOSE 8080 5005