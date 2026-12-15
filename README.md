# To-Do Speak (Flutter)

A to-do app you can **talk to**. Hold the mic button and say what you need to do, in Arabic or English, and the app turns your speech into clean, scheduled tasks with a title, description, dates, priority, category and subtasks.

Tasks are stored on the device with SQLite and reminders are local notifications, so the app works offline. The only network call is the optional voice-to-task step, which uses an AI model through [OpenRouter](https://openrouter.ai).

## Features

### Voice to tasks
- **Hold the mic button to talk, release to create.** One recording can produce several tasks.
- **Arabic / English toggle** on the mic button (speech recognition uses the device's `ar-EG` or `en-US` engine).
- It also fixes speech-recognition mistakes, splits separate activities into separate tasks, and picks a priority and a category.
- Tasks whose start time has already passed are skipped, and you get a message saying how many were skipped.

### Tasks
- Add, edit and delete tasks: title (required), description, start and end date/time, priority, category.
- **Priority:** low / medium / high. **Category:** work, personal, health, home, shopping, others.
- **Subtasks checklist.** A task can only be completed once all its subtasks are done.
- Task status is calculated from its dates: upcoming, ongoing or ended.
- Form validation (empty title, end before start) and a delete confirmation dialog.

### Home screen
- Tasks are **grouped by date**: Overdue, Today, Tomorrow, Upcoming, Earlier, No date.
- **Search** by title or description.
- **Filter sheet** (opens from the bottom): filter by priority and category, and sort by priority. Categories with no tasks are hidden.
- Status filter: All / Pending / Completed, with a progress card.
- Empty and error states, snackbar feedback.
- **Light and dark theme** with a toggle in the header.

### Reminders
- A local notification **30 minutes before** the task's start time (or its deadline, when it has no start).
- If that moment has already passed, the notification fires at the task time instead.
- Tasks with a date but no time are reminded at 9:00 AM that day.
- Reminders are rescheduled when a task is edited and cancelled when it is completed or deleted.

## Tech stack

| Purpose | Package |
|---|---|
| State management | `flutter_bloc` (Cubit) |
| Local database | `sqflite`, `path` |
| Notifications | `flutter_local_notifications`, `timezone` |
| Speech to text | `speech_to_text` |
| AI requests | `dio` (OpenRouter chat completions, JSON output) |
| Config / secrets | `flutter_dotenv` |
| UI | `flutter_screenutil`, `percent_indicator` |
| Date / time | `intl`, `date_field` |

## Architecture

The project is organised by feature.

```
lib/
├── main.dart
├── core/
│   ├── constants/      # layout values, user-facing messages
│   ├── data/           # TaskRepository (SQLite)
│   ├── models/         # TaskModel, SubTask, enums
│   ├── services/       # NotificationService
│   ├── theme/          # palette, theme, typography, ThemeCubit
│   ├── utils/          # AI prompt, date buckets, formats, validation
│   └── widgets/        # shared widgets
└── features/
    ├── home/           # HomeCubit (filters, search, grouping) + home UI
    ├── tasks/          # TasksCubit, task form, task details, subtasks
    └── voice/          # SpeechService, AiService, TaskParser, VoiceCubit, mic button
```

The UI never touches the database or the network directly:

```
UI ──► TasksCubit ──► TaskRepository (SQLite)
          │      └──► NotificationService
          └── emit(State) ──► UI
```

### How the voice flow works

```
Hold mic ─► SpeechService (speech_to_text)
        ─► release ─► text
        ─► VoiceTaskExtractor ─► AiService (OpenRouter) with a date-aware prompt
        ─► TaskParser (JSON ─► TaskModel, validates dates)
        ─► TasksCubit.addTasks ─► SQLite + notifications
```

A task's SQLite `id` is also its notification id, which is how its reminder is updated or cancelled.

## Getting started

Requirements: Flutter SDK (stable, Dart `^3.10.4`), Android Studio or Xcode, and a device or emulator.

```bash
git clone https://github.com/basmaali2124-collab/-my_todo.git
cd -my_todo
flutter pub get
```

### Configure the AI key (needed for voice)

Create a `.env` file in the project root. It is git-ignored and is loaded as an asset at startup.

```env
OPENROUTER_API_KEY=your_openrouter_key
# Optional. Defaults to google/gemma-4-31b-it
OPENROUTER_MODEL=google/gemma-4-31b-it
```

Without a key the app still works as a normal to-do app, and the mic shows an "AI is not configured" message.

Then run:

```bash
flutter run
```

### Android notes
- Permissions used: notifications (Android 13+), exact alarms, microphone, internet.
- Exact alarms may need "Alarms & reminders" enabled in system settings; otherwise reminders may arrive slightly late.
- Core library desugaring is enabled in `android/app/build.gradle.kts` (required by `flutter_local_notifications`).
- Arabic speech recognition depends on the device's speech engine and language pack.

### iOS notes
Run `cd ios && pod install` once, then `flutter run`. Allow notifications and microphone / speech recognition when prompted.

## Privacy

Tasks stay on your device. When you use voice, the recognised text is sent to OpenRouter (and the model provider) to be converted into tasks. Speech recognition itself is done by your device's speech engine.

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