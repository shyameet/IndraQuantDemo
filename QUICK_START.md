# Quick Start Guide - Real-Time Crypto Trading

## 🚀 Start in 30 Seconds

### 1. Run the App
```bash
flutter run
```

### 2. Start Trading
1. Open **Dashboard** tab
2. Select a market (any)
3. Click **"Start Algo"**
4. Go to **Positions** tab

### 3. Watch It Work
**Console** (every 5 seconds):
```
⏰ Timer tick - fetching fresh prices...
💰 Price update: BTC-USD = $45234.56
📊 Broadcasting 6 price updates
🔄 Position updated: BTC-USD current price = $45234.56
✅ State updated with 5 positions
```

**UI**:
- Dashboard: Green "Crypto Market (24/7)" banner
- Positions: "🟢 LIVE CRYPTO" indicator
- Prices change every 5 seconds
- PnL updates automatically

## ✅ Success Checklist

- [ ] Console shows timer ticks every 5 seconds
- [ ] Console shows "Price update: ..." messages
- [ ] Console shows "Position updated: ..." messages
- [ ] Dashboard shows market status banner
- [ ] Positions show live crypto indicator
- [ ] Prices change in UI
- [ ] No errors in console

## 🐛 Troubleshooting

**Prices not updating?**
1. Check console for timer ticks
2. Verify algo is running (green banner)
3. Check internet connection
4. Restart algo

**No console output?**
1. Make sure algo is started
2. Check if positions exist
3. Verify symbols are correct

**Errors in console?**
1. Check internet connection
2. Wait 30 seconds (rate limit)
3. Try different market
4. Restart app

## 📚 Full Documentation

- **IMPLEMENTATION_SUMMARY.md** - Complete overview
- **REAL_TIME_UPDATES_FIXED.md** - Technical details
- **TEST_CRYPTO_DATA.md** - Testing guide

## 🎯 What You'll See

### Dashboard
```
┌─────────────────────────────────────────────────┐
│ ● 📊 Crypto Market (24/7 Trading)  Live • 3s ago│
│   Market Open • Always Active                   │
└─────────────────────────────────────────────────┘
```

### Positions
```
┌─────────────────────────────────────────────────┐
│ 🟢 LIVE CRYPTO                    $100,000.00   │
│                                   +$1,234.56     │
└─────────────────────────────────────────────────┘

● BTC-USD                                      BUY
  Current: $45,234.56
  PnL: +$234.56 (+0.52%)
```

### Console
```
🔄 Starting real-time updates for symbols: BTC-USD, ETH-USD...
📡 Fetching initial prices...
✅ Price received: BTC-USD = $45234.56

⏰ [15:30:50] Timer tick - fetching fresh prices...
💰 Price update: BTC-USD = $45245.12
💰 Price update: ETH-USD = $2346.89
📊 Broadcasting 6 price updates to listeners
✅ State refreshed, UI should update

📥 Received price updates for 6 symbols
🔄 Position updated: BTC-USD current price = $45245.12 (was $45234.56)
✅ State updated with 5 positions
```

## 🎉 That's It!

Your real-time crypto trading terminal is now running with:
- ✅ Live price updates every 5 seconds
- ✅ Real-time PnL calculations
- ✅ Trading signal detection
- ✅ Paper trading with real data
- ✅ 24/7 crypto market support

**Happy Trading!** 📈💰
