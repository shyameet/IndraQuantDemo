# ⚡ Futures Trading - Quick Start

## 🚀 Start Testing in 30 Seconds

### 1. Run the App
```bash
flutter run -d chrome
```

### 2. Go to Futures Tab
Click **"Futures"** in the bottom navigation (2nd tab)

### 3. Start Monitoring
Click the green **"Start Monitoring"** button

### 4. Watch It Work
- **Console**: Shows signals and orders
- **UI**: Displays order log and trade stats

## 📊 What Happens

Every 10 seconds:
1. System checks MNQ and MES prices
2. Detects momentum (2-bar rise/fall)
3. Generates BUY or SELL signal (20% chance)
4. Places order to NinjaTrader
5. Logs order details
6. Shows fill confirmation

## 🎯 Expected Output

### Console
```
🔔 SIGNAL DETECTED!
   Instrument: MNQ
   Action: BUY
   
=== PLACING ORDER ===
✅ Order sent successfully!

=== FILL CONFIRMATION ===
Status: FILLED
```

### UI
- Trade stats: "1/3" (1 trade out of 3 max)
- Order log: Shows SENT → FILLED
- Green snackbar: "✅ BUY MNQ - Order placed"

## 🔧 Without NinjaTrader

App works without NinjaTrader running:
- Orders are **simulated**
- Full functionality for testing
- Console shows: "⚠️ SIMULATING order"

## ✅ Success Checklist

- [ ] App running
- [ ] Futures tab open
- [ ] Monitoring started
- [ ] Signals appearing (wait 10-20 sec)
- [ ] Orders logged in UI
- [ ] Trade stats updating

## 🛑 To Stop

Click red **"Stop Monitoring"** button

## 📝 Key Info

- **Instruments**: MNQ (Nasdaq), MES (S&P 500)
- **Max Trades**: 3 per instrument per day
- **Signal Check**: Every 10 seconds
- **Order Size**: 1 micro contract
- **Account**: Sim101 (NinjaTrader SIM)

## 🎉 That's It!

Simple test to validate:
- Signal generation ✅
- Order placement ✅
- API connectivity ✅
- Order logging ✅
- Trade limits ✅

**Ready to test live order execution!** 🚀
