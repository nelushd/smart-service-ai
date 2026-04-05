# 📚 Documentation Index

## Quick Navigation

### 🚀 Getting Started

- **[QUICKSTART.md](QUICKSTART.md)** ← **START HERE** (5 min setup)
  - Fastest way to get everything running
  - Backend, Web, and Mobile setup
  - Example API calls
  - Troubleshooting

### 📱 Mobile App Setup

- **[MOBILE_SETUP.md](MOBILE_SETUP.md)** - Complete mobile guide
  - Flutter project overview
  - Step-by-step installation
  - UI/UX features
  - API integration details
  - Production builds

### 📋 Full Architecture

- **[ARCHITECTURE.md](ARCHITECTURE.md)** - Deep dive into system design
  - Complete tech stack
  - Data models & flow
  - AI/GenAI implementation details
  - Deployment strategy
  - Hackathon demo script

### 🔧 Detailed Guides

#### Backend

- **backend/requirements.txt** - Python dependencies
- Run: `python -m uvicorn app.main:app --reload --host 127.0.0.1 --port 8000`

#### Frontend (Web)

- Auto-served from backend at `/`
- Files: `frontend/static/index.html`, `styles.css`, `app.js`

#### Mobile (Flutter)

- **mobile/README.md** - Flutter-specific setup
- **mobile/pubspec.yaml** - Flutter dependencies
- Run: `flutter pub get && flutter run`

### 🎯 Project Folders

```
smart-service-ai/
├── backend/                  # FastAPI + AI
│   └── app/
│       ├── main.py          # REST API
│       ├── agent.py         # AI Agent
│       ├── ai_engine.py     # ML Models
│       ├── database.py      # SQLAlchemy
│       ├── models.py        # DB Models
│       ├── schemas.py       # Validation
│       └── services.py      # Business Logic
│
├── frontend/                # Web UI
│   └── static/
│       ├── index.html
│       ├── styles.css
│       └── app.js
│
└── mobile/                  # Flutter App
    ├── lib/
    │   ├── main.dart
    │   ├── screens/         # 4 Screens
    │   ├── services/        # API Client
    │   ├── models/          # Data Models
    │   ├── providers/       # State Mgmt
    │   └── widgets/         # Components
    └── pubspec.yaml
```

## 📖 Documentation Files

| File                 | Purpose                   | Read Time |
| -------------------- | ------------------------- | --------- |
| **QUICKSTART.md**    | 5-min setup guide         | 5 min     |
| **MOBILE_SETUP.md**  | Complete mobile app guide | 10 min    |
| **ARCHITECTURE.md**  | Full system architecture  | 15 min    |
| **mobile/README.md** | Flutter-specific details  | 10 min    |
| **README.md**        | Project overview          | 5 min     |

## 🎯 Use Cases

### I want to...

**Run everything quickly**
→ Read: QUICKSTART.md

**Set up the mobile app**
→ Read: MOBILE_SETUP.md

**Understand the system**
→ Read: ARCHITECTURE.md

**Configure Flutter**
→ Read: mobile/README.md

**Build for production**
→ Read: ARCHITECTURE.md (Deployment section)

**Create a demo**
→ Read: ARCHITECTURE.md (Demo Script section)

## 🚀 Quick Commands

### Start Backend

```bash
cd backend
python -m uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
```

### Run Mobile App

```bash
cd mobile
flutter pub get
flutter pub run build_runner build
flutter run
```

### Access Web

```
Browser: http://127.0.0.1:8000
```

### API Documentation

```
Browser: http://127.0.0.1:8000/docs
```

## ✨ What You Have

✅ **Backend**

- FastAPI REST API
- AI category classification (scikit-learn)
- AI priority prediction (scikit-learn)
- Service request management
- Alert & SLA system
- Optional LLM integration (OpenAI)

✅ **Web Frontend**

- Dashboard with stats
- Request management
- Filter and search
- AI analysis display
- Chat interface
- Real-time updates

✅ **Mobile App (Flutter)**

- Cross-platform (iOS + Android)
- All main features
- Modern Material Design 3 UI
- State management with Provider
- API integration
- 4 main screens

## 🎓 Key Technologies

```
Backend:     FastAPI, SQLAlchemy, scikit-learn
Web:         HTML5, CSS3, Vanilla JavaScript
Mobile:      Flutter, Dart, Provider, Dio
Database:    SQLite
AI/ML:       scikit-learn (Classification, Prediction)
Optional:    OpenAI API (LLM integration)
```

## 🏆 Hackathon Checklist

- [x] AI Feature (Category Classification)
- [x] AI Feature (Priority Prediction)
- [x] GenAI Feature (AI Agent)
- [x] GenAI Feature (Chat Interface)
- [x] Working API
- [x] Working Web Frontend
- [x] Working Mobile App
- [x] Complete Documentation
- [x] Demo-Ready System

## 📞 Common Questions

**Q: How do I connect mobile to backend?**
A: Update `baseUrl` in `mobile/lib/services/api_service.dart`

**Q: Can I run backend and web together?**
A: Yes! Web is auto-served by backend. Just open http://127.0.0.1:8000

**Q: How do I generate JSON serialization for models?**
A: Run: `flutter pub run build_runner build`

**Q: What if backend shows CORS errors?**
A: Already configured in `main.py` with `allow_origins=["*"]`

**Q: How do I add OpenAI API?**
A: Set `OPENAI_API_KEY` in `.env` file in backend folder

**Q: How do I build APK for Android?**
A: Run: `flutter build apk --release`

## 🔗 Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [FastAPI Guide](https://fastapi.tiangolo.com/)
- [scikit-learn Tutorial](https://scikit-learn.org/stable/getting_started.html)
- [Dart Language](https://dart.dev/)
- [Provider Pattern](https://pub.dev/packages/provider)

## 💡 Demo Strategy (5-7 minutes)

1. **Start** (30 sec)
   - Backend running
   - Show API docs at `/docs`

2. **Web Demo** (2 min)
   - Create request
   - Show AI analysis
   - View dashboard
   - Filter requests

3. **Mobile Demo** (2 min)
   - Same features on phone/emulator
   - Show responsive design
   - Demonstrate chat interface

4. **Explain AI** (1 min)
   - Category classification
   - Priority prediction
   - Confidence scores

5. **Architecture** (30 sec)
   - Show folder structure
   - Explain tech stack

## 📝 Notes

- All documentation is in Markdown format
- Code examples are ready to copy-paste
- Troubleshooting guides included
- Production deployment guide available
- Multiple operating system support

## 🎉 Success Indicators

You'll know everything is working when:

- ✅ Backend shows "Application startup complete"
- ✅ Web loads at http://127.0.0.1:8000
- ✅ Mobile app shows dashboard with stats
- ✅ Can create request and see AI predictions
- ✅ Filters work on all platforms
- ✅ API docs visible at /docs

---

**Last Updated:** April 5, 2026
**Project Status:** ✅ Complete and Ready for Hackathon

Happy Coding! 🚀
