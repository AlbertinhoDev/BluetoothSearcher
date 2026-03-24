# BluetoothAndLan

`BluetoothAndLan` — iOS-приложение на SwiftUI. Сейчас проект сосредоточен на Bluetooth-сценарии: симулирует поиск устройств, подключение и отключение, обновление RSSI и сохранение истории сканирования в Core Data.

Репозиторий хорошо подходит как небольшой архитектурный pet-project: UI разделён на экраны и coordinators, бизнес-логика вынесена в use case, а инфраструктурные детали изолированы в repositories и data sources.

## Что Уже Реализовано

- вкладка Bluetooth со списком устройств
- прогресс сканирования с таймаутом 15 секунд
- mock-поиск устройств через `AsyncStream`
- симуляция подключения и отключения
- периодические обновления RSSI для подключённых устройств
- экран деталей устройства через `sheet`
- сохранение найденных устройств в Core Data
- tab bar с отдельной вкладкой Wi‑Fi

## Текущее Состояние Проекта

Важно: приложение пока не использует реальные `CoreBluetooth` или LAN API.

- Bluetooth сейчас работает через `MockBluetoothRepository`
- экран Wi‑Fi пока остаётся заглушкой (`WiFiScreen`)
- кнопка `History` печатает сохранённые записи Core Data в консоль Xcode, а не открывает отдельный экран истории
- в репозитории пока нет test target
- внешние зависимости не подключены

Так как Bluetooth-сценарий замокан, приложению пока не нужны реальные permission-строки для Bluetooth в `Info.plist`. Если заменить mock-репозиторий на реальную реализацию, нужно будет добавить системные разрешения.

## Стек

- Swift 5
- SwiftUI
- Combine
- Core Data
- обычный Xcode project без Swift Package Manager, CocoaPods и Carthage

## Архитектура

Проект использует слоистую структуру, близкую к Clean Architecture:

- `App` и `AppCoordinator`: точка входа и корневая навигация
- `Navigation`: router, global flow factory и координация потоков
- `Flows`: сборка экранов, tab bar, фабрики экранов и view models
- `Core/BluetoothService`: доменные сущности Bluetooth, протоколы, use case и repository
- `Core/CoreData`: сущности Core Data, маппинг, repository, use case и persistence-слой

Основные зависимости собираются в `AssemblyMainScreens.swift`. Сейчас composition root инжектит:

- `MockBluetoothRepository` в Bluetooth use case
- `CoreDataManager` и `DeviceRepositoryImplement` в Core Data use case

Это упрощает развитие проекта: например, реальный Bluetooth-сервис можно добавить заменой repository на уровне assembly, не переписывая экран.

## Структура Проекта

```text
BluetoothAndLan/
├── App/
├── AppCoordinator/
├── Core/
│   ├── BluetoothService/
│   └── CoreData/
├── Flows/
│   ├── Screens/
│   └── ...
└── Navigation/
```

## Как Работает Bluetooth Flow

1. Приложение стартует из `BluetothAndLanApp` и открывает `AppCoordinator`.
2. `GlobalFlowFactory` собирает основной flow.
3. `MainFlowCoordinator` показывает `TabView` с вкладками Bluetooth и Wi‑Fi.
4. Для Bluetooth-вкладки создаётся `ViewModel` через `AssemblyMainScreens`.
5. Когда пользователь включает toggle Bluetooth, view model запускает сканирование.
6. `MockBluetoothRepository` отдаёт mock-устройства через `AsyncStream`.
7. Каждое найденное устройство добавляется в список и сохраняется в Core Data.
8. При подключении к устройству приложение симулирует задержку и запускает обновления RSSI.

## Требования

- macOS с установленным Xcode
- схема проекта: `BluetoothAndLan`
- текущий deployment target в проекте: `iOS 18.6`

Примечание: точка входа приложения помечена как `@available(iOS 16.0, *)`, но текущие Xcode-настройки target в `project.pbxproj` выставлены на `iOS 18.6`. Если нужна поддержка более старых версий iOS, стоит отдельно понизить deployment target и заново проверить проект.

## Запуск В Xcode

1. Открой `BluetoothAndLan.xcodeproj`
2. Выбери схему `BluetoothAndLan`
3. Выбери iPhone simulator или устройство
4. Запусти приложение через `Cmd + R`

## Сборка Из Терминала

```bash
xcodebuild -project BluetoothAndLan.xcodeproj \
  -scheme BluetoothAndLan \
  -destination 'generic/platform=iOS' \
  -derivedDataPath /tmp/BluetoothAndLanDerived \
  build CODE_SIGNING_ALLOWED=NO
```

В текущем окружении CLI-проверка сборки была частичной: `xcodebuild` дошёл до этапов сборки проекта, но компиляция asset catalog завершилась ошибкой, потому что песочница не предоставила simulator runtimes для `actool`. На обычной локальной машине с полноценным Xcode проект нужно запускать напрямую из Xcode.

## Хранение Данных

История сканирования хранится в Core Data через модель `BluetoothDataBase`.

Что сохраняется:

- `name`
- `uuid`
- дата обнаружения

Persistence-цепочка сейчас проходит через:

- `PersistentController`
- `CoreDataManager`
- `DeviceRepositoryImplement`
- `CreateDeviceUseCaseImplement`
- `FetchDeviceUseCaseImplement`

## Идеи Для Развития

- заменить `MockBluetoothRepository` на реальную реализацию через `CoreBluetooth`
- добавить реальный LAN/local network модуль для вкладки Wi‑Fi
- сделать отдельный экран истории вместо вывода в консоль
- добавить фильтрацию дубликатов перед сохранением устройств
- покрыть use case и view model unit-тестами
- добавить нормальную обработку ошибок при `save` и `fetch` в Core Data
- доработать локализацию и UI

## Примечания

- В репозитории уже есть пользовательские изменения в Xcode project-файлах. Этот README добавлен без отката этих изменений.
- Точка входа приложения сейчас называется `BluetothAndLanApp` — похоже, это опечатка в исходниках, но на описание README она не влияет.
