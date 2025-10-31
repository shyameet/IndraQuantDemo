# 🚀 Quick Test Guide - 5 Minutes to First Order

## ⚡ Fast Track Setup

### Step 1: Configure Endpoint (30 seconds)

Open `lib/services/crosstrade_service.dart` and update line 8:

```dart
static const String _baseUrl = 'http://localhost:YOUR_PORT';
```

Replace `YOUR_PORT` with your CrossTrade bridge port (e.g., 8080, 3000, etc.)

### Step 2: Start Services (1 minute)

```bash
# Terminal 1: Start CrossTrade bridge
# (Follow your CrossTrade documentation)

# Terminal 2: Start NinjaTrader
# Open NinjaTrader 8 and connect to SIM account

# Terminal 3: Run the app
cd trade_terminal
flutter run -d chrome
```

### Step 3: Test Connection (30 seconds)

1. App opens → Dashboard tab
2. Click **"Test Connection"** button
3. Wait for status update
4. ✅ Should show "Connected"

### Step 4: Send Test Order (1 minute)

1. Select **MNQ** or **MES**
2. Click **BUY** button (green)
3. Watch for snackbar: "✅ Order sent!"
4. Check **Response Log** section
5. Verify SUCCESS status

### Step 5: Verify in NinjaTrader (1 minute)

1. Open NinjaTrader platform
2. Go to **Orders** tab
3. ✅ See new MNQ/MES order
4. Go to **Positions** tab
5. ✅ See position after fill
6. ✅ See Stop Loss order (10 ticks)
7. ✅ See Take Profit order (20 ticks)

## ✅ Success!

If you see:
- ✅ "Connected" status in app
- ✅ SUCCESS in response log
- ✅ Order in NinjaTrader
- ✅ Position created
- ✅ SL/TP orders active

**You're ready to build automated trading logic!**

## ❌ Troubleshooting

### Connection Failed
```
❌ Status: Failed
```

**Fix**:
1. Check CrossTrade bridge is running
2. Verify port number in code
3. Test manually: `http://localhost:YOUR_PORT/health`

### Order Failed
```
❌ Order failed: Connection error
```

**Fix**:
1. Test connection first
2. Check CrossTrade logs
3. Verify NinjaTrader is connected
4. Check console for detailed error

### Order Not in NinjaTrader
```
✅ Order sent! (but not in NinjaTrader)
```

**Fix**:
1. Check NinjaTrader connection status
2. Verify account permissions
3. Check instrument availability
4. Review CrossTrade bridge logs

## 📱 App Layout

```
┌─────────────────────────────────────┐
│  Dashboard  │ Positions │ Settings  │ ← 3 Tabs
├─────────────────────────────────────┤
│                                     │
│  ✅ CrossTrade Connection           │
│  Status: Connected                  │
│  [Test Connection]                  │
│                                     │
│  Select Instrument                  │
│  [MNQ ✓]  [MES]                     │
│                                     │
│  Send Test Order                    │
│  [BUY MNQ]  [SELL MNQ]              │
│                                     │
│  CrossTrade Response Log            │
│  [SUCCESS] 14:23:45  BUY MNQ        │
│  Request: {"symbol":"MNQ",...}      │
│  Response: Status: 200              │
│  ✅ Order sent to NinjaTrader       │
│                                     │
└─────────────────────────────────────┘
```

## 🎯 What to Test

### Test 1: Connection
- [ ] Click "Test Connection"
- [ ] See "Connected" status
- [ ] Green checkmark icon appears

### Test 2: MNQ Buy Order
- [ ] Select MNQ
- [ ] Click BUY button
- [ ] See success snackbar
- [ ] Check response log
- [ ] Verify in NinjaTrader

### Test 3: MES Sell Order
- [ ] Select MES
- [ ] Click SELL button
- [ ] See success snackbar
- [ ] Check response log
- [ ] Verify in NinjaTrader

### Test 4: Multiple Orders
- [ ] Send 3-5 orders
- [ ] Check response log shows all
- [ ] Verify all in NinjaTrader
- [ ] Check positions tab

## 📊 Expected Order Payload

```json
{
  "symbol": "MNQ",
  "action": "BUY",
  "quantity": 1,
  "orderType": "MARKET",
  "stopLossTicks": 10,
  "takeProfitTicks": 20
}
```

## 🎉 Next Steps

Once test orders work:

1. **Understand the flow**
   - App → CrossTrade → NinjaTrader
   - HTTP POST to `/order` endpoint
   - Response logged in app

2. **Build automation**
   - Add indicator logic
   - Detect trading signals
   - Auto-send orders on signals

3. **Add risk management**
   - Position sizing
   - Daily loss limits
   - Max positions per instrument

4. **Enhance features**
   - More order types
   - Order modification
   - Trade history
   - Performance metrics

## 📞 Need Help?

Check these files:
- **FUTURES_ONLY_SETUP.md** - Complete setup guide
- **CROSSTRADE_SETUP.md** - CrossTrade details
- **REFACTOR_COMPLETE.md** - What changed

Console output shows detailed logs for debugging.

---

**Time to First Order**: ~5 minutes  
**Difficulty**: Easy  
**Prerequisites**: CrossTrade bridge + NinjaTrader running
