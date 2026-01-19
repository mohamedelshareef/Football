# Football Prediction App ⚽️

A comprehensive World Cup 2026 prediction platform built with **Flutter** (Frontend) and **NestJS** (Backend), powered by **PostgreSQL** and **Redis**.

## 🚀 Features
- **Real-time Predictions**: Predict match scores and earn points.
- **Global Leaderboard**: Compete with users worldwide.
- **Private Leagues**: Create leagues for friends and family.
- **Live Updates**: Real-time match status and scoring.
- **Secure Auth**: Phone-based OTP authentication.

## 🛠 Tech Stack
- **Frontend**: Flutter (Mobile & Web), Bloc for state management.
- **Backend**: NestJS (TypeScript), TypeORM.
- **Database**: PostgreSQL 15.
- **Caching**: Redis.
- **Infrastructure**: Docker & Docker Compose.

## 📦 Deployment Guide

### Prerequisites
- Docker & Docker Compose installed.

### 1. Configure Environment
Copy the example environment file and configure your secrets:
```bash
cp .env.example .env
nano .env # Edit secrets (DB passwords, JWT secret)
```

### 2. Start Production Build
Run the production composition which applies strict restart policies and uses your `.env` variables:
```bash
docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d --build
```

### 3. Verify Deployment
Check the status of your containers:
```bash
docker-compose ps
```
- **Backend**: http://localhost:3000
- **Frontend**: http://localhost:8080 (or your configured domain)

## 🧪 Development
To run in development mode with hot-reload (where applicable):
```bash
docker-compose up
```
