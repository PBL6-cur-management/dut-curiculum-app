# dDUT Curriculum App

A Vietnamese Flutter client that reproduces the dDUT student shell and consumes the **PBL6 Curriculum Management Integration API (`/api/v1/*`)** over `X-Api-Key`.

## Architecture

- **System boundary:** The Curriculum Management backend (`curriculum-management`) is the read-only source of truth for programs, versions, cohort schedules, tracks, PLOs, courses, requisites, and 2026 syllabi. It does not store student profiles, grades, or graduation audits.
- **Integration API (`/api/v1/*`):** Authenticated strictly with `X-Api-Key` (`IntegrationClient` + per-minute rate limit + append-only `IntegrationCallLog`). Endpoints used:
  - `GET /api/v1/hoc-ky` — Semesters
  - `GET /api/v1/khoa` — Admission cohorts (`K2026`, `K2025`, ...)
  - `GET /api/v1/chuong-trinh` — Published programs resolved by `cohortCode`, `semesterCode`, and keyword `search`
  - `GET /api/v1/chuong-trinh/:maCT/phien-ban/:soPB` — Full curriculum frame, tracks (`Định hướng`), elective groups, requisites (`Tiên quyết`, `Học trước`, `Song hành`), and PLOs
  - `GET /api/v1/hoc-phan/:maHP/de-cuong` — Pinned 2026 syllabus (CLOs, weekly contents, grading formula, lecturers, attachments)
  - `GET /api/v1/hoc-phan/:maHP/de-cuong/tep/:tenTep` — Download signed syllabus attachments
- **Simulated dDUT login:** Sign in locally with `demo.sinhvien` / `demo` (or any student code + non-empty password) to enter the dDUT shell and browse real university-wide curricula from `https://ctdt.oguri-lab.io.vn`.

## Run it

1. Copy `.env.example` to `.env` and fill in the issued `DDUT_API_KEY`:

```env
API_BASE_URL=https://ctdt.oguri-lab.io.vn/api
DDUT_API_KEY=ddut_...
```

2. Run on device or emulator:

```powershell
flutter pub get
flutter run --dart-define-from-file=.env
```

3. Build release APK:

```powershell
flutter build apk --release --dart-define-from-file=.env
```

## Development & Verification

```powershell
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
```
