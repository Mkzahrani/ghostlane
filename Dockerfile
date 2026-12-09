
# ==========================================
# Stage 1: Build React frontend
# ==========================================
FROM node:24-bookworm AS frontend-builder

WORKDIR /repo

RUN npm install --global pnpm@10

COPY . .

# Vite requires these variables even during production builds.
ENV PORT=5000
ENV BASE_PATH=/

RUN pnpm install --frozen-lockfile

RUN pnpm --filter @workspace/live-mcq run build


# ==========================================
# Stage 2: Run Python backend + frontend
# ==========================================
FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

WORKDIR /app

# Install Python dependencies
COPY artifacts/live-mcq/backend/requirements.txt ./requirements.txt

RUN pip install --no-cache-dir -r requirements.txt

# Copy Flask backend
COPY artifacts/live-mcq/backend ./artifacts/live-mcq/backend

# Copy compiled React frontend
COPY --from=frontend-builder \
    /repo/artifacts/live-mcq/dist/public \
    ./artifacts/live-mcq/dist/public

WORKDIR /app/artifacts/live-mcq/backend

EXPOSE 5000

CMD ["python", "app.py"]
