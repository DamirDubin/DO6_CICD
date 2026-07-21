# Отчёт по проекту DO6_CICD

## Part 1. Настройка gitlab-runner

- Создана виртуальная машина Ubuntu Server 26.04 LTS в Oracle VirtualBox.
- Выделено:
  - 2 CPU;
  - 2 ГБ RAM;
  - 25 ГБ VDI.
- Установлен пакет `gitlab-runner`.
- Выполнена регистрация Runner для проекта DO6_CICD.
- Проверена работа Runner в интерфейсе GitLab (статус Active).

### Скриншоты

  ![Установка gitlab-runner](images/part1_install_runner.png)

*Рисунок 1 — Установка пакета gitlab-runner.*

![Версия GitLab Runner](images/part1_runner_version.png)

*Рисунок 2 — Проверка установленной версии gitlab-runner.*

![Регистрация Runner](images/part1_register_runner.png)

*Рисунок 3 — Регистрация Runner в GitLab.*

![Зарегистрированный и запущенный GitLab Runner](images/part1_runner_status.png)

*Рисунок 4 — Проверка регистрации GitLab Runner и состояния службы.

## Part 2. Сборка

- Добавлен файл `.gitlab-ci.yml` с этапом `build`.
- Для сборки используется проект `SimpleBashUtils`.
- Сборка выполняется с помощью команды `make`.
- После успешной сборки исполняемые файлы сохраняются как артефакты.
- Срок хранения артефактов установлен равным **30 days**.

### Скриншоты

![Конфигурация build](images/part2_gitlab_ci_build.png)

*Рисунок 5 — Конфигурация стадии `build` в файле `.gitlab-ci.yml`.*

![Успешное выполнение сборки](images/part2_pipeline_build.png)

*Рисунок 6 — Успешное выполнение этапа сборки в GitLab Pipeline.*

![Артефакты сборки](images/part2_artifacts.png)

*Рисунок 7 — Артефакты, сформированные после выполнения стадии `build`.*

## Part 3. Тест кодстайла

- В файл `.gitlab-ci.yml` добавлен этап `style`.
- Проверка кодстайла выполняется перед этапом сборки.
- Для проверки используется утилита `clang-format`.
- Файл конфигурации `.clang-format` копируется из каталога `materials/linters` в корень проекта.
- Проверяются все исходные файлы с расширениями `.c` и `.h`, расположенные в каталоге `src`.
- Проверка выполняется в режиме `--dry-run --Werror`, без изменения файлов.
- При обнаружении нарушений форматирования job завершается с ошибкой, а pipeline получает статус `Failed`.
- При успешном прохождении проверки запускается следующий этап — `build`.

### Скриншоты

![Конфигурация этапа style](images/part3_gitlab_ci_style.png)

*Рисунок 8 — Конфигурация стадии `style` в файле `.gitlab-ci.yml`.*

![Успешное прохождение проверки кодстайла](images/part3_pipeline_style.png)

*Рисунок 9 — Успешное выполнение стадии проверки кодстайла.*

![Лог выполнения clang-format](images/part3_clang_format_log.png)

*Рисунок 10 — Вывод утилиты `clang-format` в процессе выполнения pipeline.*

![Полностью успешный pipeline](images/part3_pipeline_success.png)

*Рисунок 11 — Pipeline после успешного выполнения стадий `style` и `build`.*

## Part 4. Интеграционные тесты

- Стадия `test` с условием `when: on_success` (запускается после успешных build и style).
- Написаны тесты (скрипт `tests/integration_test.sh`).
- Тесты проверяют работу приложения в разных сценариях.
- Результаты выводятся в лог, при провале – пайплайн фейлится.
- Скриншоты:
  - ![Код тестового скрипта](images/part4_tests_code.png)
  - ![Успешное прохождение тестов](images/part4_test_success.png)
  - ![Падение тестов с выводом ошибки](images/part4_test_fail.png)

---

## Part 5. Этап деплоя

- Создана вторая виртуальная машина Ubuntu Server 24.04 LTS.
- Настроен беспарольный доступ по SSH с первого раннера.
- Написан `deploy.sh`, копирующий артефакты в `/usr/local/bin` на вторую ВМ.
- В `.gitlab-ci.yml` добавлена стадия `deploy` с `when: manual`.
- Проверка: после ручного запуска файлы появляются на продакшн-сервере.
- Скриншоты:
  - ![Конфигурация деплоя](images/part5_deploy_config.png)
  - ![Успешный деплой](images/part5_deploy_success.png)
  - ![Проверка файлов на второй ВМ](images/part5_remote_files.png)

---

## Part 6. Дополнительно. Уведомления

- Создан Telegram-бот «[мой nickname] DO6 CI/CD».
- Токен бота: (скрыто)
- В `.gitlab-ci.yml` добавлен after_script для отправки статуса.
- Уведомления приходят при успешном/неуспешном пайплайне и деплое.
- Скриншоты:
  - ![Настройка бота в GitLab CI](images/part6_telegram_config.png)
  - ![Уведомление в Telegram](images/part6_telegram_message.png)