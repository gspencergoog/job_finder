# Physics Job Explorer

A local-first Flutter Web PWA helping physics undergraduates explore concrete entry-level career tracks, react to real roles, decode hidden work preferences, and share snapshots without accounts or a backend server.

## Features

- **Tasting Deck & 8-Track Explorer**: Browse 16 sample roles plus 12 verified open 2027 listings (separated into `Salaried Physics`, `Summer Bridge`, and `Hourly / Engineering`) across 8 physics bachelor career tracks, cycle accessible `+` and `-` statement chips, record `Would try` / `Maybe` / `Hard no` reactions with optional dealbreaker tags, and undo accidental taps.
- **5-Axis Preference Decoder**: Automatically decodes reactions across five practical dimensions (Daily Medium, Problem Style, Organization Scale, Work Environment, and Industry Boundary) while routing non-axis dealbreakers into a dedicated Guardrails card.
- **Resume Translator, Target Employers & Search Companion**: Adapt generic lab-automation, modeling, systems, and leadership resume templates locally, add custom live postings, monitor 12 target employers, launch AcademicJobsOnline/CalCareers/AIP/SPIE/APS/ChipPath/LinkedIn queries, and browse 10 hiring hubs.
- **Interactive Action Plan (`Plan` Tab)**: Track 14 Winter Break and Spring 2027 checklist items across 4 sprints with sub-step checkboxes, verified links, copyable templates, and local per-item notes.
- **Zero-Backend Sharing & Backup**: Saves automatically to browser `localStorage` (`job_finder_v1_state`) and shares ratings plus checked-off action progress via compressed `#s=` / `#b=` URL hashes, one-tap clipboard JSON (for email), readable Markdown summaries, and `.json` file backups.

## Local Development

```bash
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

## Production Build & GitHub Pages Deployment

Build with the repository subpath base href:

```bash
flutter build web --release --base-href /job_finder/
```

Pushing to `main` triggers [`.github/workflows/deploy.yml`](.github/workflows/deploy.yml), which runs `flutter analyze`, `flutter test`, and deploys `build/web` to GitHub Pages (`Settings -> Pages -> Source: GitHub Actions`).
