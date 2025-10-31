# Deploy Trade Terminal to iPhone

## Option 1: Local Network Access (Easiest)

### Step 1: Start Local Server
Open Command Prompt in the `trade_terminal` folder and run:
```bash
cd build\web
python -m http.server 8000
```

If Python is not installed, download from: https://www.python.org/downloads/

### Step 2: Find Your PC's IP Address
In Command Prompt, run:
```bash
ipconfig
```
Look for "IPv4 Address" under your WiFi adapter (e.g., `192.168.1.100`)

### Step 3: Access on iPhone
1. Make sure your iPhone is on the **same WiFi network** as your PC
2. Open **Safari** on your iPhone
3. Go to: `http://YOUR_IP:8000` (replace YOUR_IP with the address from Step 2)
   - Example: `http://192.168.1.100:8000`

### Step 4: Add to Home Screen (Optional)
1. Tap the **Share** button (square with arrow) in Safari
2. Scroll down and tap **"Add to Home Screen"**
3. Name it "Trade Terminal"
4. Tap **"Add"**

Now you have a native-like app icon on your iPhone!

---

## Option 2: Deploy to Firebase (Access from Anywhere)

### Step 1: Install Firebase CLI
```bash
npm install -g firebase-tools
```

### Step 2: Login to Firebase
```bash
firebase login
```

### Step 3: Initialize Firebase
```bash
cd trade_terminal
firebase init hosting
```
- Select "Use an existing project" or create a new one
- Set public directory to: `build/web`
- Configure as single-page app: **Yes**
- Don't overwrite index.html: **No**

### Step 4: Deploy
```bash
firebase deploy
```

You'll get a URL like: `https://your-app.web.app`

Access this URL from your iPhone's Safari browser!

---

## Option 3: Deploy to Vercel (Free & Fast)

### Step 1: Install Vercel CLI
```bash
npm install -g vercel
```

### Step 2: Deploy
```bash
cd trade_terminal\build\web
vercel
```

Follow the prompts and you'll get a live URL instantly!

---

## Troubleshooting

### Can't access local server from iPhone?
- Make sure both devices are on the same WiFi network
- Check if Windows Firewall is blocking port 8000
- Try disabling Windows Firewall temporarily

### Python not found?
- Install Python from: https://www.python.org/downloads/
- Make sure to check "Add Python to PATH" during installation

### App not loading?
- Clear Safari cache on iPhone
- Try hard refresh: Hold refresh button in Safari
- Check browser console for errors

---

## Current Build Location
Your web build is ready at: `trade_terminal/build/web/`

The app includes:
- ✅ Paper/Live trading mode
- ✅ Market selection (NASDAQ, S&P 500, Dow Jones)
- ✅ 2 trading strategies
- ✅ Live position tracking
- ✅ Theme toggle (light/dark)
- ✅ Mobile responsive design
