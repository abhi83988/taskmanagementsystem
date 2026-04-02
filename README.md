# Task Management System (Track A + Track B)

## Stack
- Backend: Node.js, TypeScript, Express, Prisma, SQLite, JWT, bcrypt
- Track A Frontend: Next.js App Router, TypeScript, Axios, react-hot-toast
- Track B Mobile: Flutter, Dart, Dio, Riverpod, flutter_secure_storage

## Project Structure
- `backend`: API with authentication and task CRUD
- `web`: Next.js frontend with login/register and task dashboard
- `mobile`: Flutter app with login/register and task dashboard

## Backend Setup
1. Open terminal in `backend`.
2. Install dependencies:
   - `npm install`
3. Create environment file:
   - `Copy-Item .env.example .env`
4. Generate Prisma client and run migrations:
   - `npx prisma generate`
   - `npx prisma migrate dev --name init`
5. Start backend:
   - `npm run dev`

Backend runs on `http://localhost:4000` by default.

## Frontend Setup
1. Open terminal in `web`.
2. Install dependencies:
   - `npm install`
3. Create environment file:
   - `Copy-Item .env.local.example .env.local`
4. Start frontend:
   - `npm run dev`

Frontend runs on `http://localhost:3000` by default.

## Track B Mobile Setup (Flutter)
1. Open terminal in `mobile`.
2. Install Flutter dependencies:
   - `flutter pub get`
3. Run on Android emulator:
   - `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:4000`
4. Run on physical device (replace IP with your machine LAN IP):
   - `flutter run --dart-define=API_BASE_URL=http://192.168.1.10:4000`

## Track B Architecture
- UI Layer: Screens and widgets under `lib/features/*/ui`
- State Layer: Riverpod notifiers/providers under `lib/features/*/state`
- Repository Layer: Data orchestration under `lib/features/*/data`
- Service/API Layer: Dio client, interceptors, token storage under `lib/core`

## Track B Features
- Authentication: register, login, logout
- Secure token storage with `flutter_secure_storage`
- Automatic access token refresh and request retry on `401`
- Task Dashboard with `ListView.builder`
- Pull-to-refresh with `RefreshIndicator`
- CRUD: add, edit, delete, toggle status
- Friendly error handling via SnackBars for common API failures

## Build APK (Android)
1. Open terminal in `mobile`.
2. Build release APK:
   - `flutter build apk --release --dart-define=API_BASE_URL=http://YOUR_BACKEND_HOST:4000`
3. Output path:
   - `build/app/outputs/flutter-apk/app-release.apk`

## Backend Endpoints
### Auth
- `POST /auth/register`
- `POST /auth/login`
- `POST /auth/refresh`
- `POST /auth/logout`

### Tasks
- `GET /tasks?page=1&limit=10&status=PENDING&search=keyword`
- `POST /tasks`
- `GET /tasks/:id`
- `PATCH /tasks/:id`
- `DELETE /tasks/:id`
- `PATCH /tasks/:id/toggle`

## Notes
- Access token is returned in response body and used as Bearer token.
- Refresh token is set as an HttpOnly cookie and rotated on refresh.
- All task endpoints are user-scoped and require authentication.
