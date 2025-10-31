# CrossTrade Relay Server

This is a simple Node.js/Express server that acts as a CORS proxy between your Flutter web app and the CrossTrade webhook.

## Why This is Needed

Flutter web apps run in a browser, which enforces CORS (Cross-Origin Resource Sharing) security policies. The CrossTrade webhook doesn't allow direct requests from web browsers, so we need a local relay server to forward the requests.

## Setup

### 1. Install Node.js

If you don't have Node.js installed:
- Download from: https://nodejs.org/
- Install the LTS version
- Verify installation: `node --version`

### 2. Install Dependencies

Open a terminal in the `backend` folder and run:

```bash
cd backend
npm install
```

This will install:
- `express` - Web server framework
- `cors` - CORS middleware
- `axios` - HTTP client for forwarding requests

### 3. Start the Server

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
CrossTrade webhook: https://app.crosstrade.io/v1/send/...
================================
Waiting for orders from Flutter app...
```

## Usage

### Keep Server Running

The relay server must be running while you use the Flutter web app:

1. **Terminal 1**: Start relay server
   ```bash
   cd backend
   npm start
   ```

2. **Terminal 2**: Start Flutter app
   ```bash
   cd ..
   flutter run -d chrome
   ```

### Test the Server

Test the health endpoint:
```bash
curl http://localhost:3000/health
```

Expected response:
```json
{
  "status": "ok",
  "message": "CrossTrade relay server is running",
  "timestamp": "2025-10-31T..."
}
```

## How It Works

```
Flutter Web App → Relay Server → CrossTrade Webhook → NinjaTrader
                  (localhost:3000)
```

1. Flutter app sends order to `http://localhost:3000/send-order`
2. Relay server receives the order
3. Relay server forwards to CrossTrade webhook
4. CrossTrade sends order to NinjaTrader
5. Response flows back through the chain

## Logs

The server logs all activity:

```
=== RELAY: Received order from Flutter app ===
Timestamp: 2025-10-31T14:23:45.123Z
Payload: command=PLACE;account=sim101;instrument=MNQ;...

📤 Forwarding to CrossTrade webhook...
URL: https://app.crosstrade.io/v1/send/...

📥 Response from CrossTrade:
Status: 200
Data: {"status":"success","orderId":"12345"}
✅ Order forwarded successfully!
```

## Troubleshooting

### Port Already in Use

If port 3000 is already in use, edit `server.js` line 6:

```javascript
const PORT = 3001; // Change to any available port
```

Then update Flutter service `lib/services/crosstrade_service.dart` line 11:

```dart
static const String _relayUrl = 'http://localhost:3001/send-order';
```

### Server Won't Start

Check if Node.js is installed:
```bash
node --version
npm --version
```

Reinstall dependencies:
```bash
rm -rf node_modules
npm install
```

### Connection Refused

Make sure the server is running:
```bash
curl http://localhost:3000/health
```

If it fails, restart the server:
```bash
npm start
```

## Development Mode

For auto-restart on file changes:

```bash
npm install -g nodemon
npm run dev
```

## Production Deployment

For production web deployment, you would:

1. Deploy this relay server to a cloud service (Heroku, AWS, etc.)
2. Update the `_relayUrl` in Flutter to point to your deployed server
3. Add authentication/rate limiting as needed

But for local development/testing, running on localhost:3000 is perfect!

## Stop the Server

Press `Ctrl+C` in the terminal where the server is running.

---

**Note**: This relay server is only needed for Flutter Web. Desktop and mobile apps can connect directly to CrossTrade without it.
