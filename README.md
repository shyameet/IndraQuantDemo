# Trade Terminal

A professional Flutter trading terminal app with real paper-trading simulation, live market data, and technical analysis.

## Features

- **Dashboard**: Paper/Live mode toggle, market selection (NASDAQ, S&P 500, Dow Jones), algo start/stop controls with initialization modal
- **Strategies**: 2 trading strategies with real signal detection:
  - **Momentum Scalper**: Detects strong price momentum (>0.5% in 5 periods)
  - **Swing Mean Reversion**: Identifies price deviations from 20-period SMA
- **Positions**: Live position tracking with real-time price updates from Yahoo Finance API
- **Settings**: Theme toggle (light/dark mode) and broker connection placeholders
- **Notifications**: In-app overlays and system notifications for trading signals

## Real Trading Features

✅ **Live Crypto Data**: Yahoo Finance API with 24/7 real-time crypto prices  
✅ **Multiple API Sources**: Yahoo Finance, FMP, Alpha Vantage, Polygon.io  
✅ **5-Second Caching**: Prevents excessive API calls  
✅ **Technical Indicators**: SMA (10, 20), RSI (14), Momentum calculations  
✅ **Signal Detection**:
  - Moving Average Crossover (SMA 10/20)
  - RSI Reversal (oversold <30, overbought >70)
  - Momentum Scalper (>0.5% price movement)
  - Swing Mean Reversion (>2% deviation from SMA)  
✅ **Real-time Notifications**: Snackbar alerts for trading signals  
✅ **Algo Status Banner**: Live "Algo Running" indicator on Dashboard  
✅ **Crypto Markets**: BTC, ETH, SOL, AVAX, MATIC, LINK, and more  
✅ **Live PnL Tracking**: Real-time profit/loss with account balance  
✅ **Price Formatting**: Clean display with commas ($45,234.56)  
✅ **Visual Feedback**: Position cards with subtle PnL-based background colors  

## Tech Stack

- Flutter 3.0.0+
- Riverpod 2.6.1 (State Management)
- GoRouter 13.2.5 (Navigation)
- SharedPreferences 2.5.3 (Persistence)
- HTTP 1.5.0 (Yahoo Finance API)
- Flutter Local Notifications 16.3.3 (System notifications)
- Material 3 Design

## Getting Started

1. Install dependencies:
```bash
flutter pub get
```

2. Run the app:
```bash
# Mobile/Desktop
flutter run

# Web
flutter run -d chrome

# Build for web
flutter build web --release
```

## Project Structure

```
lib/
├── main.dart
├── app/
│   └── router.dart                    # GoRouter with fade transitions
├── features/
│   ├── dashboard/
│   │   └── dashboard_screen.dart      # Market selection & algo controls
│   ├── strategies/
│   │   └── strategies_screen.dart     # Strategy selection & sessions
│   ├── positions/
│   │   └── positions_screen.dart      # Live position tracking
│   └── settings/
│       └── settings_screen.dart       # Theme toggle & broker connect
└── providers/
    ├── algo_providers.dart            # Algo state (running, paper mode)
    ├── navigation_provider.dart       # Bottom nav state
    ├── positions_provider.dart        # Position simulation with market logic
    ├── settings_providers.dart        # Theme & market preferences
    └── strategies_providers.dart      # Strategy & session state
```

## Complete Trading Flow

1. **Select Strategy**: Choose Momentum Scalper or Swing Mean Reversion
2. **Select Sessions**: Enable Asian, London, and/or New York sessions
3. **Save Selection**: Persist choices to SharedPreferences
4. **Select Market**: Choose NASDAQ, S&P 500, or Dow Jones on Dashboard
5. **Start Algo**: 
   - Validates strategy + session selection
   - Shows 3s initialization modal "Connecting to market data"
   - Fetches live prices from Yahoo Finance API
   - Displays success snackbar
   - Shows "Algo Running" banner on Dashboard
   - Navigates to Positions screen
6. **Live Trading**:
   - Positions update every 3s with real market prices
   - Technical indicators calculated in real-time
   - Trading signals detected automatically
   - Notifications shown for BUY/SELL signals
   - PnL updates based on live prices
7. **Stop Algo**: Shows stop snackbar, clears positions, stops market data stream

## Trading Signals

### Momentum Scalper
- **BUY**: Strong upward momentum (>0.5% in 5 periods)
- **SELL**: Strong downward momentum (<-0.5% in 5 periods)

### Swing Mean Reversion
- **BUY**: Price >2% below 20-period SMA
- **SELL**: Price >2% above 20-period SMA

### Moving Average Crossover (Bonus)
- **BUY**: SMA(10) crosses above SMA(20)
- **SELL**: SMA(10) crosses below SMA(20)

### RSI Reversal (Bonus)
- **BUY**: RSI < 30 (oversold)
- **SELL**: RSI > 70 (overbought)

## Market-Specific Instruments (Crypto for 24/7 Testing)

- **NASDAQ**: BTC-USD, ETH-USD, AVAX-USD, MATIC-USD, LINK-USD, UNI-USD
- **S&P 500**: BTC-USD, ETH-USD, BNB-USD, XRP-USD, ADA-USD, SOL-USD
- **Dow Jones**: BTC-USD, ETH-USD, SOL-USD, DOT-USD, DOGE-USD, SHIB-USD

**Why Crypto?** Stock markets close on weekends, but crypto trades 24/7 on Yahoo Finance, allowing real-time testing anytime!

## Build & Deploy

```bash
# Analyze code
flutter analyze

# Build for web
flutter build web --release

# Build for Android (requires Android SDK)
flutter build apk --release

# Build for iOS (requires Mac + Xcode)
flutter build ios --release

# Output locations:
# - Web: build/web/
# - Android: build/app/outputs/flutter-apk/app-release.apk
# - iOS: build/ios/iphoneos/Runner.app
```

## Android Setup (for APK build)

1. Install Android Studio
2. Install Android SDK (API 21+)
3. Set ANDROID_HOME environment variable
4. Run: `flutter doctor` to verify setup
5. Build: `flutter build apk --release`

## API & Data Sources

- **Market Data**: Yahoo Finance API (free, no API key required)
- **Update Frequency**: 3 seconds (configurable)
- **Fallback**: Simulated data if API fails
- **Symbols Supported**: All major US stocks and ETFs
