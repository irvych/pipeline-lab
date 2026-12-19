# pipeline-lab — ДЗ 3, Семинар наставника

Решение лабораторной работы по CI/CD. Демо-приложение Flask возвращает версию сборки и статус здоровья.

## Проверки и публикация

1. Изменения в main и git-теги v* запускают [.github/workflows/ci.yml](.github/workflows/ci.yml).
2. Ruff и pytest проверяют приложение. Buildx собирает образ, использует кэш pip и Docker-слоёв.
3. Trivy проверяет CRITICAL,HIGH и блокирует публикацию исправляемых уязвимостей; неустранимые находки фильтруются с пояснением в [.trivyignore](.trivyignore).
4. Образ публикуется в [GHCR](https://github.com/users/irvych/packages/container/package/pipeline-lab) с тегом SHA и SemVer. Job smoke проверяет именно опубликованный образ.

## Локальная проверка

~~~bash
python -m pip install -r app/requirements-dev.txt
ruff check app
pytest app/tests -v
~~~

## JCR — Docker Registry

Сгенерируйте ключ на своём компьютере (не коммитьте его):

~~~bash
bash scripts/init-jcr-key.sh
docker compose up -d
~~~

Для локального стенда откройте http://localhost:8082, завершите мастер первого входа, ознакомьтесь с EULA и подтвердите её, если согласны. Base URL — http://localhost:8081. Создайте Docker-репозитории: remote docker-ghcr (https://ghcr.io; логин GitHub и токен read:packages), virtual docker (включает docker-ghcr), local docker-staging-local и docker-release-local. Настройте JFrog CLI: jf c add.

~~~bash
docker login localhost:8081
docker pull localhost:8081/docker/irvych/pipeline-lab:1.0.0
docker tag localhost:8081/docker/irvych/pipeline-lab:1.0.0 localhost:8081/docker-staging-local/pipeline-lab:1.0.0
docker push localhost:8081/docker-staging-local/pipeline-lab:1.0.0
jf rt docker-promote pipeline-lab docker-staging-local docker-release-local --source-tag=1.0.0 --copy=true
jf rt s 'docker-release-local/pipeline-lab/1.0.0/*'
APP_TAG=1.0.0 docker compose -f docker-compose.deploy.yml pull
APP_TAG=1.0.0 docker compose -f docker-compose.deploy.yml up -d
curl localhost:8080/health
curl localhost:8080
APP_TAG=1.0.0 docker compose -f docker-compose.deploy.yml ps
~~~

Аналогично доставьте и продвиньте 1.0.1. Для отката используйте APP_TAG=1.0.0 в командах compose pull и up -d: пересборка не требуется.

[История CI](https://github.com/irvych/pipeline-lab/actions) • [Релизы](https://github.com/irvych/pipeline-lab/releases) • [JCR workflow](.github/workflows/jcr-lab.yml) (ручная проверка в изолированном GitHub Actions runner).
