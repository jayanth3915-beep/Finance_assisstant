# FinSight AI – Technical Architecture & Comprehensive Project Documentation

FinSight AI is an **AI-powered Personal Finance & Wealth Intelligence platform** designed to provide end-to-end financial tracking, predictive analytics, automated machine learning classification, and intelligent financial coaching.

---

## 1. Executive Summary & Problem Statement

### The Problem
Traditional budgeting and personal finance applications suffer from key bottlenecks:
1. **High Manual Friction**: Users must manually tag and categorize every transaction, resulting in abandonment.
2. **Backward-Looking Reporting**: Standard dashboards display historical spending without forward-looking forecasting or predictive capacity.
3. **Fragmented Tracking**: Investments, emergency funds, debt servicing, and receipts are spread across disconnected tools.
4. **Lack of Tailored Financial Reasoning**: Static graphs lack actionable, individualized guidance on how to optimize discretionary expenditures and accelerate wealth goals.

### The FinSight AI Solution
FinSight AI integrates **Natural Language Processing (NLP)**, **Supervised Machine Learning (Random Forest + TF-IDF)**, **Time-Series Econometric Forecasting (Ridge Regression with Volatility Bands)**, **Multi-Factor Risk Scoring**, and **Document OCR** into a unified modern web platform.

---

## 2. High-Level System Architecture

FinSight AI utilizes a decoupled client-server architecture with an asynchronous REST API backend and a reactive single-page frontend.

```mermaid
graph TD
    subgraph Client ["Client Presentation Layer (React 19 + Vite)"]
        UI[React 19 Dashboard UI]
        Router[React Router DOM v7]
        State[AuthContext + Axios Interceptors]
        Charts[Recharts Visualization Suite]
        UI --> Router --> Charts
    end

    subgraph Gateway ["API & Middleware Layer (FastAPI Backend)"]
        FastAPI[FastAPI Gateway :8000]
        CORS[CORS Middleware]
        AuthMid[OAuth2 / JWT Bearer Validation]
        FastAPI --> CORS --> AuthMid
    end

    subgraph Engines ["AI & Machine Learning Engines"]
        CatML[Supervised ML Transaction Categorizer]
        ForeML[Ridge Regression Cash-Flow Forecaster]
        RiskEng[Multi-Factor Financial Risk Scoring Engine]
        AIAssist[Grounded Conversational Financial Assistant]
        OCREng[Receipt OCR & Line-Item Extractor]
    end

    subgraph Data ["Data Persistence Layer"]
        ORM[SQLAlchemy 2.0 ORM]
        DB[(SQLite - finsight.db)]
        ORM --> DB
    end

    UI <-->|REST API / JSON| FastAPI
    AuthMid --> ORM
    FastAPI --> CatML
    FastAPI --> ForeML
    FastAPI --> RiskEng
    FastAPI --> AIAssist
    FastAPI --> OCREng
```

---

## 3. Technology Stack & Component Matrix

| Layer | Technology | Version | Purpose |
| :--- | :--- | :--- | :--- |
| **Frontend Framework** | React | `^19.2.8` | High-performance reactive UI with modern hooks |
| **Build Tool & Bundler** | Vite | `^8.3.1` | Instant HMR and optimized production bundling |
| **Styling & Design System**| Tailwind CSS | `^3.4.19` | Dark-slate theme, glassmorphic cards, responsive UI |
| **Data Visualizations** | Recharts | `^3.10.1` | Area, Donut, and Bar charts for financial trends |
| **Iconography** | Lucide React | `^1.48.0` | Comprehensive financial and UI iconography |
| **Backend Framework** | FastAPI | `0.104.1` | High-throughput asynchronous Python web framework |
| **ASGI Web Server** | Uvicorn | `0.24.0` | Production ASGI server with hot-reloading |
| **Database ORM** | SQLAlchemy | `2.0.23` | Object-Relational Mapping and declarative schemas |
| **Database Engine** | SQLite | `3.x` | Embedded zero-configuration transactional database |
| **Data Validation** | Pydantic v2 | `2.5.2` | Request/response schema contracts and validation |
| **Machine Learning** | Scikit-Learn | `1.3.2` | Random Forest classification, Ridge Regression |
| **Numerical Computing** | NumPy & Pandas| `1.26.2 / 2.1.4`| Matrix transformations and time-series aggregation |
| **Security & Auth** | PyJWT & Bcrypt | `2.15.1 / 5.0.0`| Cryptographic password hashing and JWT Bearer tokens |
| **Document OCR** | Pillow / PyTesseract| `12.1.0` | Optical character recognition from receipt images |

---

## 4. Machine Learning & Algorithmic Modules

### A. Supervised ML Transaction Categorization
- **File**: `backend/app/ml/categorization_model.py`
- **Algorithm**: `RandomForestClassifier` (100 Decision Trees) + `TfidfVectorizer` (N-grams: unigrams and bigrams).
- **Categories**: Classifies across 11 main categories (*Food, Transport, Shopping, Bills, Entertainment, Healthcare, Education, Travel, Salary, Investment, Other*) and 24 subcategories.
- **Workflow**:
  1. **Text Normalization**: Strips numeric transaction IDs, noise words, and punctuation.
  2. **Merchant Extraction**: Deterministic lexical dictionary detects known entities (Swiggy, Zomato, Uber, Amazon, Blinkit, Shell, Netflix, Apollo, etc.).
  3. **Vectorization**: Transforms cleaned tokens into high-dimensional TF-IDF feature vectors.
  4. **Inference**: Computes class probabilities ($\hat{P}(C_k | x)$) across all classes. The argmax class is returned with a calibrated confidence percentage (80%–98%).
  5. **Amount Heuristic Profiler**: Analyzes transaction ticket size to associate with spending patterns (e.g., Food $< ₹300$ tagged as *Quick Snack/Beverage*, $> ₹1,500$ as *Bulk Grocery / Fine Dining*).

### B. Time-Series Cash Flow & Expense Forecasting
- **File**: `backend/app/ml/forecasting_model.py`
- **Algorithm**: L2-Regularized **Ridge Regression** ($\alpha = 1.0$) with Residual Volatility Bands.
- **Formulation**:
  - Predicts future monthly expenses ($\hat{E}_{t+k}$) and income ($\hat{I}_{t+k}$) using chronological time indices $X = [0, 1, \dots, n-1]^T$.
  - Computes residual variance on historical fit:
    $$\sigma_{\text{residuals}} = \sqrt{\frac{1}{n} \sum_{t=1}^{n} (E_t - \hat{E}_t)^2}$$
  - Generates 90% confidence bands ($z = 1.645$):
    $$\text{Upper Bound} = \hat{E}_{t+k} + 1.645 \cdot \sigma_{\text{residuals}}$$
    $$\text{Lower Bound} = \max\left(0, \hat{E}_{t+k} - 1.645 \cdot \sigma_{\text{residuals}}\right)$$
  - Returns expected net monthly savings surplus and trend trajectory (increasing, decreasing, or stable).

### C. Multi-Factor Financial Risk Scoring Engine
- **File**: `backend/app/services/risk_service.py`
- **Output**: Overall Financial Health Score ($0 - 100$) and 4 discrete risk badges (*Low, Medium, High*).
- **Mathematical Formulations**:
  1. **Discretionary Spending Ratio**:
     $$\text{Discretionary \%} = \frac{\text{Food} + \text{Shopping} + \text{Entertainment} + \text{Travel}}{\text{Total Expenses}} \times 100$$
     - *Safe*: $< 38\%$, *Moderate*: $38\% - 55\%$, *High*: $> 55\%$.
  2. **Savings Rate**:
     $$\text{Savings Rate} = \frac{\text{Total Income} - \text{Total Expenses}}{\text{Total Income}} \times 100$$
     - *Optimal*: $\ge 28\%$, *Moderate*: $15\% - 28\%$, *High Risk*: $< 15\%$.
  3. **Debt-to-Income / Fixed Commitments (DTI)**:
     $$\text{DTI} = \frac{\text{Loan EMIs} + \text{Credit Minimums} + \text{Fixed Utility Obligations}}{\text{Total Income}} \times 100$$
  4. **Emergency Liquidity Runway (Months)**:
     $$\text{Runway} = \frac{\text{Emergency Savings} + 0.4 \times \text{Liquid Investments} + \text{Monthly Savings}}{\text{Monthly Expense Burn Rate}}$$
     - *Safe*: $\ge 6\text{ months}$; *Dangerous*: $< 2\text{ months}$.

### D. Grounded Conversational AI Assistant
- **File**: `backend/app/services/ai_service.py`
- **Architecture**: Retrieval-Augmented Structured Reasoning over the active database snapshot.
- **Key Capabilities**:
  - Real-time aggregation of active monthly cash flow without model hallucinations.
  - Category breakdown and Month-over-Month (MoM) variance analysis.
  - 50/30/20 budget rule auditing (50% Needs, 30% Wants, 20% Savings).
  - Dynamic interactive chip suggestions guiding user financial choices.

### E. Smart Receipt & Invoice OCR Document Extractor
- **File**: `backend/app/services/receipt_service.py`
- **Architecture**: `PIL` image preprocessing + `pytesseract` OCR + multi-pass regex entity extraction.
- **Key Capabilities**:
  - Automatically parses vendor/merchant name, date, subtotal, taxes (GST/VAT), and line items.
  - Maps extracted entities into structured JSON for one-click verification and insertion into the transaction ledger.

---

## 5. Database Schema & Data Models

Implemented in `backend/app/models/models.py` via SQLAlchemy ORM:

```mermaid
erDiagram
    USERS ||--o{ TRANSACTIONS : logs
    USERS ||--o{ FINANCIAL_GOALS : tracks
    USERS ||--o{ INVESTMENTS : holds
    USERS ||--o{ RECEIPTS : uploads
    USERS ||--o{ CHAT_MESSAGES : sends
    USERS ||--|| USER_SETTINGS : configures

    USERS {
        int id PK
        string email UK
        string hashed_password
        string full_name
        boolean is_active
        datetime created_at
    }

    TRANSACTIONS {
        int id PK
        int user_id FK
        string date
        string description
        float amount
        string type
        string category
        string payment_method
        text notes
    }

    FINANCIAL_GOALS {
        int id PK
        int user_id FK
        string name
        float target_amount
        float current_amount
        string target_date
        float monthly_contribution
        string status
    }

    INVESTMENTS {
        int id PK
        int user_id FK
        string name
        string type
        float invested_amount
        float current_value
        string purchase_date
    }

    RECEIPTS {
        int id PK
        int user_id FK
        string filename
        string merchant
        float amount
        float tax
        text items_json
        string status
    }

    USER_SETTINGS {
        int id PK
        int user_id FK
        string currency
        float monthly_budget
        string risk_tolerance
        boolean dark_mode
    }
```

---

## 6. Frontend Structure & Page Navigation

The frontend is organized inside `frontend/src/` with clear separation of concerns:

- **Layout**: `layouts/DashboardLayout.jsx` provides persistent responsive sidebar navigation, user account status, theme toggling, and notifications.
- **Pages**:
  - `pages/DashboardPage.jsx`: Executive financial summary cards, cash-flow trend chart, spending donut breakdown, and real-time AI insight cards.
  - `pages/TransactionsPage.jsx`: Filterable, searchable transaction ledger with manual add and auto-categorization.
  - `pages/AICategorizationPage.jsx`: Interactive ML sandbox for testing real-time NLP classification with confidence scores and keyword extraction.
  - `pages/ForecastPage.jsx`: 3-month predictive cash-flow forecasting graphs with upper and lower volatility bounds.
  - `pages/RiskCenterPage.jsx`: Visual 0–100 health gauge, 4-tier risk indicators, and customized mitigation action recommendations.
  - `pages/AIAssistantPage.jsx`: Full-featured conversational financial chat interface with context grounding.
  - `pages/GoalsPage.jsx`: Goal milestone progress bars, completion timelines, and monthly contribution calculators.
  - `pages/InvestmentsPage.jsx`: Multi-asset portfolio tracker (Stocks, Mutual Funds, Fixed Deposits, Gold) with net return calculations.
  - `pages/ReceiptScannerPage.jsx`: Drag-and-drop OCR invoice scanner with automated line-item extraction.
  - `pages/AIArchitecturePage.jsx`: Built-in live architectural documentation page explaining all ML models and accuracy metrics.
  - `pages/SettingsPage.jsx`: Currency preferences, monthly budget targets, and profile configuration.

---

## 7. Single-Click Execution Architecture (`start.bat`)

The project includes an intelligent single-file execution script: **`start.bat`**.

### Architecture of `start.bat`:
1. **Process Isolation via Subroutines**:
   - `start.bat backend` initiates the FastAPI Uvicorn ASGI server in its own titled window.
   - `start.bat frontend` initiates the Vite React dev server in its own titled window.
2. **Environment Auto-Detection**:
   - Checks for local `.venv` or system Python (`Python 3.10+`).
   - Verifies Node.js / `npm` availability.
3. **Port Conflict Elimination**:
   - Queries `netstat` and automatically kills any lingering processes on ports `8000` and `5173`.
4. **Health Check & Browser Automation**:
   - Polls `http://127.0.0.1:8000/api/health` using native PowerShell commands.
   - Launches the user's default browser directly to `http://localhost:5173`.
5. **Clean Session Teardown**:
   - Pressing any key in the master controller terminates both child processes cleanly and frees network ports.

---

## 8. Quick Start Guide

### Prerequisites
- **Python**: Version 3.10 or 3.11 installed.
- **Node.js**: Version 18+ and `npm` installed.

### Launching the Application
Double-click:
```cmd
start.bat
```

### Default Demo Account Credentials
- **Email**: `demo@finsight.ai`
- **Password**: `Demo@123`
*(Pre-loaded with 6 months of diverse income, expenditure, investment, and goal data for user **Rahul Sharma**).*

### Key Service Endpoints
- **Frontend Web UI**: [http://localhost:5173](http://localhost:5173)
- **FastAPI Backend Server**: [http://127.0.0.1:8000](http://127.0.0.1:8000)
- **Interactive OpenAPI / Swagger Documentation**: [http://127.0.0.1:8000/docs](http://127.0.0.1:8000/docs)
- **Backend Health Check**: [http://127.0.0.1:8000/api/health](http://127.0.0.1:8000/api/health)
