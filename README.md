# Road Construction Monitoring Dashboard

Flutter (Material 3) app to monitor road construction projects across
districts and compare contractor performance. No login needed. Data comes
from local JSON files bundled with the app.

## How to run

```bash
flutter pub get
flutter run
```

Built with Flutter 3.x / Dart 3.

## Folder structure

```
lib/
  main.dart              -> app entry point, sets up providers and router
  models/                -> Project, Notification, MonthlyProgress classes
  services/
    data_service.dart    -> reads the local JSON files
  providers/
    project_provider.dart -> holds all project data, filters, search, sort
    theme_provider.dart    -> light/dark mode switch
  routes/
    app_router.dart      -> go_router routes
  screens/                -> one screen per file
  widgets/                -> small reusable widgets (cards, progress bars, etc)
  utils/
    app_theme.dart       -> Material 3 theme + status colors
    formatters.dart      -> date/currency formatting helpers
assets/data/
  projects.json
  notifications.json
  monthly_progress.json
```

## State management

Used `provider` package. One main `ProjectProvider` holds the project list,
notifications, filters, search text and sort option. Screens just watch it
with `context.watch<ProjectProvider>()`.

There's a small second `ThemeProvider` just for the dark mode toggle.

## Screens

1. Dashboard - summary cards, overall progress, authority-wise progress, recent activity
2. Projects - search, filter (district/authority/status), sort, list/grid of projects
3. Project Details - info, stage progress bars, timeline, materials used
4. Compare Projects - pick 2 projects and compare progress, budget, contractor, delay, length
5. Authority Performance - cards per authority, tap to see that authority's projects
6. Analytics - pie chart (status), bar chart (authority progress), line chart (monthly trend)
7. Notifications - list with unread dot, pull to refresh, tap to mark read

## Bonus features done

- Dark mode toggle
- Pull to refresh
- Basic skeleton loading while data loads
- Debounced search on Projects screen (350ms)
- Data is bundled as JSON so it works offline already

## Not done

- PDF export (skipped as per assessment instructions)
- Real API integration - not needed for this assessment, but `DataService`
  is written so only that one file would need to change if a real API is
  added later (dio/http instead of reading from assets).
