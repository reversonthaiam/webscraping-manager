# Webscraping Manager

The main system of a microservices architecture for managing vehicle listing scraping tasks. Integrates with auth-service for authentication and notification-service for event tracking. Uses Sidekiq for asynchronous scraping processing.

---

## 🏗️ Architecture

```
┌─────────────────────────────────────┐
│         webscraping-manager         │
│   (main system + scraping engine)   │
└──────────┬──────────────────────────┘
           │ HTTP (Faraday)
     ┌─────┴──────┐──────────────┐
     ▼            ▼              ▼
┌─────────┐ ┌──────────┐ ┌────────────┐
│  auth   │ │notifica- │ │  Sidekiq   │
│ service │ │  tions   │ │  + Redis   │
└─────────┘ └──────────┘ └─────┬──────┘
                                │
                          Webmotors (scraping)
```

---

## 🛠️ Tech Stack

- **Ruby** 3.2.3
- **Rails** 8.1.2 (API mode)
- **PostgreSQL** 16
- **Redis** 7
- **Sidekiq** 8 — async job processing
- **Nokogiri** — HTML scraping
- **Ferrum** — headless Chrome browser
- **Faraday** — HTTP client for inter-service communication
- **JWT** — token validation

---

## 📋 Requirements

- Ruby 3.2.3
- Rails 8.1.2
- PostgreSQL 16
- Redis 7
- Docker (optional but recommended)

---

## 🚀 Getting Started

### With Docker (recommended)

```bash
git clone https://github.com/your-username/webscraping-manager.git
cd webscraping-manager
cp .env.example .env
```

Fill in your environment variables in `.env`, then:

```bash
docker compose up --build
```

All services will start automatically:
- **webscraping-manager** → http://localhost:3000
- **auth-service** → http://localhost:3001
- **notification-service** → http://localhost:3002

### Without Docker

1. Make sure `auth-service` and `notification-service` are running

2. Clone and install dependencies:
```bash
git clone https://github.com/your-username/webscraping-manager.git
cd webscraping-manager
bundle install
```

3. Create the `.env` file:
```bash
cp .env.example .env
```

4. Fill in the environment variables

5. Create and migrate the database:
```bash
rails db:create db:migrate
```

6. Start Redis:
```bash
redis-server
```

7. Start Sidekiq:
```bash
bundle exec sidekiq
```

8. Start the server:
```bash
rails server -p 3000
```

---

## 📝 Environment Variables

| Variable | Description | Example |
|----------|-------------|---------|
| `DATABASE_URL` | PostgreSQL connection URL | `postgresql://dev:dev@localhost:5432/webscraping_manager_development` |
| `JWT_SECRET` | Secret key for JWT validation | `your_secret_key` |
| `AUTH_SERVICE_URL` | Auth service base URL | `http://localhost:3001` |
| `NOTIFICATION_SERVICE_URL` | Notification service base URL | `http://localhost:3002` |
| `REDIS_URL` | Redis connection URL | `redis://localhost:6379/0` |
| `RAILS_ENV` | Rails environment | `development` |

---

## 🔌 API Endpoints

### Register

```
POST /register
```

**Request:**
```json
{
  "email": "user@email.com",
  "password": "123456",
  "password_confirmation": "123456"
}
```

**Response (201 Created):**
```json
{
  "message": "Usuario criado com sucesso",
  "token": "eyJhbGciOiJIUzI1NiJ9..."
}
```

---

### Login

```
POST /login
```

**Request:**
```json
{
  "email": "user@email.com",
  "password": "123456"
}
```

**Response (200 OK):**
```json
{
  "message": "Login realizado com sucesso",
  "token": "eyJhbGciOiJIUzI1NiJ9..."
}
```

---

### Create Task

```
POST /tasks
```

**Headers:**
```
Authorization: Bearer <token>
```

**Request:**
```json
{
  "title": "Search BMW X2",
  "url": "https://www.webmotors.com.br/comprar/bmw/x2/..."
}
```

**Response (201 Created):**
```json
{
  "message": "Tarefa criada com sucesso",
  "task": {
    "id": 1,
    "title": "Search BMW X2",
    "status": "pendente",
    "url": "https://www.webmotors.com.br/...",
    "brand": null,
    "model": null,
    "price": null,
    "error_message": null,
    "completed_at": null,
    "user_id": 1,
    "user_email": "user@email.com",
    "created_at": "2026-03-14T01:20:14.990Z",
    "updated_at": "2026-03-14T01:20:14.990Z"
  }
}
```

---

### List Tasks

```
GET /tasks
```

**Headers:**
```
Authorization: Bearer <token>
```

**Response (200 OK):**
```json
[
  {
    "id": 1,
    "title": "Search BMW X2",
    "status": "concluida",
    "brand": "BMW",
    "model": "X2 M35i",
    "price": "350000.00",
    "completed_at": "2026-03-14T01:20:19.128Z",
    ...
  }
]
```

---

### Show Task

```
GET /tasks/:id
```

**Headers:**
```
Authorization: Bearer <token>
```

**Response (200 OK):**
```json
{
  "id": 1,
  "title": "Search BMW X2",
  "status": "concluida",
  "url": "https://www.webmotors.com.br/...",
  "brand": "BMW",
  "model": "X2 M35i",
  "price": "350000.00",
  "error_message": null,
  "completed_at": "2026-03-14T01:20:19.128Z",
  "user_id": 1,
  "user_email": "user@email.com",
  "created_at": "2026-03-14T01:20:14.990Z",
  "updated_at": "2026-03-14T01:20:19.128Z"
}
```

---

### Delete Task

```
DELETE /tasks/:id
```

**Headers:**
```
Authorization: Bearer <token>
```

**Response (200 OK):**
```json
{
  "message": "Tarefa removida com sucesso"
}
```

---

## 📊 Task Status Flow

```
pendente → processando → concluida
                      → falha
```

| Status | Description |
|--------|-------------|
| `pendente` | Task created, waiting for processing |
| `processando` | Sidekiq is processing the scraping |
| `concluida` | Scraping completed successfully |
| `falha` | Scraping failed |

---

## 🗄️ Database

**Table: tasks**

| Column | Type | Description |
|--------|------|-------------|
| id | integer | Primary key |
| title | string | Task title |
| status | string | Current status |
| url | string | Webmotors listing URL |
| brand | string | Collected vehicle brand |
| model | string | Collected vehicle model |
| price | decimal | Collected vehicle price |
| error_message | string | Error message if failed |
| completed_at | datetime | Completion timestamp |
| user_id | integer | Task owner |
| user_email | string | Task owner email |
| created_at | datetime | Creation timestamp |
| updated_at | datetime | Update timestamp |

---

## 🧪 Running Tests

```bash
bundle exec rspec
```

---

## 🐳 Docker

```bash
# Build and start all services
docker compose up --build

# Start only specific services
docker compose up webscraping-manager sidekiq

# Stop all services
docker compose down
```