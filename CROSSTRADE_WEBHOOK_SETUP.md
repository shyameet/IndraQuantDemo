# 🌐 CrossTrade Webhook Integration - Complete Guide

## ✅ What's Implemented

Your Flutter app now sends orders directly to NinjaTrader via the **CrossTrade webhook**.

### Webhook Details
- **URL**: `https://app.crosstrade.io/v1/send/xmWeGY7b/n3nBaEsWyBkl2SN_qsjdg`
- **Format**: Plain/text (semicolon-delimited)
- **Account**: `sim101` (NinjaTrader SIM account)
- **Method**: HTTP POST

## 🎯 How It Works

```
Flutter App → CrossTrade Webhook → NinjaTrader
     ↓              ↓                    ↓
  BUY/SELL    HTTP POST           Order Executed
   Button      Plain/Text          Position Created
```

## 📤 Order Payload Format

### Example Payload (Plain/Text)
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

### Field Descriptions
- **command**: `PLACE` (place new order)
- **account**: Your NinjaTrader account name (e.g., `sim101`)
- **instrument**: Futures symbol (`MNQ` or `MES`)
- **action**: `BUY` or `SELL`
- **qty**: Number of contracts (default: 1)
- **order_type**: `MARKET` (immediate execution)
- **tif**: Time in force - `DAY` (good for trading day)
- **stop_loss_ticks**: Stop loss distance in ticks (default: 10)
- **take_profit_ticks**: Take profit distance in ticks (default: 20)

## 🔧 Configuration

### Account Name
Update in `lib/services/crosstrade_service.dart` line 10:

```dart
static const String _account = 'sim101';
```

Replace `sim101` with your actual NinjaTrader account name if different.

### API Key (Optional)
If you checked the "Manual Trader" box in CrossTrade, set your API key on line 13:

```dart
static const String? _apiKey = 'YOUR_KEY_HERE';
```

Otherwise, leave it as `null`:

```dart
static const String? _apiKey = null;
```

## 🚀 Testing Workflow

### Step 1: Ensure NinjaTrader is Running
1. Open NinjaTrader 8
2. Connect to your SIM account
3. Verify connection status (green indicator)

### Step 2: Run the Flutter App
```bash
cd trade_terminal
flutter run -d chrome
```

### Step 3: Test Connection
1. Go to **Dashboard** tab
2. Click **"Test Connection"** button
3. Wait for response
4. ✅ Should show "Connected"

### Step 4: Send Test Order
1. Select **MNQ** or **MES**
2. Click **BUY** button (green)
3. Watch for snackbar: "✅ Order sent!"
4. Check **Response Log** section

### Step 5: Verify in NinjaTrader
1. Open NinjaTrader platform
2. Go to **Orders** tab → See new order
3. Go to **Positions** tab → See position after fill
4. Check **Stop Loss** order (10 ticks below entry)
5. Check **Take Profit** order (20 ticks above entry)

## 📊 Expected Response

### Successful Order
```
Response status: 200
Response body: {"status":"success","orderId":"12345"}
```

### Failed Order
```
Response status: 400
Response body: {"status":"error","message":"Invalid instrument"}
```

## 🎨 UI Flow

### Dashboard View
```
┌─────────────────────────────────────┐
│ ✅ CrossTrade Connection            │
│ Status: Connected                   │
│ [Test Connection]                   │
└─────────────────────────────────────┘

┌─────────────────────────────────────┐
│ Select Instrument                   │
│ [MNQ ✓]  [MES]                      │
└─────────────────────────────────────┘

┌─────────────────────────────────────┐
│ Send Test Order                     │
│ Order: 1 contract, SL=10, TP=20     │
│ [BUY MNQ]  [SELL MNQ]               │
└─────────────────────────────────────┘

┌─────────────────────────────────────┐
│ CrossTrade Response Log             │
│                                     │
│ [SUCCESS] 14:23:45    BUY MNQ       │
│ Request:                            │
│ command=PLACE;                      │
│ account=sim101;                     │
│ instrument=MNQ;                     │
│ action=BUY;                         │
│ qty=1;                              │
│                                     │
│ Response: Status: 200               │
│ {"status":"success"}                │
│                                     │
│ ✅ Order sent to NinjaTrader        │
└─────────────────────────────────────┘
```

## 🔍 Troubleshooting

### Connection Failed
**Problem**: Cannot connect to CrossTrade webhook

**Solutions**:
1. Check internet connection
2. Verify webhook URL is correct
3. Test URL manually in browser or Postman
4. Check firewall settings

### Order Not Sent
**Problem**: Button clicked but no response

**Solutions**:
1. Check console output for errors
2. Verify NinjaTrader is running
3. Check account name is correct
4. Ensure instrument is valid (MNQ/MES)

### Order Not in NinjaTrader
**Problem**: Order sent successfully but not in NinjaTrader

**Solutions**:
1. Check NinjaTrader connection status
2. Verify account name matches exactly
3. Check instrument availability
4. Review NinjaTrader logs
5. Ensure CrossTrade is properly configured

### Invalid Response
**Problem**: Getting error response from CrossTrade

**Solutions**:
1. Check payload format (semicolon-delimited)
2. Verify all required fields are present
3. Check account name spelling
4. Verify instrument symbol (MNQ, MES)
5. Check action is BUY or SELL

## 📝 Code Implementation

### Service Location
`lib/services/crosstrade_service.dart`

### Key Methods

#### 1. Send Test Order
```dart
await crossTradeService.sendTestOrder(
  symbol: 'MNQ',
  action: 'BUY',
  quantity: 1,
  stopLossTicks: 10,
  takeProfitTicks: 20,
);
```

#### 2. Send Custom Order
```dart
await crossTradeService.sendOrder(
  symbol: 'MES',
  action: 'SELL',
  quantity: 2,
  orderType: 'MARKET',
  stopLossTicks: 15,
  takeProfitTicks: 30,
);
```

#### 3. Test Connection
```dart
final isConnected = await crossTradeService.testConnection();
```

## 🎯 Order Parameters

### Default Test Order
- **Symbol**: MNQ (Micro Nasdaq)
- **Action**: BUY
- **Quantity**: 1 contract
- **Order Type**: MARKET
- **Stop Loss**: 10 ticks below entry
- **Take Profit**: 20 ticks above entry
- **Time in Force**: DAY

### Customizable Parameters
- **Symbol**: MNQ, MES
- **Action**: BUY, SELL
- **Quantity**: 1-10 contracts
- **Stop Loss**: 5-50 ticks
- **Take Profit**: 10-100 ticks

## ✅ Validation Checklist

Before testing:
- [ ] NinjaTrader is running
- [ ] Connected to SIM account
- [ ] Account name is correct in code
- [ ] Webhook URL is correct
- [ ] Internet connection is active
- [ ] App is running

After sending order:
- [ ] Snackbar notification appears
- [ ] Response appears in log
- [ ] Status code is 200
- [ ] Order appears in NinjaTrader Orders tab
- [ ] Position is created after fill
- [ ] Stop loss order exists
- [ ] Take profit order exists

## 🚨 Important Notes

### Webhook URL
- **DO NOT CHANGE** the webhook URL in the code
- It's already configured with your CrossTrade account
- URL: `https://app.crosstrade.io/v1/send/xmWeGY7b/n3nBaEsWyBkl2SN_qsjdg`

### Account Name
- Default: `sim101`
- Update if your NinjaTrader account has a different name
- Must match exactly (case-sensitive)

### API Key
- Only needed if "Manual Trader" box is checked in CrossTrade
- Leave as `null` if not required
- Set to your key if required

### Content Type
- Must be `text/plain` (not JSON)
- CrossTrade expects semicolon-delimited format
- Each field ends with semicolon

## 🎉 Success Criteria

You'll know it's working when:

1. ✅ Connection test shows "Connected"
2. ✅ Test order button sends request
3. ✅ Response log shows SUCCESS status
4. ✅ Status code is 200
5. ✅ Snackbar shows success message
6. ✅ Order appears in NinjaTrader Orders tab
7. ✅ Position appears in Positions tab
8. ✅ Stop loss order is created
9. ✅ Take profit order is created
10. ✅ No errors in console

## 🔄 Next Steps

Once test orders work:

### Phase 1: Automated Trading
- Add indicator-based signal detection
- Automatically send orders on signals
- Implement position management

### Phase 2: Enhanced Orders
- Support limit orders
- Add bracket orders
- Implement OCO orders
- Add order modification

### Phase 3: Risk Management
- Position sizing logic
- Daily loss limits
- Max positions per instrument
- Profit targets

### Phase 4: Analytics
- Trade history tracking
- Performance metrics
- Win rate calculations
- P&L charts

## 📞 Support

### Console Logs
Check console output for detailed information:
- Request payload
- Response status
- Error messages
- Connection status

### CrossTrade Dashboard
Visit CrossTrade dashboard to:
- View webhook activity
- Check order history
- Monitor connection status
- Review error logs

### NinjaTrader Logs
Check NinjaTrader logs for:
- Order execution details
- Connection status
- Error messages
- Position updates

## 🎯 Quick Test Commands

```bash
# Run app
flutter run -d chrome

# Check for errors
flutter analyze

# View logs
# (Check console output while app is running)
```

## ✅ Ready to Trade!

Your app is now configured to send orders directly to NinjaTrader via CrossTrade webhook!

**Next**: Send test orders and verify they appear in NinjaTrader before building automated trading logic.

---

**Webhook URL**: `https://app.crosstrade.io/v1/send/xmWeGY7b/n3nBaEsWyBkl2SN_qsjdg`  
**Account**: `sim101`  
**Format**: Plain/text (semicolon-delimited)  
**Status**: ✅ Ready for Testing
