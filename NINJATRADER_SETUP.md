# 🔌 NinjaTrader Connection Setup

## ⚠️ REAL CONNECTION ONLY - NO MOCK DATA

This integration requires an actual NinjaTrader connection. All simulation/mock fallbacks have been removed.

## 📋 Prerequisites

1. **NinjaTrader 8** installed and running
2. **SIM Account** (Sim101) configured
3. **HTTP API** enabled in NinjaTrader
4. **Connection details** ready

## 🔧 NinjaTrader Configuration

### Step 1: Enable API Access

1. Open **NinjaTrader 8**
2. Go to **Tools → Options**
3. Navigate to **Automated Trading Interface (ATI)**
4. Check **"Enable NinjaScript strategies"**
5. Check **"Allow external applications to start NinjaScript strategies"**
6. Note the **Port number** (default: 8080)

### Step 2: Configure HTTP Server (if available)

If NinjaTrader has HTTP API:
1. Enable HTTP server
2. Set port (default: 8080)
3. Allow localhost connections
4. Save settings

### Step 3: Update Connection Details

Edit `lib/services/ninjatrader_service.dart`:

```dart
// Update this line with your connection details
static const String _baseUrl = 'http://localhost:8080';
```

If your NinjaTrader uses a different:
- **Port**: Change `8080` to your port
- **Host**: Change `localhost` to your host IP
- **Protocol**: Keep `http://` (or use `https://` if configured)

## 🎯 API Endpoints Required

Your NinjaTrader setup must support these endpoints:

### 1. Health Check
```
GET http://localhost:8080/health
```
Returns: Connection status

### 2. Place Order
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
Returns: `{ "orderId": "...", "status": "ACCEPTED" }`

### 3. Check Order Status
```
GET http://localhost:8080/order/{orderId}
```
Returns: `{ "status": "FILLED", "fillPrice": 16523.50 }`

## 🔌 Connection Test

Before trading, the app will test the connection:

```
🔌 Testing NinjaTrader connection...
   Endpoint: http://localhost:8080
✅ NinjaTrader connected successfully!
```

If connection fails:
```
❌ Cannot connect to NinjaTrader!
   Error: Connection refused
   
⚠️  Please ensure:
   1. NinjaTrader is running
   2. API/HTTP server is enabled
   3. Endpoint is correct
```

## 📝 Your Connection Details

Fill in your details here:

```
Host: _____________________ (e.g., localhost)
Port: _____________________ (e.g., 8080)
Account: ___________________ (e.g., Sim101)
API Key: ___________________ (if required)
```

## 🚀 Testing the Connection

### 1. Start NinjaTrader
- Open NinjaTrader 8
- Connect to SIM account
- Ensure API is enabled

### 2. Run the App
```bash
flutter run -d chrome
```

### 3. Go to Futures Tab
Click "Futures" in bottom navigation

### 4. Start Monitoring
Click "Start Monitoring" button

The app will:
1. Test connection to NinjaTrader
2. Show success/failure message
3. Start monitoring if connected
4. Refuse to start if not connected

## ✅ Success Indicators

When properly connected, you'll see:

**Console**:
```
🔌 Testing NinjaTrader connection...
✅ NinjaTrader connected successfully!

=== FUTURES TRADING STARTED ===
NinjaTrader: CONNECTED
Monitoring: MNQ, MES
```

**UI**:
- Green snackbar: "✅ Connected to NinjaTrader!"
- Monitoring status: "Monitoring Active"
- Green dot indicator

## ❌ Connection Failures

If connection fails, you'll see:

**Console**:
```
❌ Cannot connect to NinjaTrader!
   Error: Connection refused
   Endpoint: http://localhost:8080
```

**UI**:
- Red snackbar: "❌ Cannot connect to NinjaTrader!"
- Monitoring will NOT start
- No orders will be placed

## 🔍 Troubleshooting

### Connection Refused
- **Check**: Is NinjaTrader running?
- **Check**: Is the port correct?
- **Check**: Is API enabled?

### Timeout
- **Check**: Firewall blocking connection?
- **Check**: Correct host/port?
- **Check**: NinjaTrader responding?

### 401 Unauthorized
- **Check**: API key configured?
- **Check**: Account permissions?

### 404 Not Found
- **Check**: Endpoint URL correct?
- **Check**: API version compatible?

## 📊 Order Flow (Real Connection)

1. **Signal Detected** → Check trade limit
2. **Place Order** → Send to NinjaTrader API
3. **Log Order** → Status: SENT
4. **Poll Status** → Check every 2 seconds
5. **Receive Fill** → Status: FILLED
6. **Update UI** → Show confirmation

## 🎯 What Gets Sent to NinjaTrader

Every order includes:
- **Instrument**: MNQ or MES
- **Action**: BUY or SELL
- **Quantity**: 1 (micro contract)
- **Order Type**: MARKET
- **Account**: Sim101
- **Timestamp**: ISO 8601 format

## 🔐 Security Notes

- Connection is local (localhost)
- SIM account only (no real money)
- API should be password protected
- Use HTTPS in production
- Never expose API publicly

## ✅ Ready to Connect

Once you have:
- [x] NinjaTrader running
- [x] API enabled
- [x] Connection details updated
- [x] Endpoints working
- [x] SIM account ready

You're ready to test live order execution!

## 📞 Need Help?

If you have your NinjaTrader connection details, update:
1. `_baseUrl` in `ninjatrader_service.dart`
2. Account name if different from "Sim101"
3. Any authentication headers if required

**The app will ONLY work with real NinjaTrader connection!** 🚀
