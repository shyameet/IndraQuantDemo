# 🚀 CrossTrade Webhook - Quick Start (2 Minutes)

## ⚡ Fast Setup

### Step 1: Check Account Name (30 seconds)

Open `lib/services/crosstrade_service.dart` line 10:

```dart
static const String _account = 'sim101';
```

✅ If your NinjaTrader account is `sim101`, you're good!  
⚠️ If different, update it to match your account name exactly.

### Step 2: Start NinjaTrader (30 seconds)

1. Open NinjaTrader 8
2. Connect to SIM account
3. ✅ Verify green connection indicator

### Step 3: Run the App (30 seconds)

```bash
cd trade_terminal
flutter run -d chrome
```

Wait for app to load...

### Step 4: Send Test Order (30 seconds)

1. App opens → **Dashboard** tab
2. Select **MNQ**
3. Click **BUY** button (green)
4. ✅ See snackbar: "Order sent!"

### Step 5: Verify in NinjaTrader (30 seconds)

1. Open NinjaTrader
2. Check **Orders** tab
3. ✅ See new MNQ BUY order
4. Check **Positions** tab
5. ✅ See position after fill

## ✅ Success!

If you see:
- ✅ Snackbar notification in app
- ✅ SUCCESS in response log
- ✅ Order in NinjaTrader Orders tab
- ✅ Position in NinjaTrader Positions tab

**You're ready to automate!** 🎉

## ❌ Quick Troubleshooting

### No Order in NinjaTrader?

**Check 1**: Account name matches
```dart
// In crosstrade_service.dart
static const String _account = 'sim101'; // Must match exactly!
```

**Check 2**: NinjaTrader is connected
- Look for green indicator in NinjaTrader
- Reconnect if needed

**Check 3**: Console output
- Look for error messages
- Check response status code

### Connection Failed?

**Check 1**: Internet connection
- Webhook requires internet
- Test: Open https://app.crosstrade.io in browser

**Check 2**: NinjaTrader running
- Must be open and connected
- Check connection status

## 📊 What Happens

```
1. You click BUY button
   ↓
2. App sends HTTP POST to CrossTrade webhook
   URL: https://app.crosstrade.io/v1/send/xmWeGY7b/...
   Body: command=PLACE;account=sim101;instrument=MNQ;...
   ↓
3. CrossTrade forwards to NinjaTrader
   ↓
4. NinjaTrader executes order
   ↓
5. Position appears in NinjaTrader
```

## 📝 Order Details

### Default Test Order
- **Instrument**: MNQ (Micro Nasdaq)
- **Action**: BUY
- **Quantity**: 1 contract
- **Type**: MARKET (immediate)
- **Stop Loss**: 10 ticks below entry
- **Take Profit**: 20 ticks above entry

### Payload Format (Plain/Text)
```
command=PLACE;
account=sim101;
instrument=MNQ;
action=BUY;
qty=1;
order_type=MARKET;
tif=DAY;
stop_loss_ticks=10;
take_profit_ticks=20;
```

## 🎯 Test Both Instruments

### Test MNQ
1. Select **MNQ**
2. Click **BUY**
3. ✅ Verify in NinjaTrader

### Test MES
1. Select **MES**
2. Click **SELL**
3. ✅ Verify in NinjaTrader

## 🔄 Next Steps

Once orders work:

1. **Test multiple orders**
   - Send 3-5 orders
   - Verify all appear in NinjaTrader

2. **Test both actions**
   - Try BUY orders
   - Try SELL orders

3. **Check stop loss/take profit**
   - Verify SL order exists (10 ticks)
   - Verify TP order exists (20 ticks)

4. **Build automation**
   - Add indicator logic
   - Auto-send on signals
   - Implement risk management

## 📞 Need Help?

### Check Console
Look for these messages:
```
✅ Order sent successfully to CrossTrade!
   Check NinjaTrader for position confirmation
```

### Check Response Log
In app Dashboard:
- Should show SUCCESS status
- Status code: 200
- Response body from CrossTrade

### Check NinjaTrader
- Orders tab: See pending/filled orders
- Positions tab: See open positions
- Log tab: See execution details

## ✅ Validation

- [ ] App runs without errors
- [ ] Dashboard loads correctly
- [ ] BUY button sends order
- [ ] Snackbar appears
- [ ] Response log shows SUCCESS
- [ ] Order in NinjaTrader Orders tab
- [ ] Position in NinjaTrader Positions tab
- [ ] Stop loss order created
- [ ] Take profit order created

## 🎉 Ready!

Your app is now sending real orders to NinjaTrader via CrossTrade webhook!

**Time to first order**: ~2 minutes  
**Difficulty**: Easy  
**Prerequisites**: NinjaTrader running with SIM account

---

**Webhook**: `https://app.crosstrade.io/v1/send/xmWeGY7b/n3nBaEsWyBkl2SN_qsjdg`  
**Account**: `sim101`  
**Status**: ✅ Ready to Trade
