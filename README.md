## Быстрый старт

Требования:

- Docker Compose

Запуск приложения:

```bash
docker compose up --build
```

После старта приложение будет доступно на:

```text
http://localhost:3000
```

При первом запуске Rails подготовит базу через `db:prepare`. Если нужно явно наполнить базу демо-данными, выполните:

```bash
docker compose run --rm app ./bin/rails db:seed
```

## Тесты

Запуск всего RSpec-набора в Docker:

```bash
docker compose run --rm \
  -e RAILS_ENV=test \
  -e DATABASE_USERNAME=testwork \
  -e DATABASE_PASSWORD=postgres \
  app sh -lc './bin/rails db:create db:schema:load && bundle exec rspec'
```
