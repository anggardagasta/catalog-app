# Catalog App

A simple catalog dashboard built with Ruby on Rails featuring user authentication, category management, and product management with REST API endpoints.

## Prerequisites

- **Ruby 3.4.6** (check `.ruby-version` file for exact version)
- **PostgreSQL 9.3 or higher**
- **Node.js** (for asset compilation)
- **Git**
- **Docker and Docker Compose** (optional, for containerized setup)

## How to Setup or Install

### 1. Clone the Repository
```bash
git clone <repository-url>
cd catalog-app
```

### 2. Environment Configuration
Create and configure your environment file:
```bash
# Copy the environment template
cp .env.example .env
```

Edit the `.env` file with your configuration:
```env
# API Configuration
API_BASE_URL=http://localhost:3000

# Database Configuration (works for both local and Docker)
DATABASE_USERNAME=postgres
DATABASE_PASSWORD=your_password_here
DATABASE_HOST=localhost  # Use 'db' for Docker, 'localhost' for local
DATABASE_PORT=5432
DATABASE_NAME=catalog_app_development

# Rails Configuration
RAILS_ENV=development
RAILS_MAX_THREADS=5
SECRET_KEY_BASE=your_secret_key_base_here
```

**Important:** Replace `your_password_here` and `your_secret_key_base_here` with secure values.

## How to Run Manually

### 1. Install Dependencies
```bash
# Install Ruby gems
bundle install

# Install Node.js dependencies (if any)
npm install
```

### 2. Database Setup
```bash
# Create databases
rails db:create

# Run migrations
rails db:migrate

# Seed the database with initial data (optional)
rails db:seed
```

### 3. Start the Application
```bash
rails server
```

The application will be available at: **http://localhost:3000**

## How to Run via Docker

### Development Environment

1. **Set up environment variables** (see Environment Configuration section above)

2. **Build and run with docker-compose:**
   ```bash
   docker-compose -f docker-compose.dev.yml up --build
   ```

3. **Run in background:**
   ```bash
   docker-compose -f docker-compose.dev.yml up -d --build
   ```

4. **Stop services:**
   ```bash
   docker-compose -f docker-compose.dev.yml down
   ```

### Docker Services
- **Web Application**: http://localhost:3000
- **PostgreSQL Database**: 
  - Development: localhost:5433

### Docker Database Setup
When using Docker, the database setup is automated:
- ✅ **Database creation** - Automatically created
- ✅ **Migrations** - Run automatically via `rails db:prepare`
- ✅ **Seeding** - Initial data loaded automatically
- ✅ **Dependencies** - Gems installed automatically

## Default Login Credentials
- **Username:** `admin`
- **Password:** `admin123`