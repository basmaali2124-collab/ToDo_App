# To-Do (Flutter)

A to-do app you can **talk to**. Hold the mic, say what you need to do in **Arabic or English**, and your speech becomes scheduled tasks. Tasks are stored **locally** (SQLite) with local reminders, so it works offline; only the optional voice feature needs a connection.

## Features

- **Voice:** hold to talk, release to create one or more tasks, with priority and category picked for you. Tasks whose start time has passed are skipped.
- **Tasks:** add, edit and delete, with description, start / end date and time, priority, category and a subtasks checklist (all must be done to complete a task).
- **Home:** tasks grouped by date, search, filter by priority / category / status, sort by priority, progress card, light and dark themes.
- **Reminders:** 30 minutes before the start time or deadline (at the task time if that has passed), or 9:00 AM for tasks with no time.

## Tech stack

`flutter_bloc` (Cubit) · `sqflite` · `flutter_local_notifications` · `timezone` · `speech_to_text` · `dio` (OpenRouter) · `flutter_dotenv` · `flutter_screenutil` · `percent_indicator` · `intl` · `date_field`

## Architecture

Organised by feature. The UI never touches the database or network directly.

```
lib/
├── core/        # constants, data, models, services, theme, utils, shared widgets
└── features/    # home, tasks, voice
```

```
UI ──► Cubit ──► Repository (SQLite) + NotificationService
Voice ──► SpeechService ──► AiService ──► TaskParser ──► TasksCubit
```

## Getting started

Requires Flutter (Dart `^3.10.4`).

```bash
git clone https://github.com/basmaali2124-collab/-my_todo.git
cd ./-my_todo
flutter pub get
```

Create a `.env` file in the project root:

```env
OPENROUTER_API_KEY=your_openrouter_key
# Optional. Defaults to google/gemma-4-31b-it
OPENROUTER_MODEL=google/gemma-4-31b-it
```

Without a key, the app works as a normal to-do app. Then run `flutter run`.

- **Android:** enable "Alarms & reminders" in system settings if reminders arrive late.
- **iOS:** run `cd ios && pod install` once before `flutter run`.

> **Privacy:** tasks stay on your device. With voice, the recognised text is sent to OpenRouter and the model provider.

## Screenshots

| Home | Search | Add Task |
| ---- | ------ | -------- |
| ![Home](screen_shot/home.jpg) | ![Search](screen_shot/search.jpg) | ![Add Task](screen_shot/add.jpg) |

| Record | Details | Edit Task |
| ------ | ------- | --------- |
| ![Record](screen_shot/record.jpg) | ![Details](screen_shot/details.jpg) | ![Edit](screen_shot/edit.jpg) |

| Notification | Delete Dialog | Empty State |
| ------------ | ------------- | ----------- |
| ![Notification](screen_shot/notification.jpg) | ![Delete](screen_shot/delete.jpg) | ![Empty](screen_shot/empty.jpg) |

**Screen Recording:** [🎬 Watch Demo](https://drive.google.com/file/d/1d0t383WJ3OqHltrnQF7oHwmYHFlJWZ5s/view?usp=drive_link)

## Author

Basma Ali
