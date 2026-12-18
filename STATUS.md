# Статус реализации

Этот файл — честный отчёт о том, что реально работает, а что нет. Написан по тем же правилам,
которые задавались в исходном ТЗ: не утверждать готовность там, где её нет.

## Полностью реализовано (реальный рабочий код)

- **Dashboard** — device info, storage, быстрые действия, избранные инструменты, анимация появления.
- **Wallpaper Studio** — импорт фото, яркость/контраст/насыщенность/блюр/ч-б через CoreImage,
  кадрирование под экран, экспорт в Photos.
- **Icon Studio** — импорт изображения, рендер предпросмотра в нескольких размерах, экспорт PNG-сета
  в Photos. Честно показано предупреждение, что установка системной иконки сторонним приложением
  на iOS невозможна.
- **Font Studio** — список системных шрифтов, импорт .ttf/.otf через `CTFontManagerRegisterGraphicsFont`,
  предпросмотр текста. Предупреждение о невозможности замены системного шрифта.
- **Interface Studio** — Black/White тема, скругления, размер текста, прозрачность, анимации —
  применяются живьём ко всему приложению через `AppSettingsStore`.
- **Widget Studio + реальный Widget Extension** — таргет `ShosFruitsWidgetExtension` на WidgetKit,
  часы/дата, стиль настраивается в приложении и передаётся через App Group.
- **Device Lab** — Device Information (модель, iOS, память, батарея), Storage Analyzer (список
  файлов `Documents`, поиск, сортировка, размеры), System Diagnostics (проверка доступа к Documents,
  свободного места, App Group, папки бэкапов).
- **File Manager** — просмотр/навигация по папкам, создание папок, импорт файлов через
  `UIDocumentPicker`, удаление, Quick Look предпросмотр.
- **Backup Center** — экспорт/импорт настроек приложения в JSON, история бэкапов, восстановление.
- **Advanced Utilities (10 из 18 из списка)** — QR Generator, QR Scanner (VisionKit), Base64,
  JSON Formatter, UUID Generator, Hash Calculator (SHA-256/384/512/MD5, CryptoKit), Unit Converter,
  Color Picker, Date Calculator, Regex Tester.
- **Plugin System** — реестр встроенных модулей с включением/выключением и разрешениями. Честно
  объяснено ограничение: iOS не позволяет грузить произвольный сторонний код в рантайме без
  пересборки — поэтому это не "магазин плагинов", а управление встроенными модулями.
- **Settings** — Appearance, Modules, Backup, Diagnostics, About (версия/сборка/разработчик).
- **Сборка** — `project.yml` (XcodeGen) на два таргета (app + widget extension), entitlements,
  Info.plist-свойства, `.github/workflows/build.yml` с unsigned- и signed-путями.

## Не реализовано / сознательно исключено

- **HotD0g-интеграция** — не реализована намеренно. Технически это не SDK, а активная неисправленная
  (0-day) уязвимость sandbox escape в iOS 15–27.3 RC. Подробности и причина — в
  `Sources/ShosFruits/Integrations/HotD0g/README.md`.
- **Оставшиеся 8 утилит из раздела Advanced Utilities** (Image Metadata Viewer, Image Compressor,
  File Hash Checker как отдельный от Hash Calculator инструмент, Network Information, Clipboard
  Utilities, Archive Inspector, Text Diff, ZIP-работа в File Manager) — не реализованы, чтобы не
  плодить пустые "Coming Soon"-экраны. Могу добавить любой из них по запросу.
- **Application Observatory** (список сторонних приложений через публичные API) — iOS с iOS 9+ не
  предоставляет такого публичного API для App Store-приложений в принципе; honest-реализация здесь
  невозможна без privateAPI/jailbreak, поэтому раздел не включён в Dashboard/DeviceLab.
- **AppIcon** — placeholder-слот без картинки, нужно подставить реальный PNG перед публикацией.
- **Фактическая компиляция** — код не прогонялся через реальный `xcodebuild`/Xcode локально (в этом
  окружении нет macOS). Первый прогон в GitHub Actions (18.12.2026) нашёл реальную ошибку: везде
  использовался `.onChange(of:) { oldValue, newValue in }` — двухпараметрический API iOS 17+, а
  deployment target проекта 16.0. Заменено на однопараметрический `.onChange(of:) { newValue in }`
  во всех 9 местах. Если при следующей сборке всплывёт что-то ещё — присылайте лог, поправлю.
- **Тесты (раздел 15 исходного ТЗ)** — не писались в этом проходе. Могу добавить XCTest-таргет и
  базовые юнит-тесты (ImageFilterEngine, HashService, UnitConverter-логика, BackupService) отдельным
  шагом.

## Ограничения, подтверждённые на уровне платформы iOS (не баг, а честная рамка возможностей)

- Сторонние приложения не могут программно установить системные обои/иконку/шрифт — только
  подготовить файл и направить пользователя в системный UI (Photos → «Сделать обоями» и т.п.).
- Полный доступ к системному хранилищу или к файлам других приложений недоступен без privateAPI —
  Storage Analyzer и File Manager честно ограничены песочницей самого ShosFruits.
- Динамическая загрузка стороннего кода в работающее iOS-приложение не поддерживается системой —
  Plugin System реализован как управление встроенными модулями, а не как рантайм-загрузчик `.plugin`.
