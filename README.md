# Family Helper

Minimalist iOS app for monthly budgeting with receipt scanning, automatic expense categorization, and clear day-to-day spending control.

Язык / Language:
- [English](#english)
- [Русский](#русский)

---

## English

### Why this app

`Family Helper` helps answer one practical question every day:

`How much can I still spend today without breaking my monthly plan?`

Core flow:
1. Set monthly budget in onboarding.
2. Track manual expenses or scan receipts.
3. See live daily limit, overspend state, and monthly progress.

### Features

- Monthly budget setup with quick presets.
- Home dashboard with:
  - `Today you can spend` limit.
  - Overspend state (`Daily target exceeded`).
  - Monthly usage progress.
  - 7-day mini chart.
- Anti-crisis planner with 3 recovery strategies (`soft`, `strict`, `combo`) when overspend is detected.
- Manual expense creation (`amount`, `category`, `note`).
- Receipt scan from camera (QR).
- Receipt parsing pipeline:
  - Local QR parser.
  - Local text parser (fallback for raw text payload).
  - Optional remote enrichment via APIs.
- Expense details screen for scanned receipts:
  - Merchant, place/address, items, VAT, fiscal fields.
- Auto-categorization for scanned receipts (Groceries/Dining/Transport/Home/Other).
- Settings screen with:
  - Theme (`System`, `Light`, `Dark`).
  - Budget edit sheet (`amount`, `currency`, `month start`).
  - Start-over options (`Reconfigure budget`, `Clean current month`).
- Localization: English + Russian.

### Tech Stack

- `SwiftUI`
- `SwiftData`
- `AVFoundation` (camera + QR metadata scanning)
- `Foundation` networking (`URLSession`)
- `Swift Testing` (unit tests)

### Architecture

Project is split into layers to keep business logic out of large views:

- `App/`
  - Composition root (`AppContainer`), app flow, root routing.
- `Domain/`
  - Pure business logic:
    - Budget calculations (`BudgetSummary`)
    - Receipt parsers (`ReceiptQRParser`, `ReceiptTextParser`)
    - Use cases (`BudgetUseCases`, `ReceiptParsingUseCase`)
    - Category classifier (`ReceiptCategoryClassifier`)
    - Repository contracts
- `Data/`
  - SwiftData persistence and remote repositories:
    - `SwiftDataBudgetRepository`
    - `ProverkaChekaReceiptDetailsRepository`
    - `FNSReceiptDetailsRepository`
    - Guarded repository wrapper for VPN/TLS edge cases
- `Features/`
  - UI and feature modules:
    - `Onboarding`
    - `Home`
    - `Expenses`
    - `Scanner`
    - `Settings`
- `Core/`
  - Design system and shared formatting utilities.

### Receipt Parsing Flow

```mermaid
flowchart TD
  A["Camera scan (QR payload)"] --> B["ReceiptParsingUseCase"]
  B --> C["Local QR parse"]
  B --> D["Local text parse (if raw text available)"]
  C --> E{"Remote APIs configured?"}
  E -->|No| F["Use local parsed data"]
  E -->|Yes| G["Try remote enrichment"]
  G --> H["ProverkaCheka / FNS repositories"]
  H --> I{"Success?"}
  I -->|Yes| J["Merge enriched data"]
  I -->|No| F
  J --> K["BudgetUseCases.addExpense(from:)"]
  F --> K
  K --> L["SwiftData Expense"]
```

Notes:
- QR itself usually contains short fields only (`t,s,fn,i,fp,n`).
- Full itemized receipt data typically comes from remote API response.
- If remote call is unavailable, app still saves expense from local parsed data.

### Auto-categorization

Scanned receipts are categorized via `ReceiptCategoryClassifier` based on merchant/place/items keywords.

Examples:
- `Ашан`, `ВкусВилл`, `Перекресток` -> `Groceries`
- `АЗС`, `бензин`, `taxi` -> `Transport`
- `кафе`, `coffee`, `restaurant` -> `Dining`

Unknown merchants fallback to `Other`.

### Project Setup

#### Requirements

- Xcode with iOS Simulator support
- Swift 5

#### Run

1. Open `./Family Helper.xcodeproj`
2. Select scheme `Family Helper`
3. Run on simulator/device

### Remote Receipt APIs (Optional)

If env vars are not set, app works in local parsing mode only.

Configure in Xcode scheme:
`Product -> Scheme -> Edit Scheme -> Run -> Arguments -> Environment Variables`

Supported variables:

- `PROVERKACHEKA_API_TOKEN` (required for ProverkaCheka)
- `PROVERKACHEKA_API_URL` (optional, default: `https://proverkacheka.com/api/v1/check/get`)
- `FNS_RECEIPT_PHONE` (required for FNS)
- `FNS_RECEIPT_PASSWORD` (required for FNS)
- `FNS_RECEIPT_DEVICE_OS` (optional, default: `iOS`)
- `FNS_RECEIPT_BASE_URL` (optional, default: `https://proverkacheka.nalog.ru:9999`)

### VPN / TLS behavior

Remote receipt calls are wrapped by access guard logic:

- Policy: block only on real TLS failure under tunnel/proxy conditions.
- If TLS fails while VPN/proxy filtering is detected, app:
  - falls back to local parsed data,
  - shows a warning alert,
  - does not crash the flow.

### Testing

Run all tests from terminal:

```bash
xcodebuild -scheme "Family Helper" -project "./Family Helper.xcodeproj" -destination "platform=iOS Simulator,name=iPhone 16" test
```

Note: if `iPhone 16` is unavailable, replace with any simulator name installed in your Xcode.

Current unit tests cover:
- budget summary edge cases,
- QR/text parser behavior,
- remote-merge behavior,
- guard warning propagation,
- receipt category classification.

### Security Note

Do not commit real API credentials to git history.

Recommended:
- keep secrets in local scheme only,
- or move them to local `.xcconfig`/CI secrets.

### Known Limitation (as of February 23, 2026)

- In Settings -> budget edit sheet, `currency` and `month start` can be changed in UI preview but are not yet persisted to storage. Currently only the budget amount is saved.

### Roadmap

- OCR-based full receipt text scanning when QR is missing (Vision/DataScanner integration).
- Better merchant normalization and smarter category model.
- Persist `currency` and `month start` edits from Settings budget sheet.
- Import/export and analytics improvements.

---

## Русский

### Зачем это приложение

`Family Helper` отвечает на главный ежедневный вопрос:

`Сколько я еще могу потратить сегодня, чтобы не выйти за рамки месячного бюджета?`

Базовый сценарий:
1. Задать месячный бюджет в онбординге.
2. Добавлять расходы вручную или через скан чека.
3. Видеть актуальный дневной лимит и прогресс по месяцу.

### Возможности

- Настройка месячного бюджета с быстрыми пресетами.
- Главный экран с:
  - лимитом `Today you can spend`,
  - состоянием перерасхода (`Daily target exceeded`),
  - прогрессом по месячному бюджету,
  - мини-графиком за 7 дней.
- Антикризисный планировщик с 3 стратегиями (`soft`, `strict`, `combo`) при перерасходе.
- Ручное добавление расхода (`сумма`, `категория`, `заметка`).
- Сканирование QR с чека через камеру.
- Пайплайн парсинга чеков:
  - локальный QR-парсер,
  - локальный текстовый парсер (fallback),
  - удаленное обогащение чека через API (опционально).
- Экран деталей расхода из чека:
  - магазин/место/адрес, позиции, НДС, фискальные поля.
- Автокатегоризация расходов из чеков.
- Экран настроек:
  - тема (`Системная`, `Светлая`, `Темная`),
  - редактирование бюджета (`сумма`, `валюта`, `начало месяца`),
  - опции "Начать заново" (`Перенастроить бюджет`, `Начать чистый месяц`).
- Локализация: русский и английский.

### Технологии

- `SwiftUI`
- `SwiftData`
- `AVFoundation` (камера и скан QR)
- `Foundation` (`URLSession`)
- `Swift Testing` (unit-тесты)

### Архитектура

Структура разделена по слоям, чтобы бизнес-логика не жила во `View`:

- `App/`
  - композиция зависимостей (`AppContainer`), root flow, routing.
- `Domain/`
  - чистая бизнес-логика:
    - расчеты бюджета (`BudgetSummary`),
    - парсеры чеков (`ReceiptQRParser`, `ReceiptTextParser`),
    - use case'ы (`BudgetUseCases`, `ReceiptParsingUseCase`),
    - классификатор категорий (`ReceiptCategoryClassifier`),
    - контракты репозиториев.
- `Data/`
  - персистентность и внешние источники:
    - `SwiftDataBudgetRepository`
    - `ProverkaChekaReceiptDetailsRepository`
    - `FNSReceiptDetailsRepository`
    - guarded-обертка для обработки VPN/TLS кейсов.
- `Features/`
  - UI модули:
    - `Onboarding`
    - `Home`
    - `Expenses`
    - `Scanner`
    - `Settings`
- `Core/`
  - дизайн-система и общие утилиты форматирования.

### Поток парсинга чека

```mermaid
flowchart TD
  A["Скан QR в камере"] --> B["ReceiptParsingUseCase"]
  B --> C["Локальный QR parse"]
  B --> D["Локальный text parse (fallback)"]
  C --> E{"Настроены API?"}
  E -->|Нет| F["Сохраняем локальные данные"]
  E -->|Да| G["Пробуем remote enrichment"]
  G --> H["ProverkaCheka / FNS"]
  H --> I{"Успех?"}
  I -->|Да| J["Merge enriched данных"]
  I -->|Нет| F
  J --> K["BudgetUseCases.addExpense(from:)"]
  F --> K
  K --> L["Сохранение в SwiftData"]
```

Важно:
- В QR обычно только короткий набор полей (`t,s,fn,i,fp,n`).
- Полные позиции/НДС/адрес чаще приходят только из API.
- Если API недоступно, расход все равно добавляется по локально распарсенным данным.

### Автокатегоризация

Категория для отсканированного чека вычисляется по merchant/place/items через `ReceiptCategoryClassifier`.

Примеры:
- `Ашан`, `ВкусВилл`, `Перекресток` -> `Groceries`
- `АЗС`, `бензин`, `taxi` -> `Transport`
- `кафе`, `coffee`, `restaurant` -> `Dining`

Если совпадений нет, используется `Other`.

### Запуск проекта

#### Требования

- Xcode с iOS Simulator
- Swift 5

#### Старт

1. Открыть `./Family Helper.xcodeproj`
2. Выбрать схему `Family Helper`
3. Запустить на симуляторе или устройстве

### Настройка API чеков (опционально)

Если переменные окружения не заданы, приложение работает только в локальном режиме парсинга.

Где задать:
`Product -> Scheme -> Edit Scheme -> Run -> Arguments -> Environment Variables`

Поддерживаемые переменные:

- `PROVERKACHEKA_API_TOKEN` (обязательно для ProverkaCheka)
- `PROVERKACHEKA_API_URL` (опционально, по умолчанию `https://proverkacheka.com/api/v1/check/get`)
- `FNS_RECEIPT_PHONE` (обязательно для FNS)
- `FNS_RECEIPT_PASSWORD` (обязательно для FNS)
- `FNS_RECEIPT_DEVICE_OS` (опционально, по умолчанию `iOS`)
- `FNS_RECEIPT_BASE_URL` (опционально, по умолчанию `https://proverkacheka.nalog.ru:9999`)

### Поведение при VPN/TLS

Удаленные запросы защищены guard-логикой:

- Политика: блокировать только при реальной TLS-ошибке в условиях tunnel/proxy.
- При такой ошибке приложение:
  - показывает предупреждение,
  - откатывается на локальные данные,
  - не ломает пользовательский flow.

### Тесты

Запуск всех тестов:

```bash
xcodebuild -scheme "Family Helper" -project "./Family Helper.xcodeproj" -destination "platform=iOS Simulator,name=iPhone 16" test
```

Примечание: если `iPhone 16` недоступен, подставьте любой симулятор, установленный в вашем Xcode.

Покрытые сценарии:
- расчеты дневного/месячного бюджета,
- парсинг QR и текста,
- merge локальных и remote-данных,
- обработка guard warning,
- автокатегоризация чеков.

### Безопасность

Не храните реальные API-ключи в git.

Рекомендуется:
- хранить секреты только в локальной схеме,
- или вынести в локальный `.xcconfig`/CI secrets.

### Текущее ограничение (по состоянию на 23 февраля 2026)

- В экране Settings в шите редактирования бюджета поля `валюта` и `начало месяца` меняются в UI-превью, но пока не сохраняются в хранилище. Сейчас сохраняется только сумма бюджета.

### Roadmap

- OCR-сканирование полного текста чека, если QR отсутствует.
- Улучшение нормализации merchant names и правил категоризации.
- Сохранение изменений `валюты` и `начала месяца` из Settings.
- Расширенная аналитика и import/export данных.
