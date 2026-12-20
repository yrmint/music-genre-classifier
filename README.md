# Music genre classifier

<!-- Meta & Language -->
[![License](https://img.shields.io/github/license/yrmint/music-genre-classifier)](#)
[![Python](https://img.shields.io/badge/Python-3.12%2B-3776AB?logo=python&logoColor=white)](#)

<!-- Backend and Frontend Frameworks -->
[![FastAPI](https://img.shields.io/badge/FastAPI-009485?logo=fastapi&logoColor=white)](#)
[![Pydantic](https://img.shields.io/badge/Pydantic-E92063?logo=Pydantic&logoColor=white)](#)
[![Streamlit](https://img.shields.io/badge/Streamlit-1.56.0-FF4B4B.svg?style=flat&logo=Streamlit&logoColor=white)](https://streamlit.io)

<!-- Machine Learning & Data Science -->
[![PyTorch](https://img.shields.io/badge/PyTorch-EE4C2C?logo=pytorch&logoColor=white)](#)
[![Hugging Face](https://img.shields.io/badge/Hugging_Face-FFD21E?logo=huggingface&logoColor=black)](#)
[![Scikit-learn](https://img.shields.io/badge/Scikit--learn-F7931E?logo=scikit-learn&logoColor=white)](#)
[![Optuna](https://img.shields.io/badge/Optuna-002C76?logo=optuna&logoColor=white)](#)

<!-- Infrastructure, CI/CD & Tools -->
[![Docker](https://img.shields.io/badge/Docker-2496ED?logo=docker&logoColor=white)](#)
[![Terraform](https://img.shields.io/badge/Terraform-7B42BC?logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Ansible](https://img.shields.io/badge/Ansible-EE0000?logo=ansible&logoColor=white)](https://www.ansible.com/)
[![OpenStack](https://img.shields.io/badge/OpenStack-ED1944?logo=openstack&logoColor=white)](https://www.openstack.org/)
[![Redis](https://img.shields.io/badge/Redis-DD0031?logo=redis&logoColor=white)](#)
[![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-2088FF?logo=github-actions&logoColor=white)](#)
[![uv](https://img.shields.io/badge/uv-Lightning_Fast-261230?logo=python&logoColor=white)](#)
[![pytest](https://img.shields.io/badge/pytest-0A9EDC?logo=pytest&logoColor=white)](#)
[![flake8](https://img.shields.io/badge/flake8-24292E?logo=python&logoColor=white)](#)

**Автоматическая классификация музыкальных жанров** с использованием алгоритмов машинного обучения

Масштабируемое веб-приложение, которое определяет вероятность принадлежности загружаемого музыкального трека к 10 музыкальным жанрам.

Проект также предусматривает автоматизированное развёртывание приложения в облачной инфраструктуре OpenStack с использованием Terraform, Ansible и Docker Compose.

## Содержание

- [О проекте](#о-проекте)
  - [Ключевые возможности](#ключевые-возможности)
  - [Результаты](#результаты)
- [Архитектура приложения](#архитектура-приложения)
- [Технологический стек](#технологический-стек)
- [Структура проекта](#структура-проекта)
- [Локальная установка и запуск](#локальная-установка-и-запуск)
- [Тестирование](#тестирование)
- [Развёртывание в OpenStack](#openstack)


## О проекте

Проект реализует классификацию музыкальных жанров. Приложение принимает аудиофайл и с помощью предобученной DL-модели прогнозирует, к какому жанру он относится. Приложение реализовано с использованием микросервисного подхода и поддерживает асинхронную обработку аудиофайлов.


### Ключевые возможности

- Загрузка аудиофайлов через клиентский интерфейс.
- Асинхронная обработка аудио с использованием RabbitMQ.
- Поддержка предобученной трансформерной модели [HuggingFace: dima806/music_genres_classification](https://huggingface.co/dima806/music_genres_classification), а также легковесной кастомной CNN (по умолчанию).
- Горизонтальное масштабирование через число воркеров.
- Контейнеризация всех компонентов приложения с помощью Docker.
- Автоматизированное развёртывание в OpenStack с использованием Terraform и Ansible.

### Результаты

- Достигнут F1-score = 0.82 на тестовой выборке(**без утечки данных**, свойственной решениям этой задачи)
- Вес модели сокращен с 380 МБ ([baseline transformer](https://huggingface.co/dima806/music_genres_classification)) до 2 МБ за счет перехода к кастомной PyTorch CNN модели без потери точности
- Настроен базовый пайплайн инференса, обернутый в Docker.
- Подготовлена контейнеризированная архитектура приложения.
- Реализовано управление облачной инфраструктурой OpenStack через Terraform.
- Автоматизирована настройка виртуальной машины и развёртывание приложения с помощью Ansible.

## Технологический Стек

| Категория | Технологии |
|---|---|
| Язык программирования | Python 3.12+ |
| Пакетный менеджер | uv |
| Machine Learning | PyTorch, Hugging Face Transformers |
| Обработка аудио | Librosa, SoundFile |
| Оптимизация моделей | Scikit-learn, Optuna |
| Backend | FastAPI, Uvicorn, Pydantic |
| Frontend | Streamlit |
| Очереди сообщений | RabbitMQ |
| Хранение данных | Redis |
| Контейнеризация | Docker, Docker Compose |
| Облачная инфраструктура | OpenStack |
| Инфраструктура как Код (IaC) | Terraform |
| Управление конфигурациями | Ansible, Jinja2, Ansible Vault |
| CI/CD и тестирование | GitHub Actions, pytest, Flake8 |

## Архитектура приложения

Приложение состоит из нескольких взаимодействующих компонентов:

| Компонент | Технология | Назначение |
|---|---|---|
| Frontend | Streamlit | Пользовательский интерфейс |
| Backend | FastAPI | Обработка HTTP-запросов и управление задачами |
| Worker | PyTorch | Фоновая обработка аудиофайлов и классификация |
| Message Broker | RabbitMQ | Асинхронная передача задач |
| Cache / Storage | Redis | Хранение статусов и вспомогательных данных |

Взаимодействие компонентов:

```mermaid
flowchart TD
    U[User] --> F[Frontend: Streamlit]
    F --> B[Backend: FastAPI]
    B --> R[RabbitMQ]
    R --> W[Worker: PyTorch CNN]
    B <--> C[Redis]
    W <--> C
    W --> R
```

### Архитектура развёртывания

Для автоматизации размещения приложения используется три уровня инструментов:

```mermaid
flowchart TD
    OS[OpenStack]
    TF[Terraform]
    AN[Ansible]
    DC[Docker Compose]

    OS --> TF
    TF --> AN
    AN --> DC

    DC --> FE[Frontend]
    DC --> BE[Backend]
    DC --> WK[Workers]
    DC --> MQ[RabbitMQ]
    DC --> RD[Redis]
```

Каждый инструмент отвечает за отдельный этап:

- **Terraform** — управление облачными ресурсами OpenStack.
- **Ansible** — настройка операционной системы, установка Docker и подготовка приложения.
- **Docker Compose** — сборка и запуск контейнеров, организация взаимодействия между сервисами.

## Структура проекта

```text
music-genre-classifier/
│
├── .github/
│   └── workflows/
│       └── ci.yml
│
├── backend/
│   ├── app/
│   └── tests/
│
├── frontend/
│
├── ml/
│
├── terraform/
│   ├── main.tf
│   ├── variables.tf
│   └── .terraform.lock.hcl
│
├── ansible/                     # Локальные конфигурации Ansible
│   ├── inventory.ini            # Inventory (не коммитится)
│   ├── group_vars/
│   │   └── app.yml              # Ansible Vault (не коммитится)
│   └── templates/
│       └── app.env.j2           # Шаблон переменных окружения
│
├── Dockerfile.backend
├── Dockerfile.frontend
├── docker-compose.yml
├── playbook.yml
├── pyproject.toml
├── uv.lock
├── LICENSE
└── README.md
```

Примечание: `ansible/inventory.ini` и `ansible/group_vars/app.yml` создаются локально и исключены из Git. Шаблон `ansible/templates/app.env.j2` должен быть добавлен в репозиторий.

## Локальная установка и запуск

### Предварительные требования
- [Git](https://git-scm.com/)
- [Python](https://www.python.org/downloads/)
- Пакетный менеджер [uv](https://github.com/astral-sh/uv)
- [Docker](https://www.docker.com/)


### 1. Клонирование репозитория

```commandline
git clone https://github.com/yrmint/music-genre-classifier.git

cd music-genre-classifier
```

### 2. Установка зависимостей

```commandline
uv python install 3.12
```

```commandline
uv sync --all-groups
```

### 3. Настройка переменных окружения

Создайте файл `.env` в корне проекта:

```dotenv
RABBITMQ_USER=musicapp
RABBITMQ_PASSWORD=<your_password>
```

Файл содержит учётные данные RabbitMQ и не должен попадать в Git.

### 4. Запуск через Docker

Рекомендуемый способ запуска (Количество Worker-процессов можно изменять в зависимости от нагрузки):

```commandline
docker compose up -d --scale worker=4
```

Проверка состояния контейнеров:

```bash
docker compose ps
```

Просмотр логов:

```bash
docker compose logs -f
```

После запуска веб-интерфейс доступен по адресу:

```text
http://localhost:8501
```

Остановка приложения:

```bash
docker compose down
```

## Тестирование
Linting:
```commandline
python -m flake8 .
```

Tests:
```commandline
python -m pytest .
```

## OpenStack

Дополнительные сведения о развёртывании приложения в OpenStack, импорте существующих ресурсов Terraform и настройке Ansible представлены в [OpenstackReport.md](OpenstackReport.md).
