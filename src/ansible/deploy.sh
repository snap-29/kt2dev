#!/bin/bash

# ============================================
# Скрипт деплоя для проекта kt2
# ============================================

set -e

# Цвета
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_message() {
    echo -e "${GREEN}[KT2-DEPLOY]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_header() {
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}  $1${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
}

# Проверка наличия Ansible
if ! command -v ansible-playbook &> /dev/null; then
    print_error "Ansible не установлен!"
    echo "Установка Ansible..."
    sudo apt update && sudo apt install ansible python3-pip -y
    pip3 install docker
fi

# Переход в директорию ansible
cd "$(dirname "$0")"

print_header "ЗАПУСК ANSIBLE PLAYBOOK ДЛЯ ПРОЕКТА KT2"

# Проверка структуры проекта
if [ ! -d "../src" ]; then
    print_error "Директория src не найдена! Убедитесь, что структура проекта правильная."
    echo "Ожидаемая структура: ~/IdeaProjects/kt2/src/Main.java"
    exit 1
fi

if [ ! -f "../src/Main.java" ]; then
    print_error "Файл Main.java не найден в src/"
    exit 1
fi

print_message "Структура проекта проверена"
print_message "Путь к проекту: $(cd .. && pwd)"

# Парсинг аргументов
LIMIT=""
EXTRA_VARS=""
VERBOSE=""

while [[ $# -gt 0 ]]; do
    case $1 in
        -v|--verbose)
            VERBOSE="-v"
            shift
            ;;
        -l|--limit)
            LIMIT="--limit $2"
            shift 2
            ;;
        -e|--extra-vars)
            EXTRA_VARS="--extra-vars \"$2\""
            shift 2
            ;;
        --local)
            LIMIT="--limit localhost"
            EXTRA_VARS="--extra-vars 'ansible_connection=local'"
            shift
            ;;
        -h|--help)
            echo "Использование: ./deploy.sh [опции]"
            echo ""
            echo "Опции:"
            echo "  -v, --verbose      Подробный вывод"
            echo "  -l, --limit HOST   Запуск на конкретном хосте"
            echo "  -e, --extra-vars   Переопределить переменные"
            echo "  --local            Запуск локально (localhost)"
            echo "  -h, --help         Показать справку"
            echo ""
            echo "Примеры:"
            echo "  ./deploy.sh --local"
            echo "  ./deploy.sh -l server1"
            echo "  ./deploy.sh -e 'container_count=6'"
            exit 0
            ;;
        *)
            print_error "Неизвестная опция: $1"
            exit 1
            ;;
    esac
done

# Запуск playbook
print_message "Запуск playbook..."
echo ""

ansible-playbook playbook.yml \
    $VERBOSE \
    $LIMIT \
    $EXTRA_VARS \
    --ask-become-pass

# Проверка результата
if [ $? -eq 0 ]; then
    print_header "PLAYBOOK ВЫПОЛНЕН УСПЕШНО!"

    # Дополнительная проверка
    print_message "Проверка созданных контейнеров..."

    if command -v docker &> /dev/null; then
        echo ""
        docker ps -a --format "table {{.Names}}\t{{.Image}}\t{{.Status}}"
        echo ""
    fi

    print_message "Для проверки Java контейнера выполните:"
    echo "  sudo docker exec -it kt2_java_dev java -version"
    echo "  sudo docker exec -it kt2_java_dev javac -version"
    echo "  sudo docker exec -it kt2_java_dev ls -la /app/kt2/"

else
    print_error "Выполнение playbook завершилось ошибкой!"
    exit 1
fi