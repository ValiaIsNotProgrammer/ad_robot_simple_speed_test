# Internet Speed Tester

Простой bash-скрипт для замера скорости загрузки с вашего компьютера.

Скрипт делает **10 последовательных HTTP-запросов** к указанному URL (например, к большому файлу или картинке), дожидается каждого ответа и выводит:

- среднее время одного запроса;
- объём скачанных данных;
- скорость в **МБ/с** (мебибайты в секунду, 1 МБ = 1024×1024 байт).

## Требования

- `bash`
- `curl`
- `bc`

На macOS `bc` обычно уже установлен. Проверка:

```bash
curl --version && bc --version
```

## Установка

```bash
git clone https://github.com/<your-username>/internet-speedtest.git
cd internet-speedtest
chmod +x speedtest.sh
```

## Использование

### Аргумент командной строки

```bash
./speedtest.sh https://proof.ovh.net/files/10Mb.dat
```

### Переменные окружения

```bash
export SPEEDTEST_URL="https://proof.ovh.net/files/10Mb.dat"
export SPEEDTEST_REQUESTS=10   # необязательно, по умолчанию 10
./speedtest.sh
```

### Комбинация

```bash
SPEEDTEST_REQUESTS=5 ./speedtest.sh https://proof.ovh.net/files/10Mb.dat
```

## Пример вывода

```
URL:      https://proof.ovh.net/files/10Mb.dat
Запросов: 10

  #1: 1.234 с, 10.00 МБ
  #2: 1.198 с, 10.00 МБ
  ...
  #10: 1.210 с, 10.00 МБ

Среднее время запроса:  1.215 с
Объём данных (всего):   100.00 МБ
Объём данных (средний): 10.00 МБ
Скорость:               8.23 МБ/с
```

## Параметры

| Параметр | Описание | По умолчанию |
|----------|----------|--------------|
| `SPEEDTEST_URL` или 1-й аргумент | URL для загрузки | — (обязателен) |
| `SPEEDTEST_REQUESTS` или 2-й аргумент | Число запросов | `10` |

## Рекомендуемые URL для теста

- https://proof.ovh.net/files/10Mb.dat — файл 10 МБ
- https://proof.ovh.net/files/100Mb.dat — файл 100 МБ

Можно использовать любой URL с большим статическим файлом или изображением.

## Справка

```bash
./speedtest.sh --help
```
