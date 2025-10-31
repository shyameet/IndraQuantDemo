# 🚀 CrossTrade Relay Server - Quick Setup

## Why You Need This

Flutter web apps can't directly call external APIs due to browser CORS restrictions. This relay server acts as a bridge between your Flutter web app and CrossTrade.

## ⚡ Quick Setup (5 Minutes)

### Step 1: Install Node.js (if not installed)

Download and install from: https://nodejs.org/

Verify installation:
```bash
node --version
npm --version
```

### Step 2: Install Dependencies

Open a terminal and run:

```bash
cd trade_terminal/backend
npm install
```

Wait for packages to install...

### Step 3: Start Relay Server

```bash
npm start
```

You should see:
```
🚀 CrossTrade Relay Server Started!
================================
Port: 3000
Health check: http://localhost:3000/health
Order endpoint: http://localhost:3000/send-order
================================
Waiting for orders from Flutter app...
```

✅ **Keep this terminal open!** The server must stay running.

### Step 4: Start Flutter App (New Terminal)

Open a **new terminal** and run:

```bash
cd trade_terminal
flutter run -d chrome
```

### Step 5: Test Order

1. App loads in Chrome
2. Go to Dashboard
3. Click "Verify Webhook URL" - should show "Ready"
4. Select MNQ
5. Click **BUY** button
6. Check response log - should show SUCCESS!

## 📊 What You'll See

### In Relay Server Terminal:
```
=== RELAY: Received order from Flutter app ===
Timestamp: 2025-10-31T14:23:45.123Z
Payload: command=PLACE;account=sim101;instrument=MNQ;...

📤 Forwarding to CrossTrade webhook...
📥 Response from CrossTrade:
Status: 200
✅ Order forwarded successfully!
```

### In Flutter App:
```
📤 Sending to CrossTrade...
   Platform: WEB (via relay)
   URL: http://localhost:3000/send-order
📥 Response received from CrossTrade
   Status Code: 200
✅ Order sent successfully to CrossTrade!
```

### In NinjaTrader:
- Order appears in Orders tab
- Position created in Positions tab
- Stop loss and take profit orders placed

## 🎯 Complete Workflow

### Terminal 1: Relay Server
```bash
cd trade_terminal/backend
npm start
# Keep running...
```

### Terminal 2: Flutter App
```bash
cd trade_terminal
flutter run -d chrome
# App opens in browser
```

### Terminal 3: NinjaTrader
- Open NinjaTrader 8
- Connect to SIM account
- Watch for orders!

## ❌ Troubleshooting

### "Port 3000 already in use"

**Solution 1**: Kill the process using port 3000
```bash
# Windows
netstat -ano | findstr :3000
taskkill /PID <PID> /F

# macOS/Linux
lsof -ti:3000 | xargs kill
```

**Solution 2**: Use a different port

Edit `backend/server.js` line 6:
```javascript
const PORT = 3001; // Change port
```

Edit `lib/services/crosstrade_service.dart` line 11:
```dart
static const String _relayUrl = 'http://localhost:3001/send-order';
```

### "Cannot connect to relay server"

**Check 1**: Is server running?
```bash
curl http://localhost:3000/health
```

**Check 2**: Restart server
```bash
# Press Ctrl+C to stop
npm start
```

**Check 3**: Reinstall dependencies
```bash
rm -rf node_modules
npm install
npm start
```

### "Order failed" in Flutter app

**Check 1**: Relay server logs
- Look for error messages in server terminal
- Check if request reached the server

**Check 2**: Internet connection
- Relay needs internet to reach CrossTrade

**Check 3**: NinjaTrader
- Is NinjaTrader running?
- Is it connected (green indicator)?

## 🔄 Daily Usage

### Starting Your Trading Session

1. **Start Relay Server**
   ```bash
   cd trade_terminal/backend
   npm start
   ```

2. **Start NinjaTrader**
   - Open NinjaTrader 8
   - Connect to SIM account

3. **Start Flutter App**
   ```bash
   cd trade_terminal
   flutter run -d chrome
   ```

4. **Send Test Order**
   - Dashboard → BUY MNQ
   - Verify in NinjaTrader

### Stopping Your Session

1. **Stop Flutter App**: Close browser or press `q` in terminal
2. **Stop Relay Server**: Press `Ctrl+C` in server terminal
3. **Close NinjaTrader**: Exit application

## 📝 Important Notes

### Relay Server Must Run

- ✅ Keep relay server running while using the app
- ✅ Don't close the server terminal
- ✅ Restart if it crashes

### Only for Web

- ✅ Relay needed for Flutter Web (Chrome)
- ❌ NOT needed for Windows desktop app
- ❌ NOT needed for macOS desktop app
- ❌ NOT needed for mobile apps

### Local Only

- ✅ Relay runs on your computer (localhost)
- ✅ No external server needed
- ✅ No deployment required
- ✅ Free and simple

## 🎉 Success Checklist

- [ ] Node.js installed
- [ ] Dependencies installed (`npm install`)
- [ ] Relay server running (port 3000)
- [ ] Flutter app running in Chrome
- [ ] Test order sent successfully
- [ ] Response log shows SUCCESS
- [ ] Order appears in NinjaTrader

## 🚀 You're Ready!

Once the relay server is running, your Flutter web app can send orders to NinjaTrader via CrossTrade!

**Next**: Send test orders and verify they work before building automated trading logic.

---

**Server Port**: 3000  
**Health Check**: http://localhost:3000/health  
**Order Endpoint**: http://localhost:3000/send-order  
**Status**: ✅ Ready for Testing
