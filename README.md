# PuzzleBoard

Тренажёр для iPhone с задачами по шахматам, русским и международным шашкам. Сложность шахматных задач подстраивается под каждую тему отдельно. В чате можно спросить, в какие часы вы чаще решаете задачи без подсказок.

<p align="center">
  <img src="docs/PuzzleBoard.gif" width="320" alt="Решение задачи на связку и разбор статистики по часам в чате">
</p>

<details>
<summary><strong>Архитектура</strong></summary>

[CompositionRoot](PuzzleBoard/CompositionRoot.swift) связывает [Domain](Packages/Core/Domain) с [Data](Packages/Core/Data). Вложенность показывает, кто открывает экран, а стрелка — какие задачи экран передаёт через контракты Domain. Data отвечает за SQLite, загрузку каталога, настройки и запросы к ChatGPT.

- [**AppFlow**](PuzzleBoard/Flows/AppFlow) — навигация приложения
  - [Главная](Packages/Presentation/TrainingHome) → [прогресс за неделю](Packages/Core/Domain/Sources/Domain/Services/TrainingDashboardLoading) и [загрузка каталога](Packages/Core/Domain/Sources/Domain/Services/PuzzleCatalogDownloading.swift)
  - [Оформление](Packages/Presentation/Appearance) → [выбор доски и фигур](Packages/Core/Domain/Sources/Domain/Services/BoardAppearanceManaging)
  - [Чат](Packages/Presentation/StatisticsAssistant) → [анализ статистики](Packages/Core/Domain/Sources/Domain/Services/StatisticsAgent) и [проверка доступности серии](Packages/Core/Domain/Sources/Domain/Services/TrainingSetupManaging)
  - [**TrainingFlow**](PuzzleBoard/Flows/AppFlow/TrainingFlow) — общий сценарий для шахмат и шашек
    - [Доска](Packages/Presentation/PuzzlePractice) → [подбор задачи](Packages/Core/Domain/Sources/Domain/Services/TrainingPlan), [проверка ходов](Packages/Core/Domain/Sources/Domain/Models/Puzzle/PuzzleSession.swift) и [учёт результата](Packages/Core/Domain/Sources/Domain/Services/PracticeProgressManaging)
    - [Настройка тренировки](Packages/Presentation/TrainingSetup) → [выбор темы и параметров серии](Packages/Core/Domain/Sources/Domain/Services/TrainingSetupManaging)

</details>
