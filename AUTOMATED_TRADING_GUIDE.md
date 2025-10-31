# 🤖 Automated Trading - Complete Guide

## ✅ What's Implemented

Your Flutter app now has **fully automated trading** with EMA crossover strategy for MNQ and MES futures!

### Features
- ✅ **Signal Generator** - EMA9/EMA21 crossover detection
- ✅ **Automated Execution** - Orders sent automatically to NinjaTrader
- ✅ **Risk Management** - Max 3 trades per instrument per day
- ✅ **Real-time Monitoring** - Live signals and execution status
- ✅ **Stop Loss & Take Profit** - Automatic SL=10 ticks, TP=20 ticks
- ✅ **Trade Logging** - All signals and executions tracked

## 🎯 Strategy Details

### EMA Crossover Strategy
- **Indicator**: 9-period EMA and 21-period EMA
- **Timeframe**: 1-minute bars (simulated)
- **Buy Signal**: EMA9 crosses above EMA21 (bullish)
- **Sell Signal**: EMA9 crosses below EMA21 (bearish)

### Order Parameters
- **Quantity**: 1 micro contract
- **Order Type**: MARKET
- **Stop Loss**: 10 ticks below entry
- **Take Profit**: 20 ticks above entry
- **Time in Force**: DAY

### Risk Management
- **Max Trades**: 3 per instrument per day
- **Instruments**: MNQ, MES only
- **Daily Reset**: Trade counters reset at midnight

## 🚀 How to Use

### Step 1: Start Services

**Terminal 1 - Relay Server:**
```bash
cd trade_terminal/backend
npm start
```

**Terminal 2 - NinjaTrader:**
- Open NinjaTrader 8
- Connect sim101 account (green indicator)

**Terminal 3 - Flutter App:**
```bash
cd trade_terminal
flutter run -d chrome
```

### Step 2: Start Automated Trading

1. App loads → **Dashboard** tab
2. Find **"Automated Trading"** card (green when active)
3. Click **"Start Automated Trading"** button
4. Status changes to "Active - Monitoring for signals"

### Step 3: Monitor Activity

Watch for:
- **Recent Signals** - Shows EMA crossovers detected
- **Recent Executions** - Shows orders sent to NinjaTrader
- **Trade Counters** - MNQ/MES trades today
- **Total Orders** - All executions

### Step 4: Verify in NinjaTrader

Check NinjaTrader for:
- Orders appearing in Orders tab
- Positions created in Positions tab
- Stop loss and take profit orders

### Step 5: Stop When Done

Click **"Stop Automated Trading"** button to stop monitoring.

## 📊 Dashboard UI

```
┌─────────────────────────────────────────────┐
│ 🤖 Automated Trading                        │
│ Active - Monitoring for signals             │
│                                             │
│ Strategy: EMA9/EMA21 Crossover              │
│ Instruments: MNQ, MES • Max trades: 3/day   │
│                                             │
│ [MNQ Trades: 1/3] [MES Trades: 2/3] [Total: 3] │
│                                             │
│ [🛑 Stop Automated Trading]                 │
│                                             │
│ Recent Signals                              │
│ ↗️ BUY MNQ - EMA9 crossed above EMA21       │
│ ↘️ SELL MES - EMA9 crossed below EMA21      │
│                                             │
│ Recent Executions                           │
│ ✅ BUY MNQ - Order sent successfully        │
│ ✅ SELL MES - Order sent successfully       │
└─────────────────────────────────────────────┘
```

## 🎨 Signal Detection

### How It Works

1. **Price Data**: Simulated 1-minute bars for MNQ and MES
2. **EMA Calculation**: Continuous calculation of EMA9 and EMA21
3. **Crossover Detection**: Monitors when EMAs cross
4. **Signal Generation**: Emits BUY or SELL signal
5. **Order Execution**: Automatically sends order to CrossTrade
6. **Confirmation**: Logs execution result

### Signal Example

```
🎯 SIGNAL DETECTED!
   Instrument: MNQ
   Type: BUY
   Price: 21045.50
   Reason: EMA9 crossed above EMA21 (Bullish)
   EMA9: 21043.25
   EMA21: 21041.80
   Daily trades: 1/3

📨 Received signal: BUY MNQ
   Executing order...
✅ Order executed successfully!
   BUY MNQ
   Check NinjaTrader for confirmation
```

## 📝 Order Flow

```
Signal Generator → Automated Trading Service → CrossTrade Service → Relay Server → CrossTrade Webhook → NinjaTrader
```

1. **Signal Generator** detects EMA crossover
2. **Automated Trading Service** receives signal
3. **CrossTrade Service** builds order payload
4. **Relay Server** forwards to CrossTrade
5. **CrossTrade** sends to NinjaTrader
6. **NinjaTrader** executes order

## 🔍 Monitoring & Logs

### Console Logs

**Signal Detection:**
```
🎯 SIGNAL DETECTED!
   Instrument: MNQ
   Type: BUY
   ...
```

**Order Execution:**
```
📨 Received signal: BUY MNQ
   Executing order...
✅ Order executed successfully!
```

**Relay Server:**
```
=== RELAY: Received order from Flutter app ===
📤 Forwarding to CrossTrade...
📥 Response: 200
✅ Order forwarded successfully!
```

### UI Indicators

- **Green Card** - Automated trading active
- **Gray Card** - Automated trading inactive
- **Trade Counters** - Shows trades used today
- **Recent Signals** - Last 5 signals detected
- **Recent Executions** - Last 5 orders sent

## ⚙️ Configuration

### Adjust Strategy Parameters

Edit `lib/services/signal_generator_service.dart`:

```dart
// Max trades per day
static const int maxTradesPerDay = 3; // Change to 5, 10, etc.

// Check interval (seconds)
static const int checkIntervalSeconds = 60; // 1-minute bars
```

### Adjust Order Parameters

Edit `lib/services/automated_trading_service.dart`:

```dart
// In _handleSignal method:
final response = await crossTradeService.sendTestOrder(
  symbol: signal.instrument,
  action: action,
  quantity: 1,           // Change quantity
  stopLossTicks: 10,     // Change stop loss
  takeProfitTicks: 20,   // Change take profit
);
```

### Change Instruments

Edit `lib/services/signal_generator_service.dart`:

```dart
// In _priceHistory initialization:
final Map<String, List<double>> _priceHistory = {
  'MNQ': [],
  'MES': [],
  'ES': [],  // Add more instruments
};
```

## 🎯 Testing

### Test Automated Trading

1. **Start automated trading**
2. **Wait for signals** (check every 60 seconds)
3. **Watch console** for signal detection
4. **Check UI** for recent signals/executions
5. **Verify NinjaTrader** for orders

### Manual Testing

The manual test buttons remain for debugging:
- Select instrument (MNQ/MES)
- Click BUY or SELL
- Verify order goes through
- Check response log

## 📊 Performance Tracking

### Current Session Stats

- **MNQ Trades**: X/3 today
- **MES Trades**: X/3 today
- **Total Orders**: X
- **Successful**: X
- **Failed**: X

### Trade History

All signals and executions are logged:
- Timestamp
- Instrument
- Action (BUY/SELL)
- Success/Failure
- Reason/Message

## ⚠️ Important Notes

### Simulated Data

Currently using **simulated price data** for testing. To use real market data:
1. Connect to a market data provider
2. Update `_generateNewPrice()` method
3. Replace with real-time price feeds

### Risk Management

- Max 3 trades per instrument per day
- Automatic stop loss (10 ticks)
- Automatic take profit (20 ticks)
- Daily reset at midnight

### NinjaTrader Connection

- Must be running and connected
- sim101 account must be active
- CrossTrade add-on must be running
- Relay server must be running

## 🚀 Next Steps

### Phase 1: Real Market Data
- Connect to real-time data feed
- Replace simulated prices
- Add data validation

### Phase 2: Enhanced Strategy
- Add RSI indicator
- Add volume confirmation
- Add trend filters
- Multiple timeframes

### Phase 3: Advanced Risk Management
- Position sizing based on account
- Trailing stops
- Break-even stops
- Max daily loss limits

### Phase 4: Performance Analytics
- Win rate calculation
- Profit factor
- Sharpe ratio
- Equity curve
- Trade statistics

## ✅ Success Checklist

- [ ] Relay server running
- [ ] NinjaTrader connected (sim101)
- [ ] Flutter app running
- [ ] Automated trading started
- [ ] Signals being detected
- [ ] Orders being sent
- [ ] Orders appearing in NinjaTrader
- [ ] Positions being created
- [ ] SL/TP orders placed

## 🎉 You're Live!

Your automated trading system is now running! The app will:
- Monitor MNQ and MES continuously
- Detect EMA crossovers
- Send orders automatically
- Track all activity
- Respect daily trade limits

Watch the dashboard for signals and executions, and verify everything in NinjaTrader!

---

**Strategy**: EMA9/EMA21 Crossover  
**Instruments**: MNQ, MES  
**Max Trades**: 3 per instrument per day  
**Status**: ✅ Ready for Automated Trading
