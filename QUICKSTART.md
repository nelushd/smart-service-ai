# 🚀 Smart Service Platform - Quick Start Guide

## Overview

Complete AI-powered service request platform with Web, Mobile, and Backend.

## 5-Minute Setup

### Prerequisites

- Python 3.10+
- Flutter SDK (for mobile only)
- Git

### Step 1: Backend Setup (2 min)

```bash
# Navigate to backend
cd backend

# Install dependencies
pip install -r requirements.txt

# Start the server
python -m uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
```

✅ Backend running: http://127.0.0.1:8000
✅ API Docs: http://127.0.0.1:8000/docs

### Step 2: Web Frontend (Instant)

```bash
# Open in browser
http://127.0.0.1:8000
```

✅ Web app is automatically served from the backend!

### Step 3: Mobile App (Optional, 5 min)

```bash
# Navigate to mobile
cd ../mobile

# Install dependencies
flutter pub get

# Generate JSON serialization code
flutter pub run build_runner build

# Run on emulator or device
flutter run
```

✅ Mobile app ready!

## What You Get

### 🎯 Dashboard

- Total requests count
- Status distribution (NEW, ASSIGNED, IN_PROGRESS, COMPLETED)
- Priority breakdown
- Recent alerts
- SLA breach tracking

### 📝 Request Management

- Create requests with AI auto-detection
- Filter by status, category, priority
- Assign to team members
- Update lifecycle status

### 🤖 AI Features

**Category Classification** (scikit-learn)

- Automatically detect if request is: NETWORK, HARDWARE, SOFTWARE, FACILITIES, SECURITY, OTHER

**Priority Prediction** (scikit-learn)

- Automatically predict: LOW, MEDIUM, HIGH, CRITICAL
- Get confidence score

**Summary Generation**

- Convert long descriptions to concise summaries

### 🧠 GenAI Features

**Agent-Based Workflow**

- Analyzes request
- Decides actions
- Triggers alerts
- Suggests resolutions

**Chat Interface**

- Describe issue in natural language
- AI converts to structured request
- Example: "Server is down" → Category: SOFTWARE, Priority: CRITICAL

**Optional LLM** (OpenAI)

- Set `OPENAI_API_KEY` in `.env` for better results

## Example Usage

### Via Web Browser

1. Go to http://127.0.0.1:8000
2. Click "Create Request"
3. Enter:
   - Title: "WiFi not working"
   - Description: "Internet disconnected in Lab 3"
   - Category: AUTO (will auto-detect)
   - Priority: AUTO (will auto-predict)
   - Location: Lab 3
4. Click "Submit Request"
5. ✅ AI automatically classifies as NETWORK, HIGH priority

### Via API

```bash
# Create Request
curl -X POST "http://127.0.0.1:8000/requests" \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Server down",
    "description": "Main exam server not responding",
    "category": "AUTO",
    "priority": "AUTO",
    "location": "Server Room"
  }'

# Get Dashboard Stats
curl "http://127.0.0.1:8000/dashboard"

# Analyze with AI
curl -X POST "http://127.0.0.1:8000/ai/analyze" \
  -H "Content-Type: application/json" \
  -d '{
    "title": "WiFi issue",
    "description": "No internet in Lab 5",
    "category": "AUTO",
    "priority": "AUTO"
  }'

# Convert Chat to Request
curl -X POST "http://127.0.0.1:8000/ai/chat" \
  -H "Content-Type: application/json" \
  -d '{
    "message": "Server is down and students cannot access exam portal"
  }'
```

### Via Mobile App

1. Connect device or start emulator
2. Run `flutter run`
3. Tap "Create" tab
4. Fill form or use chat interface
5. Tap "AI Analyze" to see predictions
6. Submit request
7. View in "Requests" tab

## Configuration

### Backend Environment Variables

Create `.env` file in backend folder:

```env
# Optional: OpenAI Integration
OPENAI_API_KEY=sk-your-api-key
OPENAI_MODEL=gpt-4o-mini

# Database
DATABASE_URL=sqlite:///./smart_service.db

# SLA Configuration
SLA_BREACH_MINUTES=240
```

### Mobile API URL

Edit `mobile/lib/services/api_service.dart`:

```dart
// Local development
static const String baseUrl = 'http://127.0.0.1:8000';

// Android emulator
static const String baseUrl = 'http://10.0.2.2:8000';

// Physical device (change YOUR_IP)
static const String baseUrl = 'http://YOUR_IP:8000';
```

## Project Structure

```
smart-service-ai/
├── backend/              # FastAPI + AI Backend
│   ├── app/
│   │   ├── main.py       # REST API & routes
│   │   ├── agent.py      # AI Agent
│   │   ├── ai_engine.py  # ML Models
│   │   ├── models.py     # Database models
│   │   └── services.py   # Business logic
│   └── requirements.txt
│
├── frontend/             # Web UI (auto-served)
│   └── static/
│       ├── index.html
│       ├── styles.css
│       └── app.js
│
├── mobile/               # Flutter app (iOS/Android)
│   ├── lib/
│   │   ├── main.dart
│   │   ├── screens/      # UI screens
│   │   ├── services/     # API client
│   │   └── widgets/      # Components
│   └── pubspec.yaml
│
├── ARCHITECTURE.md       # Full tech details
└── README.md             # Project info
```

## API Endpoints

| Method | Endpoint                | Purpose         |
| ------ | ----------------------- | --------------- |
| POST   | `/requests`             | Create request  |
| GET    | `/requests`             | List requests   |
| PUT    | `/requests/{id}/status` | Update status   |
| PUT    | `/requests/{id}/assign` | Assign request  |
| POST   | `/ai/analyze`           | AI analysis     |
| POST   | `/ai/chat`              | Chat to request |
| GET    | `/dashboard`            | Dashboard stats |

## Troubleshooting

### Backend won't start

```bash
# Check Python version
python --version  # Should be 3.10+

# Try different port
python -m uvicorn app.main:app --port 8001

# Check if port 8000 is in use
netstat -ano | findstr :8000
```

### Mobile app can't connect

1. Check backend is running: `http://127.0.0.1:8000/docs`
2. Update `baseUrl` in `mobile/lib/services/api_service.dart`
3. For emulator use: `http://10.0.2.2:8000`
4. For physical device use: your computer's IP

### Website shows 404

1. Check you're at `http://127.0.0.1:8000` (not `/api`)
2. Ensure backend `static` path is correct
3. Check `main.py` for the static file configuration

### AI isn't predicting correctly

1. Descriptions are too vague (add more context)
2. ML models are trained on 10 examples (basic training)
3. For better results, set `OPENAI_API_KEY` for LLM integration

## Performance Tips

### Backend

```bash
# Production mode (no reload)
python -m uvicorn app.main:app --host 0.0.0.0 --port 8000

# Multiple workers
python -m uvicorn app.main:app --workers 4
```

### Mobile

```bash
# Release build (faster)
flutter run --release

# Profiling
flutter run --profile
```

## Testing

### Test create request

```bash
# With curl
curl -X POST http://127.0.0.1:8000/requests \
  -H "Content-Type: application/json" \
  -d '{"title":"Test","description":"Test request","category":"AUTO","priority":"AUTO","location":"Test"}'

# Should return request with auto-predicted category/priority
```

### Test AI analysis

```bash
curl -X POST http://127.0.0.1:8000/ai/analyze \
  -H "Content-Type: application/json" \
  -d '{"title":"WiFi down","description":"No connection in room 202","category":"AUTO","priority":"AUTO"}'
```

## Next Steps

1. ✅ Start backend
2. ✅ Test web frontend
3. ✅ (Optional) Run mobile app
4. ✅ Create sample requests
5. ✅ View AI analysis
6. ✅ Check dashboard

## Hackathon Tips

### For Demo (5-7 minutes)

1. Start backend in one terminal
2. Have web browser ready
3. Create a few sample requests
4. Show AI analysis
5. Show mobile app
6. Explain the AI/GenAI approach

### Sample Demo Requests

```
1. "WiFi not working" → NETWORK, HIGH
2. "Server is down" → SOFTWARE, CRITICAL
3. "Printer broken" → HARDWARE, MEDIUM
4. "Build access needed" → SECURITY, HIGH
5. "AC not working" → FACILITIES, MEDIUM
```

## Resources

- [FastAPI Docs](https://fastapi.tiangolo.com/)
- [Flutter Docs](https://flutter.dev/docs)
- [scikit-learn](https://scikit-learn.org/)
- [Pydantic](https://docs.pydantic.dev/)

## Support

If you encounter issues:

1. Check console/terminal for error messages
2. Verify all ports are correct
3. Ensure dependencies are installed
4. Check ARCHITECTURE.md for detailed setup

---

**Happy Building! 🚀**
