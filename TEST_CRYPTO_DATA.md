# Testing Real Crypto Data - Quick Guide

## 🚀 Quick Start

### 1. Run the App
```bash
# For Android
flutter run

# For Web
flutter run -d chrome

# For specific device
flutter devices
flutter run -d <device_id>
```

### 2. Start the Algo
1. Open the app
2. Go to **Dashboard** tab
3. Select a market (NASDAQ, S&P 500, or Dow Jones)
4. Click **"Start Algo"** button
5. Wait for initialization (3 seconds)
6. Navigate to **Positions** tab

### 3. What to Look For

#### ✅ In Console/Terminal
You should see output like:
```
🔍 Fetching real data for BTC-USD
✅ Yahoo Finance: BTC-USD = $45234.56
🔍 Fetching real data for ETH-USD
✅ Yahoo Finance: ETH-USD = $2345.67
🔄 Starting real-time updates for: BTC-USD, ETH-USD, SOL-USD, DOT-USD, DOGE-USD, SHIB-USD
📊 Broadcasting 6 price updates
```

#### ✅ In Positions Screen
- **Header**: Shows "🟢 LIVE CRYPTO" indicator (top right)
- **Position Cards**: 
  - Display crypto symbols (BTC-USD, ETH-USD, etc.)
  - Show formatted prices ($45,234.56)
  - Have subtle background colors (green for profit, red for loss)
  - Update every 5 seconds with real prices
  - Show real-time PnL changes

#### ✅ In Dashboard Screen
- **Running Banner**: Shows "Crypto Market (24/7)" label
- **Status**: "Algo Status: RUNNING"

### 4. Verify Real-Time Updates
1. Watch the position cards for 10-15 seconds
2. Prices should change (crypto markets are volatile)
3. PnL values should update accordingly
4. Console should show periodic updates every 5 seconds

## 🧪 Test Scenarios

### Scenario 1: NASDAQ Market
**Expected Symbols**: BTC-USD, ETH-USD, AVAX-USD, MATIC-USD, LINK-USD, UNI-USD

1. Select NASDAQ on dashboard
2. Start algo
3. Check positions show 3-5 positions with these symbols
4. Verify prices are realistic (BTC > $40k, ETH > $2k, etc.)

### Scenario 2: S&P 500 Market
**Expected Symbols**: BTC-USD, ETH-USD, BNB-USD, XRP-USD, ADA-USD, SOL-USD

1. Select S&P 500 on dashboard
2. Start algo
3. Check positions show different crypto mix
4. Verify all prices update in real-time

### Scenario 3: Dow Jones Market
**Expected Symbols**: BTC-USD, ETH-USD, SOL-USD, DOT-USD, DOGE-USD, SHIB-USD

1. Select Dow Jones on dashboard
2. Start algo
3. Check positions include DOGE and SHIB (lower-priced cryptos)
4. Verify price formatting works for both high and low prices

### Scenario 4: Web Build
1. Run: `flutter run -d chrome`
2. Check console for CORS proxy usage
3. Verify data loads correctly through proxy
4. Confirm no CORS errors in browser console

## 🔍 Troubleshooting

### No Data Showing
**Check:**
- Internet connection
- Console for error messages
- API endpoints are accessible
- CORS proxy is working (for web)

**Console should show:**
```
🔍 Fetching real data for BTC-USD
✅ Yahoo Finance: BTC-USD = $45234.56
```

**If you see:**
```
❌ All APIs failed for BTC-USD
⚠️ No data available for BTC-USD
```
This means all API sources failed. Check your internet connection.

### Prices Not Updating
**Check:**
- Algo is running (green banner on dashboard)
- Console shows "📊 Broadcasting X price updates" every 5 seconds
- Positions screen is visible (updates pause when not visible)

### Wrong Symbols Showing
**Check:**
- Correct market is selected on dashboard
- Algo was restarted after changing market
- Console shows correct symbols being fetched

## 📊 Expected Price Ranges (Approximate)

| Symbol | Typical Range |
|--------|--------------|
| BTC-USD | $40,000 - $70,000 |
| ETH-USD | $2,000 - $4,000 |
| BNB-USD | $300 - $600 |
| SOL-USD | $100 - $200 |
| AVAX-USD | $30 - $50 |
| MATIC-USD | $0.50 - $1.50 |
| LINK-USD | $10 - $20 |
| XRP-USD | $0.40 - $0.70 |
| ADA-USD | $0.30 - $0.60 |
| DOT-USD | $5 - $10 |
| DOGE-USD | $0.05 - $0.15 |
| SHIB-USD | $0.000008 - $0.00003 |
| UNI-USD | $5 - $15 |

## ✅ Success Checklist

- [ ] App runs without errors
- [ ] Console shows "Fetching real data" messages
- [ ] Positions display crypto symbols
- [ ] Prices are in realistic ranges
- [ ] "🟢 LIVE CRYPTO" indicator appears
- [ ] Prices update every 5 seconds
- [ ] PnL changes with price updates
- [ ] Dashboard shows "Crypto Market (24/7)"
- [ ] No simulation/mock data messages
- [ ] Works on both Android and Web

## 🎯 Performance Metrics

**Expected Behavior:**
- Initial data fetch: < 2 seconds
- Update interval: 5 seconds
- Cache hit rate: > 80% (after initial fetch)
- API calls per minute: ~12 (one per 5 seconds)
- Memory usage: Stable (no leaks)

## 📝 Notes

- Crypto prices are volatile - expect frequent changes
- Weekend testing works perfectly (24/7 markets)
- Cache prevents excessive API calls
- Multiple fallback APIs ensure reliability
- CORS proxy enables web builds without backend

## 🚨 Known Limitations

1. **API Rate Limits**: Free tier APIs have rate limits
   - Solution: 5-second cache reduces calls
   
2. **CORS on Web**: Direct API calls blocked by browsers
   - Solution: CORS proxy automatically used
   
3. **Price Delays**: Prices may be 1-2 seconds delayed
   - This is normal for free APIs
   
4. **API Failures**: Occasional API timeouts
   - Solution: Multiple fallback sources

## 🎉 Success!

If you see:
- ✅ Real crypto prices
- ✅ Live updates every 5 seconds
- ✅ "🟢 LIVE CRYPTO" indicator
- ✅ "Crypto Market (24/7)" label
- ✅ Console showing successful API calls

**Congratulations! Your real-time crypto data integration is working perfectly!** 🚀
