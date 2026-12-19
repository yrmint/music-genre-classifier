# Отчёт о развёртывании веб-приложения Music Genre Classifier в OpenStack

## Введение

Цель работы - подготовить инфраструктуру и развернуть веб-приложение **Music Genre Classifier** на облачной платформе OpenStack с использованием Docker и Docker Compose.

Music Genre Classifier - это веб-сервис для автоматической классификации музыкальных композиций по жанрам. Пользователь загружает аудиофайл через веб-интерфейс, после чего система передаёт его на обработку модели МО и возвращает результаты для 5 наиболее вероятных жанров.

Приложение использует следующие технологии:

- **Python** - язык программирования;
- **FastAPI** - реализация серверного API;
- **Streamlit** - веб-интерфейс приложения;
- **PyTorch** и другие ML-библиотеки - обработка аудиофайлов и классификация;
- **RabbitMQ** - очередь задач;
- **Redis** - хранение данных и статусов задач;
- **Docker и Docker Compose** - контейнеризация и управление компонентами приложения.
- **Terraform** - управление инфраструктурой OpenStack.

Для размещения сервиса используется отдельная виртуальная машина OpenStack. Доступ к ней и к веб-приложению организуется через существующее VPN-подключение. Floating IP не используется, поскольку нет необходимости предоставлять доступ к сервису из общедоступного интернета.

Развёртывание выполняется непосредственно на виртуальной машине с использованием SSH и Docker Compose. Отдельная система автоматизации CI/CD для данного проекта не применяется. 

## 1. Подготовка проекта

На этапе подготовки был выбран [проект](https://github.com/yrmint/music-genre-classifier), размещённый в GitHub.

Репозиторий содержит исходный код приложения, конфигурационные файлы, зависимости и Docker-образы для отдельных компонентов.

Структура проекта включает следующие основные элементы:

```text
music-genre-classifier/
├── backend/
│   └── app/
├── frontend/
│   ├── main.py
│   ├── components/
│   ├── core/
│   └── services/
├── ml/
├── Dockerfile.backend
├── Dockerfile.frontend
├── docker-compose.yml
├── pyproject.toml
└── uv.lock
```

Архитектура приложения состоит из нескольких взаимодействующих контейнеров:

| Компонент | Назначение |
|---|---|
| Frontend | Веб-интерфейс Streamlit |
| Backend | API-сервер FastAPI |
| Worker | Фоновая обработка аудиозадач |
| RabbitMQ | Очередь задач на классификацию |
| Redis | Хранение статусов и вспомогательных данных |

Для сборки контейнеров используются `Dockerfile.backend` и `Dockerfile.frontend`. Файл `docker-compose.yml` описывает взаимосвязи компонентов, необходимые переменные окружения, сетевое взаимодействие и хранилища данных.

В конфигурации проекта предусмотрены следующие особенности:

- Backend взаимодействует с RabbitMQ и Redis через внутреннюю Docker-сеть.
- Frontend обращается к Backend по адресу `http://backend:8000`.
- Веб-интерфейс публикуется на порту `8501`.
- Backend доступен на хостовой машине только через `127.0.0.1:8000`.
- Для RabbitMQ задаются отдельные учётные данные через переменные окружения.

Для запуска используется Python 3.12, соответствующий ограничению версии Python в `pyproject.toml`.

Перед запуском необходимо подготовить файл `.env` с параметрами RabbitMQ:

```dotenv
RABBITMQ_USER=musicapp
RABBITMQ_PASSWORD=<пароль>
```

Файл содержит конфиденциальные параметры, поэтому его не следует помещать в публичный репозиторий. На сервере рекомендуется установить права доступа:

```bash
chmod 600 .env
```

Таким образом, проект подготовлен к контейнерному развёртыванию с использованием Docker Compose. Отдельная установка Python-зависимостей на виртуальную машину для выполнения приложения не требуется: они устанавливаются при сборке контейнеров.

## 2. Создание инстанса и работа в интерфейсе OpenStack

Для размещения приложения используется отдельный виртуальный инстанс OpenStack. Виртуальная машина имеет внутренний IP-адрес `192.168.24.179`.

В интерфейсе OpenStack выполняются следующие действия:

1. Открывается раздел **Compute → Instances**.
2. Создаётся инстанс **MusicGenreClassifier**.
3. Выбирается образ операционной системы **Ubuntu 26.04**.
4. Для инстанса назначается ключ, который будет использоваться для SSH-аутентификации.
5. Назначается группа безопасности с ограниченным набором входящих сетевых правил.

Для работы приложения предусматриваются следующие правила Security Group:

| Направление | Протокол | Порт | Источник | Назначение |
|---|---|---:|---|---|
| Ingress | TCP | 22 | Разрешенная VPN-сеть | Администрирование через VPN |
| Ingress | TCP | 8501 | Разрешенная VPN-сеть | Доступ к веб-интерфейсу через VPN |

Остальные порты, использумые приложением, в частности `8000`, `5672`, `6379` и `15672`, не требуется публиковать для пользовательского доступа. Они используются внутренними компонентами или должны оставаться недоступными извне.

Таким образом, приложение размещается на выделенной виртуальной машине, а его пользовательский интерфейс доступен через внутреннюю сеть OpenStack без публикации внешнего IP-адреса.

## 3. Работа в CMD с созданным инстансом через SSH

Для управления виртуальной машиной используется SSH-клиент Windows. Подключение выполняется из командной строки CMD или PowerShell.

Перед подключением необходимо установить OpenVPN-соединение, чтобы компьютер имел маршрут к внутренней сети OpenStack.

Для проверки доступности SSH-порта используется команда PowerShell:

```powershell
Test-NetConnection 192.168.24.179 -Port 22
```

Для подключения к виртуальной машине используется команда:

```cmd
ssh ubuntu@192.168.24.179
```

При первом подключении SSH отображает предупреждение о том, что ключ хоста ранее не был известен клиенту. После подтверждения ключ добавляется в файл `known_hosts`.

В ходе проверки получено сообщение:

```text
The authenticity of host '192.168.24.179' can't be established.
Are you sure you want to continue connecting (yes/no/[fingerprint])? yes

Warning: Permanently added '192.168.24.179' (ED25519) to the list of known hosts.
```

Это означает, что SSH-сервер виртуальной машины ответил на соединение и его ключ был получен.

Дальнейшая работа на сервере должна включать установку Docker Engine и Docker Compose Plugin. Для получения исходного кода используется команда:

```bash
git clone https://github.com/yrmint/music-genre-classifier.git
```

После клонирования проекта создаётся конфигурационный файл `.env`, устанавливаются необходимые права доступа и проверяется конфигурация Docker Compose:

```bash
cd music-genre-classifier
sudo docker compose config
```

Запуск приложения предусматривается командой:

```bash
sudo docker compose up -d --build --scale worker=2
```

В результате Docker Compose должен собрать образы и запустить контейнеры Frontend, Backend, Worker, RabbitMQ и Redis.

Проверка состояния контейнеров выполняется командой:

```bash
sudo docker compose ps
```

Проверка работоспособности Backend:

```bash
curl http://127.0.0.1:8000/health
```

Ожидаемый ответ:

```json
{
  "status": "ok"
}
```

## 4. Управление инфраструктурой с помощью Terraform

Для управления инфраструктурой OpenStack внедрён инструмент Terraform, позволяющий описывать облачные ресурсы в виде конфигурационных файлов и контролировать их состояние.

На момент внедрения Terraform виртуальная машина **MusicGenreClassifier** уже была создана в OpenStack. Поэтому основной задачей являлось не создание нового инстанса, а импорт существующей инфраструктуры в Terraform с сохранением её текущего состояния.

Сначала с помощью OpenStack CLI были получены параметры виртуальной машины, сетевого интерфейса и загрузочного диска. В результате проверки были установлены следующие характеристики:

| Параметр | Значение |
|---|---|
| Имя инстанса | MusicGenreClassifier |
| Внутренний IP-адрес | 192.168.24.179 |
| Flavor | m1.medium |
| Вычислительные ресурсы | 2 vCPU, 4 GB RAM |
| Сеть | student-net |
| SSH Key Pair | SKA-key |
| Загрузочный диск | Cinder Volume, 40 GB |
| Availability Zone | nova |

После сбора информации подготовлена конфигурация Terraform с использованием OpenStack Provider. Существующая виртуальная машина и её загрузочный диск были импортированы в Terraform State по уникальным идентификаторам.

В конфигурации Terraform описаны следующие параметры виртуальной машины:

- имя инстанса и тип вычислительных ресурсов;
- ключевая пара для SSH-аутентификации;
- зона доступности;
- существующие группы безопасности;
- подключение к частной сети с сохранением фиксированного IP-адреса.

Загрузочный диск описан как отдельный ресурс Terraform c сохранением его размера, зоны доступности и идентификатора исходного образа ОС Ubuntu 26.04.

Для защиты существующей инфраструктуры в конфигурации использован параметр `lifecycle.prevent_destroy`. Он запрещает Terraform выполнять операции, предполагающие удаление или пересоздание защищённых ресурсов. Для параметров загрузочного устройства виртуальной машины также использован `ignore_changes`, чтобы исключить автоматическое изменение конфигурации диска в рамках данного этапа.

Основные команды, использованные при работе:

```powershell
terraform init
terraform validate

terraform import openstack_compute_instance_v2.music_app <INSTANCE_ID>

terraform import openstack_blockstorage_volume_v3.music_app_root <VOLUME_ID>

terraform plan
```

В процессе настройки первоначальная проверка `terraform plan` выявила расхождения между импортированными параметрами ресурсов и подготовленными конфигурационными файлами. В частности, потребовалось явно указать ключевую пару, параметры сети и идентификатор исходного образа загрузочного диска.

После корректировки конфигурации была выполнена повторная проверка:

```powershell
terraform plan
```

В результате Terraform вывел сообщение:

```text
No changes. Your infrastructure matches the configuration.

Terraform has compared your real infrastructure against
your configuration and found no differences, so no changes
are needed.
```

Для демонстрации работоспособности добавим к ВМ `managed_by = terraform`, применим изменения и проверим, добавилоась ли это поле в OpenStack.

1. Добавим строчки ниже в main.tf для "music_app"
```
metadata = {
    managed_by = "terraform"
  }
```

2. Провалидируем и посмотрим на результат выполнения `terraform plan`:
```
openstack_blockstorage_volume_v3.music_app_root: Refreshing state... [id=359225f9-c21b-4585-8934-52c28ff4b37e]
openstack_compute_instance_v2.music_app: Refreshing state... [id=60623009-6254-41e4-8fb7-2d6f96fa31f8]

Terraform used the selected providers to generate the following execution plan. Resource actions are indicated with the following symbols:
  ~ update in-place

Terraform will perform the following actions:

  # openstack_compute_instance_v2.music_app will be updated in-place
  ~ resource "openstack_compute_instance_v2" "music_app" {
      + force_delete        = false
        id                  = "60623009-6254-41e4-8fb7-2d6f96fa31f8"
      ~ metadata            = {
          + "managed_by" = "terraform"
        name                = "MusicGenreClassifier"
      + stop_before_destroy = false
        tags                = []
        # (15 unchanged attributes hidden)

        # (2 unchanged blocks hidden)
    }

Plan: 0 to add, 1 to change, 0 to destroy.

────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

Note: You didn't use the -out option to save this plan, so Terraform can't guarantee to take exactly these actions if you run "terraform apply" now.
```

3. Для подтверждения изменения выполним `terraform apply` и посмотрим на результат:

```
openstack_blockstorage_volume_v3.music_app_root: Refreshing state... [id=359225f9-c21b-4585-8934-52c28ff4b37e]
openstack_compute_instance_v2.music_app: Refreshing state... [id=60623009-6254-41e4-8fb7-2d6f96fa31f8]

Terraform used the selected providers to generate the following execution plan. Resource actions are indicated with the following symbols:
  ~ update in-place

Terraform will perform the following actions:

  # openstack_compute_instance_v2.music_app will be updated in-place
  ~ resource "openstack_compute_instance_v2" "music_app" {
      + force_delete        = false
        id                  = "60623009-6254-41e4-8fb7-2d6f96fa31f8"
      ~ metadata            = {
          + "managed_by" = "terraform"
        }
        name                = "MusicGenreClassifier"
      + stop_before_destroy = false
        tags                = []
        # (15 unchanged attributes hidden)

        # (2 unchanged blocks hidden)

Plan: 0 to add, 1 to change, 0 to destroy.

Do you want to perform these actions?
  Terraform will perform the actions described above.
  Only 'yes' will be accepted to approve.

  Enter a value: yes

openstack_compute_instance_v2.music_app: Modifying... [id=60623009-6254-41e4-8fb7-2d6f96fa31f8]
openstack_compute_instance_v2.music_app: Modifications complete after 2s [id=60623009-6254-41e4-8fb7-2d6f96fa31f8]

Apply complete! Resources: 0 added, 1 changed, 0 destroyed.
```

4. Проверим результат в OpenStack:
```
> openstack server show 60623009-6254-41e4-8fb7-2d6f96fa31f8 -c properties -f yaml
properties:
  managed_by: terraform
```

Повторное выполнение `terraform plan`:
```
openstack_blockstorage_volume_v3.music_app_root: Refreshing state... [id=359225f9-c21b-4585-8934-52c28ff4b37e]
openstack_compute_instance_v2.music_app: Refreshing state... [id=60623009-6254-41e4-8fb7-2d6f96fa31f8]

No changes. Your infrastructure matches the configuration.

Terraform has compared your real infrastructure against your configuration and found no differences, so no changes are needed.
```

Таким образом, существующая виртуальная машина и загрузочный диск успешно импортированы в Terraform и согласованы с конфигурационными файлами. Terraform распознаёт фактическое состояние ресурсов и не предлагает создавать, изменять или удалять их. Пример выше с добавлением метаданных демонстрирует важное свойство Terraform - идемпотентность. После применения заданной конфигурации повторный запуск проверки не обнаруживает новых изменений.

## 5. Ansible для развертывания приложения

Для работы ядра Ansible требуются POSIX-системы (Linux/MacOS), поэтому дальнейшая работа будет вестись в WSL2 с ОС Ubuntu.

Ansible подключается к Linux-серверу по SSH. Ему необходимы:
- IP-адрес VM;
- имя пользователя Linux;
- приватный SSH-ключ, соответствующий OpenStack Key Pair SKA-key;
- сетевой доступ через VPN.

Предоставив вышеперечисленное и подвтердив соединение можно перейти к настройке Ansible Inventory - файла, в котором хранится список серверов, с которыми он будет работать.

Далее подготовим приложение к автоматическому развертыванию. В нём уже есть Dockerfile для фронтенда и бэкенда, а также docker-compose.yml. Поэтому Ansible не должен самостоятельно собирать каждый контейнер отдельными командами. Его задача - подготовить сервер и вызвать Docker Compose.


## 6. -Демонстрация работы (в работе)-

После успешного запуска всех компонентов пользовательский интерфейс приложения доступен по адресу:

```text
http://192.168.24.179:8501
```

Доступ осуществляется с компьютера, подключённого к корпоративной сети через OpenVPN или прямого соединения.

Демонстрация:



## Заключение

В результате работы подготовлена инфраструктура для размещения веб-приложения Music Genre Classifier на платформе OpenStack. Для приложения предусмотрена отдельная виртуальная машина с внутренним IP-адресом 192.168.24.179, подключённая к существующей локальной сети. Для ограничения доступа предусмотрена настройка группы безопасности с разрешением входящих соединений только на необходимые порты. Для запуска приложения использован Docker Compose, который управляет компонентами: Frontend, Backend, Worker, RabbitMQ и Redis. В результате запуска контейнеров сервис доступен через VPN по адресу http://192.168.24.179:8501.

Таким образом, разработанное ранее веб-приложение успешно развернуто на облачном сервисе. В рамках подготовки к размещению на виртуальной машине потребовалось доработать проект путем добавления фронтенда в качестве сервиса Docker Compose. После настройки основных компонентов OpenStack (инстанса, ключевой пары и групп безопасности) взаимодействие с виртуальной машиной осуществлялось посредством терминала и SSH.

Работа с удалённым инстансом во многом напоминает использование WSL2, так как обоих случаях взаимодействие с Linux-окружением происходит через командную строку. За счет этого опыт работы с подсистемой оказался полезен при освоении администрирования виртуальной машины в OpenStack, поскольку основные принципы взаимодействия с Linux-системой и используемые команды во многом совпадают.

Для управления облачной инфраструктурой внедрён Terraform. Существующая виртуальная машина и её загрузочный Cinder Volume импортированы в Terraform State и описаны в конфигурационных файлах. Итоговая проверка terraform plan завершилась результатом *No changes*, что подтверждает соответствие описанной конфигурации текущему состоянию ресурсов OpenStack.