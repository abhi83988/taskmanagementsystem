# Task Management System (Track A: Full-Stack)

## Stack
- Backend: Node.js, TypeScript, Express, Prisma, SQLite, JWT, bcrypt
- Frontend: Next.js App Router, TypeScript, Axios, react-hot-toast

## Project Structure
- `backend`: API with authentication and task CRUD
- `web`: Next.js frontend with login/register and task dashboard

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
