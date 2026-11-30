# Tapflip

Личное iOS-приложение с карточками для запоминания. Полный план, этапы и их
статус: PLAN.md. План главнее глобальных правил из ~/.claude, правила про
hexagonal и FSD здесь не применяются.

## Сборка и тесты
Из корня репозитория, симулятор iPhone 17 (iOS 26.3):

    xcodebuild -project Tapflip/Tapflip.xcodeproj -scheme Tapflip \
      -destination 'platform=iOS Simulator,name=iPhone 17' \
      -derivedDataPath .derivedData -quiet build

    xcodebuild -project Tapflip/Tapflip.xcodeproj -scheme Tapflip \
      -destination 'platform=iOS Simulator,name=iPhone 17' \
      -derivedDataPath .derivedData -quiet test -parallel-testing-enabled NO \
      -only-testing:TapflipTests

- `-parallel-testing-enabled NO`: иначе xcodebuild на каждый прогон создаёт копию
  симулятора в ~/Library/Developer/XCTestDevices и не удаляет её.
- TapflipUITests не трогать и не запускать.
- .derivedData/ лежит в .gitignore, чтобы сборка из терминала не мешала Xcode.

## Структура
- Tapflip/Tapflip.xcodeproj: проект. project.pbxproj вручную не редактировать
  (исключение: настройки этапа 0). Если файл не попал в сборку, сказать
  пользователю.
- Папки синхронизируемые: файл, созданный в Tapflip/Tapflip/ или
  Tapflip/TapflipTests/, сам попадает в сборку.
- Tapflip/TapflipTests/: юнит-тесты на Swift Testing.
- pormpt и xcode_instruction в корне: заметки пользователя, не менять и не
  удалять.

Внутри Tapflip/Tapflip/:

    App/            TapflipApp.swift, ModelContainer
    Models/         Deck.swift, Card.swift
    Features/
      Decks/        DeckListView
      Study/        StudyView, CardView, StudySession
      CardEditor/   CardEditorView
    Shared/         image downscaling, small reusable views

## Как работать
- Этапы из PLAN.md, строго по одному.
- В конце этапа собрать проект и прогнать юнит-тесты, исправить ошибки
  и предупреждения. Затем коротко по-русски: что сделано и как проверить руками
  в симуляторе. Остановиться.
- «Дальше» от пользователя: этап принят. Отметить его выполненным в PLAN.md,
  сделать git-коммит, начать следующий этап. Без «дальше» не коммитить.
- Сообщение коммита: короткая фраза на английском в повелительном наклонении,
  без упоминаний ИИ и без Co-Authored-By.
- Не добавлять функции, которых нет в плане. Неясно или план противоречит
  себе: спросить, не додумывать.
- Без сторонних библиотек, сети, аналитики и аккаунтов. Подпись Personal Team,
  поэтому никаких capabilities.
- С пользователем по-русски. Код, имена и комментарии в коде на английском.
- Пользователь впервые работает с Xcode и Swift: всё, что нужно сделать руками
  в Xcode, объяснять по шагам.
- Логику без UI (StudySession, валидность карточки, уменьшение изображения)
  писать через TDD. Экраны SwiftUI тестами не покрывать.
- У цели приложения изоляция MainActor по умолчанию, поэтому тесты помечать
  @MainActor. Настройки конкурентности не менять.
- Один публичный тип на файл. Без лишних слоёв, протоколов и DI.
