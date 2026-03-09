# Mini TaskHub – Personal Task Tracker

A beautiful, minimal task management app built with **Flutter** and **Supabase** as part of an internship assignment.

| Feature | Tech |
|---|---|
| Framework | Flutter 3.35 |
| Backend | Supabase (Auth + PostgreSQL) |
| State Management | Provider |
| Typography | Google Fonts (Poppins) |

---

## Features

- **Email/Password Authentication** – Sign up, log in, log out via Supabase GoTrue
- **Task Dashboard** – View all tasks with status (pending / completed)
- **Add Tasks** – Create tasks via a clean bottom sheet
- **Edit Tasks** – Update task titles inline
- **Toggle Completion** – Animated checkbox to mark tasks done
- **Delete Tasks** – Swipe-to-delete or tap the delete icon
- **Stats Overview** – See total, completed, and pending counts at a glance
- **Dark Theme** – Rich dark navy + gold accent design
- **Animations** – Fade/slide page transitions, staggered list, animated checkboxes

---

## Project Structure

```
lib/
├── main.dart                      # Entry point, Supabase init, Provider setup
├── app/
│   ├── colors.dart                # Color palette constants
│   ├── theme.dart                 # ThemeData configuration
│   └── routes.dart                # Named routes & page transitions
├── auth/
│   ├── login_screen.dart          # Login UI
│   ├── signup_screen.dart         # Sign-up UI
│   └── auth_service.dart          # Supabase auth wrapper
├── dashboard/
│   ├── dashboard_screen.dart      # Main task list screen
│   ├── task_tile.dart             # Reusable task card widget
│   └── task_model.dart            # Task data model
├── providers/
│   ├── auth_provider.dart         # Auth state (ChangeNotifier)
│   ├── task_provider.dart         # Task CRUD state (ChangeNotifier)
│   └── theme_provider.dart        # Light/dark mode toggle
├── services/
│   └── supabase_service.dart      # Supabase client singleton
├── utils/
│   └── validators.dart            # Form validators
└── widgets/
    ├── app_button.dart            # Reusable button
    ├── app_text_field.dart        # Reusable text field
    └── loading_overlay.dart       # Loading overlay
```

---

## Setup Instructions

### Prerequisites
- Flutter SDK (3.x)
- A Supabase account ([supabase.com](https://supabase.com))

### 1. Clone the repo
```bash
git clone https://github.com/YOUR_USERNAME/mini-taskhub.git
cd mini-taskhub
```

### 2. Install dependencies
```bash
flutter pub get
```

### 3. Set up Supabase

1. Create a new project at [supabase.com](https://supabase.com)
2. Go to **SQL Editor** and run:

```sql
CREATE TABLE tasks (
  id           UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id      UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  title        TEXT NOT NULL,
  is_completed BOOLEAN DEFAULT FALSE NOT NULL,
  created_at   TIMESTAMPTZ DEFAULT now() NOT NULL
);

-- Enable Row Level Security
ALTER TABLE tasks ENABLE ROW LEVEL SECURITY;

-- Allow users to manage their own tasks only
CREATE POLICY "Users can manage own tasks"
  ON tasks FOR ALL
  USING (auth.uid() = user_id);
```

3. Go to **Settings → API** and copy your **Project URL** and **anon public key**.

### 4. Configure environment variables

Copy the example env file and fill in your values:
```bash
cp .env.example .env
```

Edit `.env`:
```
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key-here
```

### 5. Run the app
```bash
flutter run
```

---

## Tests

Run the model serialization tests:
```bash
flutter test test/task_model_test.dart
```

---

## Hot Reload vs Hot Restart

| | Hot Reload | Hot Restart |
|---|---|---|
| **Speed** | Sub-second | A few seconds |
| **State** | Preserves app state | Resets all state |
| **What it does** | Injects updated source code into the running Dart VM | Restarts the Dart VM completely, re-running `main()` |
| **When to use** | UI tweaks, widget changes, layout adjustments | After changing `initState`, global variables, static fields, or adding new dependencies |
| **Shortcut** | `r` in terminal / ⚡ in IDE | `R` in terminal / ⟲ in IDE |

**Rule of thumb:** If your change doesn't show up with hot reload, try hot restart. If it still doesn't work, do a full restart of the app.

---

## State Management

This project uses **Provider** with `ChangeNotifier`:
- `AuthProvider` – Manages auth state and listens to Supabase auth changes
- `TaskProvider` – Handles task CRUD with optimistic updates

---

## License

MIT
