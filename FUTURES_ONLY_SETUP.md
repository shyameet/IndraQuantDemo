# 🎯 Futures-Only Trading App - Setup Guide

## ✅ What Changed

The app has been streamlined to focus exclusively on **futures trading** with **NinjaTrader** via **CrossTrade bridge**.

### Removed Features
- ❌ Crypto and stock market selection
- ❌ Strategy selection screens
- ❌ Backtest functionality
- ❌ Broker connection settings
- ❌ Complex market data configurations
- ❌ Algo start/stop controls

### New Simplified Structure

**3 Main Tabs:**

1. **Dashboard** - CrossTrade test orders and connection status
2. **Positions** - Futures positions tracking (MNQ/MES only)
3. **Settings** - Basic app settings and CrossTrade info

## 🎯 Supported Instruments

Only **2 micro futures** are supported:

- **MNQ** - Micro E-mini Nasdaq-100
- **MES** - Micro E-mini S&P 500

## 📱 Dashboard Features

### Connection Testing
- Test CrossTrade bridge connection
- Real-time connection status indicator
- Visual feedback for success/failure

### Instrument Selection
- Toggle between MNQ and MES
- Clear visual selection indicator

### Test Order Buttons
- **BUY** button (green) - Send buy order
- **SELL** button (red) - Send sell order
- Each order includes:
  - 1 contract
  - Stop Loss: 10 ticks
  - Take Profit: 20 ticks

### Response Log
- Real-time order response display
- Shows last 5 orders
- Detailed request/response information
- Success/failure indicators
- Timestamp for each order

## 🔧 Setup Instructions

### 1. Configure CrossTrade Endpoint

Edit `lib/services/crosstrade_service.dart` line 8:

```dart
static const String _baseUrl = 'http://localhost:8080';
```

Replace `8080` with your CrossTrade bridge port.

### 2. Start CrossTrade Bridge

Ensure your CrossTrade bridge is:
- ✅ Running on the correct port
- ✅ Connected to NinjaTrader
- ✅ Accepting HTTP POST requests
- ✅ Responding to `/order` and `/health` endpoints

### 3. Start NinjaTrader

- ✅ Open NinjaTrader 8
- ✅ Connect to SIM account (for testing)
- ✅ Ensure CrossTrade can communicate with it

### 4. Run the App

```bash
flutter run -d chrome
```

Or for other platforms:
```bash
flutter run -d windows
flutter run -d macos
flutter run -d ios
```

## 🚀 Testing Workflow

### Step 1: Test Connection
1. Open the app
2. Go to **Dashboard** tab
3. Click **"Test Connection"** button
4. Wait for status update
5. Verify "Connected" status appears

### Step 2: Select Instrument
1. Choose **MNQ** or **MES**
2. Visual indicator shows selection

### Step 3: Send Test Order
1. Click **BUY** or **SELL** button
2. Watch for snackbar notification
3. Check **Response Log** section
4. Verify order details in log

### Step 4: Verify in NinjaTrader
1. Open NinjaTrader platform
2. Check **Orders** tab
3. Verify new order appears
4. Check **Positions** tab for fill
5. Verify Stop Loss and Take Profit orders

## 📊 Expected Flow

### Successful Order

```
Dashboard:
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

Response Log:
┌─────────────────────────────────────┐
│ [SUCCESS] 14:23:45    BUY MNQ       │
│ Request: {"symbol":"MNQ",...}       │
│ Response: Status: 200               │
│ ✅ Order sent to NinjaTrader        │
└─────────────────────────────────────┘
```

### Failed Order

```
Response Log:
┌─────────────────────────────────────┐
│ [FAILED] 14:23:45    BUY MNQ        │
│ Request: {"symbol":"MNQ",...}       │
│ Error: Connection refused           │
│ ⚠️ Check CrossTrade bridge          │
└─────────────────────────────────────┘
```

## 🎨 UI Overview

### Dashboard Tab
- **Connection Status Card** - Test and monitor CrossTrade connection
- **Instrument Selection** - Choose MNQ or MES
- **Test Order Buttons** - Send BUY/SELL orders
- **Response Log** - View order history and responses

### Positions Tab
- **Futures positions only** (MNQ/MES)
- Real-time P&L tracking
- Position details (entry, current price, quantity)
- Account balance summary

### Settings Tab
- **Theme toggle** (Light/Dark mode)
- **Trading configuration** info
- **CrossTrade setup** instructions
- **App information**

## 🔍 Troubleshooting

### Connection Failed
**Problem**: Cannot connect to CrossTrade

**Solutions**:
1. Check if CrossTrade bridge is running
2. Verify port number in `crosstrade_service.dart`
3. Test endpoint manually: `http://localhost:8080/health`
4. Check firewall settings

### Order Not Sent
**Problem**: Order button clicked but no response

**Solutions**:
1. Test connection first
2. Check CrossTrade logs
3. Verify NinjaTrader is connected
4. Check console output for errors

### Order Not in NinjaTrader
**Problem**: Order sent successfully but not in NinjaTrader

**Solutions**:
1. Check NinjaTrader connection status
2. Verify account permissions
3. Check instrument availability (MNQ/MES)
4. Review CrossTrade bridge logs
5. Ensure NinjaTrader API is enabled

### Wrong Instrument
**Problem**: Order sent for wrong instrument

**Solutions**:
1. Check instrument selection on Dashboard
2. Verify selection indicator is on correct instrument
3. Check response log for actual symbol sent

## 📝 Order Payload Format

### Default Test Order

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

### Parameters

- **symbol**: `"MNQ"` or `"MES"`
- **action**: `"BUY"` or `"SELL"`
- **quantity**: Number of contracts (default: 1)
- **orderType**: `"MARKET"` (only market orders supported)
- **stopLossTicks**: Ticks below entry for stop loss (default: 10)
- **takeProfitTicks**: Ticks above entry for take profit (default: 20)

## ✅ Validation Checklist

Before testing, ensure:

- [ ] CrossTrade bridge is running
- [ ] NinjaTrader is open and connected
- [ ] Endpoint URL is correct in code
- [ ] App is running
- [ ] Dashboard tab is visible
- [ ] Connection test passes
- [ ] Instrument is selected
- [ ] Test order button is clickable

After sending order:

- [ ] Snackbar notification appears
- [ ] Response appears in log
- [ ] Success status shown
- [ ] Order appears in NinjaTrader
- [ ] Position is created
- [ ] Stop loss order exists
- [ ] Take profit order exists

## 🎯 Next Steps

Once test orders work successfully:

### Phase 1: Automated Signals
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

## 🚀 Quick Start Commands

```bash
# Install dependencies
flutter pub get

# Run on Chrome (recommended for testing)
flutter run -d chrome

# Run on Windows
flutter run -d windows

# Run on macOS
flutter run -d macos

# Build for production
flutter build web
flutter build windows
flutter build macos
```

## 📞 Support

If you encounter issues:

1. Check console output for detailed error messages
2. Verify CrossTrade bridge logs
3. Test NinjaTrader connection manually
4. Review this setup guide
5. Check `CROSSTRADE_SETUP.md` for detailed CrossTrade info

## ✅ Success Criteria

You'll know everything is working when:

1. ✅ Connection test shows "Connected"
2. ✅ Test order button sends request
3. ✅ Response appears in log with SUCCESS status
4. ✅ Snackbar shows success message
5. ✅ Order appears in NinjaTrader Orders tab
6. ✅ Position appears in NinjaTrader Positions tab
7. ✅ Stop loss order is created
8. ✅ Take profit order is created
9. ✅ No errors in console
10. ✅ Response log shows correct payload

## 🎉 Ready to Trade!

Your futures-only trading app is now configured and ready to test with NinjaTrader via CrossTrade!

**Next**: Send test orders and verify they appear in NinjaTrader before building automated trading logic.

---

**App Version**: 1.0.0  
**Last Updated**: 2025-10-31  
**Platform**: Flutter 3.0.0+
