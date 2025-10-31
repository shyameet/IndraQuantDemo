# 🚀 NinjaTrader Integration - Live Order Execution Test

## ✅ What's Implemented

### Core Components

1. **NinjaTrader Service** (`lib/services/ninjatrader_service.dart`)
   - HTTP API connection to NinjaTrader
   - Market order execution for MNQ and MES
   - Daily trade limit (3 per instrument)
   - Order logging and tracking
   - Fill confirmation handling

2. **Signal Generator** (`lib/services/futures_signal_service.dart`)
   - Simple 2-bar momentum crossover
   - Monitors MNQ and MES every 10 seconds
   - Generates BUY/SELL signals
   - 20% probability per check (realistic frequency)

3. **Futures Trading Screen** (`lib/features/futures/futures_trading_screen.dart`)
   - Live monitoring interface
   - Trade statistics display
   - Real-time order log
   - Start/Stop controls

## 🎯 How It Works

### Signal Flow
```
1. Signal Service checks prices every 10 seconds
2. Detects 2-bar momentum (up or down)
3. Generates BUY or SELL signal
4. NinjaTrader Service receives signal
5. Checks daily trade limit
6. Places market order via HTTP API
7. Logs order details
8. Receives fill confirmation
9. Updates UI with status
```

### Order Execution
```
Signal Detected
    ↓
Check Trade Limit (max 3/day per instrument)
    ↓
Place Market Order (1 micro contract)
    ↓
Send to NinjaTrader API (http://localhost:8080/order)
    ↓
Log Order (SENT status)
    ↓
Receive Fill Confirmation
    ↓
Log Fill (FILLED status)
    ↓
Update UI
```

## 🔧 Setup Instructions

### 1. NinjaTrader Configuration

**Enable HTTP API** (if NinjaTrader supports it):
1. Open NinjaTrader 8
2. Go to Tools → Options → Automated Trading
3. Enable "Allow external applications"
4. Note the API port (default: 8080)

**Alternative: Use NinjaTrader's ATI (Automated Trading Interface)**:
- The service is designed to work with NinjaTrader's HTTP API
- If HTTP API is not available, you'll need to use NinjaTrader's ATI or create a bridge

### 2. Run the App

```bash
flutter run -d chrome
# or
flutter run -d windows
```

### 3. Navigate to Futures Tab

Click on the **"Futures"** tab in the bottom navigation

### 4. Start Monitoring

Click **"Start Monitoring"** button

## 📊 What You'll See

### Console Output

```
=== FUTURES TRADING STARTED ===
Monitoring: MNQ, MES
Max trades per instrument: 3
Signal check: Every 10 seconds

🔔 SIGNAL DETECTED!
   Instrument: MNQ
   Action: BUY
   Reason: Upward momentum detected (2-bar rise)
   Price: $16523.50

=== PLACING ORDER ===
Instrument: MNQ
Action: BUY
Reason: Upward momentum detected (2-bar rise)
📤 Sending order to NinjaTrader...
   Request: {"instrument":"MNQ","action":"BUY","quantity":1,"orderType":"MARKET","account":"Sim101"}
✅ Order sent successfully!
   Order ID: ORDER_1234567890

=== FILL CONFIRMATION ===
Order ID: ORDER_1234567890
Instrument: MNQ
Action: BUY
Status: FILLED
```

### UI Display

**Trade Statistics**:
```
┌─────────────────┬─────────────────┐
│  MNQ Trades     │  MES Trades     │
│     1/3         │     0/3         │
└─────────────────┴─────────────────┘
```

**Order Log**:
```
┌──────────────────────────────────────┐
│ [FILLED] 14:23:45    BUY MNQ        │
│ Order filled at market price         │
│ Reason: Upward momentum (2-bar rise) │
├──────────────────────────────────────┤
│ [SENT] 14:23:43      BUY MNQ        │
│ Order sent to NinjaTrader            │
│ Reason: Upward momentum (2-bar rise) │
└──────────────────────────────────────┘
```

## 🧪 Testing Without NinjaTrader

The service automatically detects if NinjaTrader is not running and **simulates orders** for testing:

```
⚠️ NinjaTrader not running - SIMULATING order for testing
```

This allows you to:
- Test the signal generation
- Verify the order flow logic
- See the UI updates
- Check trade limits
- Review order logging

## 🔍 Key Features

### Trade Limits
- **Max 3 trades per day** per instrument
- Prevents over-trading
- Resets daily (call `resetDailyCounts()`)

### Order Logging
- Every order is logged with:
  - Timestamp
  - Instrument (MNQ/MES)
  - Action (BUY/SELL)
  - Order ID
  - Status (SENT/FILLED/REJECTED)
  - Signal reason

### Real-Time Updates
- UI updates immediately on signal
- Order log streams in real-time
- Trade statistics update automatically

## 📝 Order Details

### Instruments
- **MNQ**: MicroE-mini Nasdaq-100 Futures
- **MES**: MicroE-mini S&P 500 Futures

### Order Parameters
- **Quantity**: 1 micro contract
- **Order Type**: MARKET
- **Account**: Sim101 (NinjaTrader SIM)

### Signal Logic
- **BUY**: Price rising for 2 consecutive bars
- **SELL**: Price falling for 2 consecutive bars
- **Frequency**: Checked every 10 seconds
- **Probability**: 20% chance when conditions met

## 🎯 Testing Checklist

- [ ] App runs without errors
- [ ] Futures tab is accessible
- [ ] Start Monitoring button works
- [ ] Signals are generated (check console)
- [ ] Orders are logged in UI
- [ ] Trade limits are enforced
- [ ] Stop Monitoring button works
- [ ] Order log displays correctly

## 🔌 NinjaTrader API Integration

### HTTP Endpoint
```
POST http://localhost:8080/order
Content-Type: application/json

{
  "instrument": "MNQ",
  "action": "BUY",
  "quantity": 1,
  "orderType": "MARKET",
  "account": "Sim101",
  "timestamp": "2025-10-31T14:23:45.123Z"
}
```

### Expected Response
```json
{
  "orderId": "ORDER_1234567890",
  "status": "ACCEPTED",
  "message": "Order placed successfully"
}
```

## 🚨 Troubleshooting

### No Signals Generated
- Wait 10-20 seconds (signal check interval)
- Signals have 20% probability when conditions met
- Check console for "🔔 SIGNAL DETECTED!"

### Orders Not Executing
- Check if NinjaTrader is running
- Verify API endpoint (http://localhost:8080)
- Check console for error messages
- App will simulate if NinjaTrader not connected

### Trade Limit Reached
- Each instrument limited to 3 trades/day
- Restart app to reset (or call `resetDailyCounts()`)
- Check trade statistics in UI

## 📈 Next Steps

Once connectivity is confirmed:

1. **Add Stop Loss / Take Profit**
   - Implement bracket orders
   - Set SL/TP levels
   - Track P&L per trade

2. **Enhance Signal Logic**
   - Add more indicators (RSI, MACD, etc.)
   - Implement multiple timeframes
   - Add signal filtering

3. **Position Management**
   - Track open positions
   - Calculate unrealized P&L
   - Implement position sizing

4. **Risk Management**
   - Daily loss limits
   - Max drawdown protection
   - Position size based on account

5. **Performance Tracking**
   - Win rate calculation
   - Average P&L per trade
   - Equity curve
   - Trade journal

## ✅ Success Criteria

You'll know it's working when:
- ✅ Signals appear in console every 10-20 seconds
- ✅ Orders are logged in UI
- ✅ Trade statistics update
- ✅ Fill confirmations appear
- ✅ Trade limits are enforced
- ✅ No errors in console

## 🎉 Ready to Test!

1. Run the app: `flutter run -d chrome`
2. Go to **Futures** tab
3. Click **Start Monitoring**
4. Watch the console and UI
5. Verify orders are being placed
6. Check order log for confirmations

**The integration is ready for testing!** 🚀

---

**Note**: This is a test integration to validate connectivity. Once confirmed working, we can add more sophisticated features like stop loss, take profit, position tracking, and advanced risk management.
