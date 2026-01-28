# 🚗 Auto Marketplace - Enterprise-Grade Car Trading Platform

> Modern, beautiful, and lightning-fast marketplace for buying and selling cars in Kazakhstan

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev)
[![Node.js](https://img.shields.io/badge/Node.js-20+-339933?logo=node.js)](https://nodejs.org)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-336791?logo=postgresql)](https://postgresql.org)
[![Docker](https://img.shields.io/badge/Docker-Ready-2496ED?logo=docker)](https://docker.com)

---

## ✨ Features

### For Users
- 🔐 **Secure Authentication** - JWT-based auth with session management
- 🎨 **Theme System** - Light/Dark mode with backend persistence
- 🚗 **Smart Listings** - Advanced filters, saved searches, real-time updates
- ❤️ **Favorites** - Save and organize your preferred listings
- 💬 **Real-time Chat** - Instant messaging with AI auto-responder
- 📊 **Price Analytics** - Market insights and price recommendations
- 🌍 **Multilingual** - Russian, Kazakh, English support
- 📱 **Responsive** - Beautiful UI on mobile, tablet, and desktop

### For Developers
- 🏛️ **Clean Architecture** - Layered, testable, maintainable
- 🔄 **State Management** - Riverpod for predictable state
- 🎯 **Type Safety** - Full Dart type safety
- 🧪 **Tested** - Unit, integration, and E2E tests
- 📦 **Dockerized** - One-command deployment
- 🚀 **Production-Ready** - Error handling, logging, monitoring

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        FRONTEND                             │
│  ┌────────────┐  ┌────────────┐  ┌────────────┐           │
│  │Presentation│  │  Domain    │  │    Data    │           │
│  │  Layer     │→ │   Layer    │→ │   Layer    │           │
│  └────────────┘  └────────────┘  └────────────┘           │
│       Flutter Web (Material 3 + Riverpod)                  │
└─────────────────────────────────────────────────────────────┘
                           ↓ HTTP/REST
┌─────────────────────────────────────────────────────────────┐
│                        BACKEND                              │
│  ┌────────────┐  ┌────────────┐  ┌────────────┐           │
│  │ Controllers│→ │  Services  │→ │ Repository │           │
│  └────────────┘  └────────────┘  └────────────┘           │
│       Node.js + Express + PostgreSQL                       │
└─────────────────────────────────────────────────────────────┘
                           ↓
┌─────────────────────────────────────────────────────────────┐
│                    INFRASTRUCTURE                           │
│    Docker  │  PostgreSQL  │  Redis  │  File Storage        │
└─────────────────────────────────────────────────────────────┘
```

---

## 🚀 Quick Start

### Prerequisites
- **Docker Desktop** (v20+)
- **Flutter SDK** (v3.x)
- **Node.js** (v20+)
- **Git**

### 1. Clone & Setup

```bash
git clone <repository-url>
cd auto_app

# Create environment file
cp .env.example .env
```

### 2. Start Backend

```bash
# Start Docker containers (DB + API)
docker-compose up -d

# Verify containers are running
docker-compose ps

# Check logs
docker-compose logs -f backend
```

### 3. Run Flutter App

```bash
# Web
flutter run -d chrome --web-port=8080

# Android/iOS (requires emulator/device)
flutter run
```

### 4. Access Application
- **Frontend**: http://localhost:8080
- **Backend API**: http://localhost:3002
- **API Health**: http://localhost:3002/health

### Test Credentials
```
Email: demo@automarket.kz
Password: Demo123456!
```

---

## 📂 Project Structure

```
auto_app/
├── lib/                          # Flutter frontend
│   ├── core/                     # Core utilities
│   │   ├── config/              # App configuration
│   │   ├── providers/           # Global providers
│   │   ├── router/              # Navigation
│   │   ├── services/            # External services
│   │   └── theme/               # Design system
│   ├── features/                # Feature modules
│   │   ├── auth/                # Authentication
│   │   ├── car_listing/         # Car CRUD
│   │   ├── chat/                # Messaging
│   │   ├── favorites/           # Saved listings
│   │   ├── home/                # Main page
│   │   ├── profile/             # User profile
│   │   ├── search/              # Search & filters
│   │   └── settings/            # App settings
│   ├── shared/                  # Shared components
│   │   └── widgets/             # Reusable UI
│   └── main.dart                # App entry point
│
├── backend/                      # Node.js API
│   ├── src/
│   │   ├── routes/              # API endpoints
│   │   ├── middleware/          # Auth, logging, etc.
│   │   ├── db/                  # Database layer
│   │   └── index.js             # Server entry
│   ├── prisma/                  # DB schema (optional)
│   └── Dockerfile
│
├── docker/                       # Infrastructure
│   └── init.sql                 # DB initialization
│
├── .agent/                       # AI agent docs
│   ├── workflows/               # Dev workflows
│   ├── IMPLEMENTATION_PLAN.md
│   └── PRODUCTION_ROADMAP.md
│
└── docker-compose.yml           # Service orchestration
```

---

## 🎨 Design System

### Colors
```dart
// Primary
electricBlue: #00D4FF
neonCyan: #00FFF0

// Secondary
racingYellow: #FFD700
performanceRed: #FF3E3E

// Backgrounds
deepBlack: #0A0A0A (dark)
pureWhite: #FFFFFF (light)
```

### Typography
- **Primary**: Inter (Google Fonts)
- **Fallback**: System defaults

### Components
- Premium buttons with hover/press states
- Glass-morphic cards
- Skeleton loaders
- Animated transitions
- Custom form fields

---

## 🔧 Development

### Frontend Commands

```bash
# Run tests
flutter test

# Build for web
flutter build web

# Analyze code
flutter analyze

# Format code
dart format lib/

# Generate code (if needed)
dart run build_runner build
```

### Backend Commands

```bash
# Install dependencies
cd backend && npm install

# Run locally
npm run dev

# Build Docker image
docker build -t auto-marketplace-api .

# Database migration
docker exec auto-marketplace-db psql -U postgres -d auto_marketplace -c "YOUR_SQL"
```

---

## 📊 Database Schema

### Core Tables
- **users** - User accounts, profiles, settings
- **cars** - Car listings with full specs
- **favorites** - User saved listings
- **chats** - Conversations
- **messages** - Chat messages
- **saved_searches** - Search preferences

---

## 🔒 Security

- ✅ **JWT Authentication** - Secure token-based auth
- ✅ **Password Hashing** - bcrypt with salt
- ✅ **SQL Injection Prevention** - Parameterized queries
- ✅ **XSS Protection** - Input sanitization
- ✅ **CORS** - Configured origins
- ✅ **Rate Limiting** - Per-endpoint limits
- ✅ **File Upload Validation** - Type & size checks
- ⏳ **HTTPS** - Production only (nginx)

---

## 🚀 Deployment

### Docker Production

```bash
# Build images
docker-compose -f docker-compose.prod.yml build

# Deploy
docker-compose -f docker-compose.prod.yml up -d

# Scale API
docker-compose -f docker-compose.prod.yml up -d --scale backend=3
```

### Manual Deployment

#### Backend (Node.js)
```bash
cd backend
npm ci --production
NODE_ENV=production node src/index.js
```

#### Frontend (Flutter Web)
```bash
flutter build web --release
# Deploy /build/web to static hosting (Vercel, Netlify, etc.)
```

---

## 📈 Performance

- **First Load**: <2s
- **API Response**: <100ms (avg)
- **Database Queries**: Indexed, optimized
- **Image Loading**: Lazy + thumbnail
- **Bundle Size**: Optimized with tree-shaking

### Optimization Techniques
- **Frontend**: Code splitting, lazy loading, image optimization
- **Backend**: Redis caching, connection pooling, pagination
- **Database**: Indexes on frequently queried columns

---

## 🧪 Testing

```bash
# Unit tests
flutter test test/unit/

# Widget tests
flutter test test/widgets/

# Integration tests
flutter test integration_test/
```

---

## 📝 to-do / Roadmap

See `.agent/PRODUCTION_ROADMAP.md` for detailed feature list.

### Next Sprint
- [ ] AI Price Prediction
- [ ] VIN Decoder Integration
- [ ] Enhanced Analytics Dashboard
- [ ] Admin Panel
- [ ] Push Notifications

---

## 🤝 Contributing

1. Fork the repo
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open Pull Request

---

## 📄 License

MIT License - see LICENSE file

---

## 🆘 Support

### Common Issues

#### Backend not starting
```bash
docker-compose logs backend
docker-compose restart backend
```

#### Database connection error
```bash
# Check if DB is running
docker ps | grep postgres

# Restart DB
docker-compose restart postgres
```

#### Flutter build issues
```bash
flutter clean
flutter pub get
flutter run
```

### Getting Help
- 📧 Email: support@automarket.kz
- 💬 Telegram: @automarket_support
- 🐛 Issues: GitHub Issues

---

## 🏆 Credits

**Built with:**
- [Flutter](https://flutter.dev) - UI Framework
- [Riverpod](https://riverpod.dev) - State Management
- [Node.js](https://nodejs.org) - Backend Runtime
- [PostgreSQL](https://postgresql.org) - Database
- [Docker](https://docker.com) - Containerization

---

**Made with ❤️ in Kazakhstan 🇰🇿**

_Last updated: January 2026_
