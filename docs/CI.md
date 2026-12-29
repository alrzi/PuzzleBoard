# Проверка в CI

- **Как подготовить окружение**
  - Выбери Xcode 27.0 через `DEVELOPER_DIR`.
  - Размести SwiftProjectRules в `../../SwiftProjectRules` относительно корня PuzzleBoard.
  - При первом запуске SwiftPM собирает инструмент из его `Package.swift`. Нужен доступ к сети или кеш зависимостей.
  - Кешируй `.build` инструмента по версии Xcode и `Package.resolved`.

- **Как запустить проверку из корня PuzzleBoard**

  ```sh
  mise trust mise.toml
  mise install
  mise exec -- ../../SwiftProjectRules/swift-rules ci .
  ```

- **Что проверяет CI**
  - `ci` сверяет `.xcode-version`, синхронизирует настройки и `Rules/Swift.md`, проверяет примеры и проект.
  - После Bylaws идут SwiftSyntax, манифесты пакетов и SwiftFormat.
  - SwiftLint запускается при сборке приложения.

- **Как запустить отдельно**
  - Изменённые строки — `../../SwiftProjectRules/swift-rules diff .`
  - Производительность — `../../SwiftProjectRules/swift-rules ci . --category Performance`
  - Тесты инструмента — `swift test -c release` из SwiftProjectRules. Условия сборки смотри в его README.
