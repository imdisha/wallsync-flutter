# WallSync - Investment Intelligence Hub

A modern Flutter application designed for investors to track daily news and market updates using Perplexity AI.

## Features

### 7 Core Modules

1. **USA Housing Market** - Top 5 daily news updates on the US housing market
2. **Financial Events** - Top 5 financial events in USA, Japan, and EU with times and market impacts
3. **Japan Economy News** - Top 5 news updates on the Japanese economy
4. **Chinese Economy** - Key developments in the Chinese economy
5. **Bond Markets** - Top 2 news updates for USA, Japanese, and Chinese bond markets
6. **Earnings Today** - Top 10 USA companies with earnings today (EST times)
7. **Earnings Yesterday** - Top 10 USA companies with earnings yesterday and results

## Key Features

- ✅ Optional login (users can skip and use the app directly)
- ✅ Real-time news fetching using Perplexity AI API
- ✅ Local caching with SQLite database (1-hour cache validity)
- ✅ Beautiful, modern UI with gradient designs
- ✅ Pull-to-refresh functionality on all screens
- ✅ Loading states with shimmer effects
- ✅ Error handling with retry options

## Setup Instructions

1. **Install Flutter dependencies:**
   ```bash
   flutter pub get
   ```

2. **Run the app:**
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
├── main.dart                 # App entry point and splash screen
├── models/                   # Data models
│   ├── news_model.dart
│   ├── financial_event_model.dart
│   └── earning_model.dart
├── services/                 # API and database services
│   ├── perplexity_service.dart
│   └── database_service.dart
├── screens/                  # UI screens
│   ├── login_screen.dart
│   ├── dashboard_screen.dart
│   ├── housing_market_screen.dart
│   ├── financial_events_screen.dart
│   ├── japan_economy_screen.dart
│   ├── chinese_economy_screen.dart
│   ├── bond_markets_screen.dart
│   ├── earnings_today_screen.dart
│   └── earnings_yesterday_screen.dart
└── utils/
    └── response_parser.dart  # Response parsing utilities
```

## Dependencies

- `http` - For API calls to Perplexity
- `sqflite` - For local SQLite database
- `shared_preferences` - For storing login state
- `google_fonts` - For beautiful typography
- `shimmer` - For loading animations
- `intl` - For date/time formatting

## API Configuration

The app uses Perplexity AI API with the following configuration:
- Model: `sonar-pro`
- API Key is configured in `lib/services/perplexity_service.dart`

## Database

The app uses SQLite for local caching:
- Cache validity: 1 hour
- Automatic cache refresh on data fetch
- Cache is checked before making API calls

## UI/UX Features

- Gradient backgrounds for visual appeal
- Color-coded modules for easy identification
- Card-based layouts with shadows
- Responsive design
- Pull-to-refresh on all data screens
- Loading shimmer effects
- Error states with retry options

## Notes

- Login is optional - users can skip and continue directly to the dashboard
- Data is cached locally for faster loading and offline viewing
- All modules fetch real-time data from Perplexity AI
- The app is designed for daily use by investors tracking market news


