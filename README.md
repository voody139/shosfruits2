# ShosFruits

iOS-приложение для персонализации и обслуживания iPhone. Swift + SwiftUI, темы Black / White
с Liquid Glass поверхностями, сборка через XcodeGen + GitHub Actions.

Разработчик: t.me/voodynn

Подробности по сборке — в [BUILD.md](BUILD.md).
Статус реализации по модулям — в [STATUS.md](STATUS.md).

## Структура

```
Sources/
  ShosFruits/        — основное приложение (таргет ShosFruits)
  ShosFruitsWidget/   — виджет (таргет ShosFruitsWidgetExtension)
  Shared/             — код, общий для приложения и виджета
Resources/
  Assets.xcassets/
project.yml           — спецификация проекта для XcodeGen
.github/workflows/     — сборка IPA в GitHub Actions
```

Проект использует [XcodeGen](https://github.com/yonaskolb/XcodeGen): файл `.xcodeproj` не хранится
в репозитории и генерируется из `project.yml` перед сборкой — и локально, и в CI.
