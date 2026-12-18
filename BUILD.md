# Сборка ShosFruits

## Вариант A — сборка через GitHub Actions (как вы просили)

### 1. Создайте репозиторий и залейте проект

```bash
cd ShosFruits
git init
git add .
git commit -m "ShosFruits: initial scaffold"
git branch -M main
git remote add origin git@github.com:<ваш-аккаунт>/ShosFruits.git
git push -u origin main
```

### 2. Запустите workflow

Workflow лежит в `.github/workflows/build.yml` и запускается:
- автоматически при пуше в `main`;
- вручную — на странице репозитория: **Actions → Build ShosFruits IPA → Run workflow**.

### 3. Два режима сборки

**Без секретов (по умолчанию) — unsigned IPA.**
Если вы не добавили секреты подписи, workflow соберёт `ShosFruits-unsigned.ipa` без подписи
(`CODE_SIGNING_ALLOWED=NO`). Такой IPA нельзя напрямую установить через iTunes/Finder, но его
можно переподписать бесплатно локально, например:
- **AltStore / SideStore** — переподписывает и устанавливает IPA с вашим Apple ID (бесплатный
  аккаунт разработчика, лимит 7 дней на переподпись);
- **Sideloadly** (macOS/Windows) — то же самое, без установки AltServer на телефон;
- если у вас есть доступ к Xcode — откройте архив через `xcodebuild -exportArchive` со своим
  Apple ID уже на своей машине.

Файл появится во вкладке **Actions → (ваш запуск) → Artifacts → ShosFruits-unsigned-ipa**.

**С секретами — подписанный ad-hoc IPA.**
Чтобы CI сам подписал IPA вашим сертификатом, добавьте в репозитории
**Settings → Secrets and variables → Actions → New repository secret**:

| Имя секрета | Что туда положить |
|---|---|
| `BUILD_CERTIFICATE_BASE64` | Ваш `.p12`-сертификат (Apple Distribution или Development), закодированный в base64: `base64 -i Certificate.p12 \| pbcopy` |
| `P12_PASSWORD` | Пароль, которым вы защитили `.p12` при экспорте из Keychain Access |
| `BUILD_PROVISION_PROFILE_BASE64` | Provisioning profile (`.mobileprovision`) в base64: `base64 -i Profile.mobileprovision \| pbcopy` |
| `KEYCHAIN_PASSWORD` | Любой произвольный пароль для временного keychain в CI (просто придумайте строку) |

После этого workflow сам соберёт и подпишет `ShosFruits-signed-ipa` методом `ad-hoc` (экспорт
через `ExportOptions.plist` в `.github/workflows/build.yml`). Для App Store вместо `ad-hoc`
поменяйте `method` на `app-store` в этом файле и используйте Distribution-сертификат и профиль.

Бесплатный Apple ID без платной программы Apple Developer Program **не может** создать
Distribution-сертификат — для `ad-hoc`/`app-store` экспорта нужен платный аккаунт
($99/год). Без него используйте unsigned-путь выше.

### 4. Частые проблемы первой сборки

iOS-проекты редко собираются с первого раза без доводки. Если CI упадёт — киньте мне лог ошибки
(`xcodebuild` обычно прямо называет файл и строку), я поправлю код. Самые частые причины:
- `DEVELOPMENT_TEAM` пуст в `project.yml` — для signed-сборки впишите туда свой Team ID
  (Apple Developer → Membership) вместо пустой строки;
- раннер `macos-15` ставит Xcode 16.x по умолчанию — этого достаточно для deployment target
  iOS 16.0 в проекте; явный `xcode-select` в workflow не используется специально, чтобы не
  зависеть от конкретной версии, которая может исчезнуть при очередном обновлении образа раннера.

### Важно про секреты в workflow

В GitHub Actions `secrets.*` **нельзя** использовать напрямую в `if:` — это ограничение самого
GitHub (expression evaluator не видит `secrets` на этом этапе), а не ошибка синтаксиса с нашей
стороны. Поэтому в `build.yml` значение секрета сначала кладётся в `env.HAS_CERT` на уровне job,
а уже `if: env.HAS_CERT == 'true'` используется в шагах. Если будете менять workflow сами —
держите этот паттерн, иначе снова получите `Unrecognized named-value: 'secrets'`.

## Вариант B — сборка локально через Xcode

Нужен Mac с установленным Xcode 15+.

```bash
brew install xcodegen
cd ShosFruits
xcodegen generate
open ShosFruits.xcodeproj
```

Дальше в Xcode: выберите таргет `ShosFruits`, подключите iPhone или симулятор, ▶️ Run — для
локального тестирования подпись подставится автоматически через ваш Apple ID (Xcode → Settings →
Accounts). Для экспорта IPA: **Product → Archive → Distribute App**.

## Что нужно донастроить перед реальной публикацией

- **Bundle Identifier**: сейчас `com.voodynn.shosfruits` — замените в `project.yml`, если нужен
  другой.
- **App Icon**: в `Resources/Assets.xcassets/AppIcon.appiconset` сейчас пустой слот 1024×1024 —
  добавьте туда PNG без прозрачности.
- **App Group** `group.com.voodynn.shosfruits` (нужен для связи приложения с виджетом) — при
  signed-сборке с реальным Team ID включите capability "App Groups" в Xcode (Signing &
  Capabilities) для обоих таргетов, иначе виджет не увидит настройки стиля.
