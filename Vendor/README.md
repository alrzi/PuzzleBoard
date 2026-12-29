# SDK из VoiceBoard

- **Как обновлять**
  - `AgentHarness` и `ChatGPTSignIn` скопированы из `VoiceBoard/Packages` на ревизии `02fa767`. Рабочая папка VoiceBoard им не нужна.
  - Переноси исходники и тесты SDK вместе.
  - В локальном `AgentHarness` параметр `initialHistory` передаёт предыдущие реплики в новую сессию. Результаты старых вызовов инструментов можно пропустить.

- **Как устроен вход**
  - PuzzleBoard управляет регистрацией, сессией и Keychain.
  - Доступ к тарифу зависит от аккаунта и способа распространения приложения.
  - Документация — [Sign in with ChatGPT](https://developers.openai.com/siwc/token-sharing-open-source/sign-in) и [Models and inference](https://developers.openai.com/siwc/token-sharing-open-source/models-and-inference).

- **Как работает диктовка**
  - `VoiceDictation` выделен из `VoiceBoard/Packages/Core/Data/Sources/Data/Dictation`.
  - Перед записью запрашивает разрешения iOS. Выбирает русский или английский по языку приложения.
  - Если устройство поддерживает локальное распознавание, использует его. Иначе обращается к системной службе Apple.
