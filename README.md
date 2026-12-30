# Gemma

Веб-клиент к Gemini API в виде приложения (PWA), стилизованный под интерфейс мессенджера.
Работает на iOS 14/15+ через Safari, ставится на домашний экран без App Store.

## Файлы

- `index.html` — всё приложение (один файл: разметка, стили, логика)
- `manifest.json` — манифест PWA (имя, иконки, режим отображения)
- `icons/` — иконки приложения разных размеров (оригинальный дизайн, не логотип Google)

## Настройка перед использованием

### 1. Gemini API ключ
Каждый пользователь вводит свой ключ внутри приложения (кнопка-аватар → настройки).
Получить ключ бесплатно: https://aistudio.google.com/apikey

### 2. Вход через Google (опционально)
Если хотите настоящий Google Sign-In вместо гостевого входа:
1. Зайдите в https://console.cloud.google.com/apis/credentials
2. Создайте OAuth Client ID типа **Web application**
3. В Authorized JavaScript origins впишите домен, где будет жить сайт
   (например `https://ваш-юзернейм.github.io`)
4. Скопируйте Client ID и вставьте в `index.html`, в строку:
   ```js
   const GOOGLE_CLIENT_ID = "ВАШ_GOOGLE_CLIENT_ID.apps.googleusercontent.com";
   ```

## Вариант A — просто как сайт/PWA (самый простой)

1. Залейте все файлы этого проекта в репозиторий GitHub
2. В репозитории: Settings → Pages → Deploy from branch → выберите ветку `main` и папку `/root`
3. Через минуту сайт будет доступен по адресу вида `https://ваш-юзернейм.github.io/имя-репозитория/`
4. Откройте эту ссылку в Safari на iPhone → кнопка "Поделиться" → "На экран «Домой»"
5. Готово — иконка на экране, открывается в полноэкранном режиме, как приложение

Это не требует Xcode, компьютера Mac или App Store.

## Вариант B — настоящее .ipa приложение через Capacitor (компиляция в GitHub Actions)

Если нужен именно установочный файл приложения (например, для TestFlight или AltStore):

1. Установите Node.js, затем в папке проекта:
   ```bash
   npm init -y
   npm install @capacitor/core @capacitor/ios
   npx cap init Gemma com.yourname.gemma --web-dir=.
   npx cap add ios
   npx cap copy
   ```
2. Это создаст папку `ios/` с настоящим Xcode-проектом.
3. Собрать `.ipa` без Mac можно через GitHub Actions с `macos` раннером
   (в раннере уже есть Xcode) — добавьте workflow `.github/workflows/build-ios.yml`,
   который выполняет `xcodebuild` и выгружает артефакт сборки.
4. Для установки на реальный iPhone без App Store потребуется либо:
   - Apple Developer аккаунт ($99/год) + TestFlight, либо
   - подпись через бесплатный Apple ID (работает 7 дней, нужно переустанавливать) через AltStore/Sideloadly.

Если нужно — могу подготовить готовый `capacitor.config.json` и workflow-файл для GitHub Actions.

## Важно про логотип

Загруженная вами картинка — официальный логотип Google Gemini (товарный знак).
Использовать его как иконку стороннего приложения нельзя — это нарушение прав на бренд,
и Apple такие сборки отклоняет при модерации. В `icons/` лежит оригинальная иконка
в похожей цветовой гамме, но другой формы — её можно менять как угодно.
