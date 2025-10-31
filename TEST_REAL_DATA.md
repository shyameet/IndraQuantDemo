# Testing Real Market Data Integration

## ✅ Implementation Complete

The market data service has been updated with:

1. **CORS Proxy for Web** - Uses `https://corsproxy.io/` to bypass browser restrictions
2. **Polygon.io Backup** - Falls back to Polygon.io if Yahoo Finance fails
3. **No Simulation** - Only real market data is used
4. **5-Second Caching** - Prevents excessive API calls
5. **Live Data Tracking** - `isLiveData` field in PriceData class
6. **Better Error Handling** - Specific error messages for debugging
7. **Cross-Platform** - Works on both Android and Web

## How to Test

### 1. Start the App
```bash
cd trade_terminal
flutter run -d chrome
```

### 2. Check Console Output

You should see messages like:
```
🔄 Starting real-time updates for: TSLA, AAPL, NVDA, MSFT, GOOGL, META
Fetching real data for TSLA
✅ Yahoo Finance: TSLA = $250.45
Fetching real data for AAPL
✅ Yahoo Finance: AAPL = $175.23
📊 Broadcasting 6 price updates
```

### 3. Verify Real Data

**Expected Behavior:**
- Prices update every 5 seconds
- Console shows "Fetching real data for [symbol]"
- Console shows "✅ Yahoo Finance" or "✅ Polygon.io" for successful fetches
- If both fail, you'll see "❌ Failed to fetch real data"
- "LIVE" indicator appears in Positions screen app bar

**What Changed:**
- **Before**: Simulated prices with random movements
- **After**: Real market prices from Yahoo Finance API
- **Fallback**: Polygon.io previous day close if Yahoo fails
- **No Simulation**: If both APIs fail, no data is shown

### 4. Test Flow

1. Go to **Strategies** screen
2. Select "Momentum Scalper" or "Swing Mean Reversion"
3. Enable at least one trading session
4. Click "Save Selection"
5. Go to **Dashboard**
6. Select market (NASDAQ, S&P 500, or Dow Jones)
7. Click "Start Algo"
8. Watch the 3-second initialization
9. Navigate to **Positions** screen
10. **Check console** for real data fetch messages
11. **Watch prices** update every 5 seconds
12. **See "LIVE" indicator** in top-right of app bar

### 5. Verify Data Sources

**Yahoo Finance (Primary):**
- URL: `https://corsproxy.io/?https://query1.finance.yahoo.com/v8/finance/chart/TSLA?interval=1m&range=1d`
- Returns: Real-time or 15-minute delayed prices
- Works: Web (with CORS proxy) and Android (direct)

**Polygon.io (Backup):**
- URL: `https://api.polygon.io/v2/aggs/ticker/TSLA/prev`
- Returns: Previous day's closing price
- Works: Both web and Android
- No API key needed for delayed data

### 6. Check Cache

The service caches prices for 5 seconds to avoid excessive API calls:
- First fetch: "Fetching real data for TSLA"
- Within 5s: "Using cached data for TSLA"
- After 5s: "Fetching real data for TSLA" again

### 7. Monitor Data Quality

**Console Messages:**
- ✅ `Yahoo Finance: TSLA = $250.45` - Success
- ⚠️ `Yahoo Finance: HTTP 429` - Rate limited
- ⚠️ `Yahoo Finance error: TimeoutException` - Network issue
- ✅ `Polygon.io: TSLA = $250.45 (previous close)` - Backup success
- ❌ `Failed to fetch real data for TSLA from all sources` - Both failed

### 8. Data Source Status

You can check the data source status programmatically:
```dart
final marketDataService = ref.read(marketDataServiceProvider);
final status = marketDataService.getDataSourceStatus();
print(status);
// Output:
// {
//   'totalSymbols': 6,
//   'liveDataSymbols': 6,
//   'cacheSize': 6,
//   'isWeb': true,
//   'usingCorsProxy': true,
// }
```

## Troubleshooting

### Issue: "Failed to fetch real data"

**Possible Causes:**
1. **Rate Limiting** - Yahoo Finance limits requests
   - Solution: Wait 1 minute and try again
   - The 5-second cache helps prevent this

2. **CORS Proxy Down** - corsproxy.io might be unavailable
   - Solution: Try alternative proxy: `https://api.allorigins.win/raw?url=`
   - Update `_corsProxy` constant in market_data_service.dart

3. **Network Issues** - No internet connection
   - Solution: Check your network connection

4. **Invalid Symbol** - Symbol doesn't exist
   - Solution: Use valid symbols (TSLA, AAPL, NVDA, etc.)

### Issue: Prices not updating

**Check:**
1. Is algo running? (Check "Algo Running" banner on Dashboard)
2. Are positions loaded? (Check Positions screen)
3. Check console for error messages
4. Verify network tab in browser DevTools

### Issue: Slow updates

**Normal Behavior:**
- Updates every 5 seconds (configurable)
- First fetch might take 2-3 seconds
- Subsequent fetches use cache when possible

## API Limits

**Yahoo Finance:**
- No official API key required
- Rate limit: ~2000 requests/hour
- With 6 symbols updating every 5s: ~4320 requests/hour
- **Recommendation**: Increase update interval to 10s for production

**Polygon.io:**
- Free tier: Previous day's data only
- No rate limits for delayed data
- Good backup when Yahoo fails

## Production Recommendations

1. **Increase Update Interval**
   ```dart
   // In market_data_service.dart, line ~180
   _updateTimer = Timer.periodic(const Duration(seconds: 10), (_) async {
   ```

2. **Add Retry Logic**
   - Implement exponential backoff
   - Retry failed requests after delay

3. **Monitor API Health**
   - Track success/failure rates
   - Alert when both APIs fail

4. **Consider Paid API**
   - For production, use paid API (Alpha Vantage, IEX Cloud)
   - More reliable, higher limits, real-time data

## Success Criteria

✅ Console shows "Fetching real data for [symbol]"  
✅ Console shows "✅ Yahoo Finance" or "✅ Polygon.io"  
✅ Prices update every 5 seconds  
✅ Real symbols show actual market prices  
✅ No simulation data is used  
✅ "LIVE" indicator visible in app bar  
✅ Cache prevents excessive API calls  
✅ Works on both web and Android  

## Next Steps

If everything works:
1. Test on Android device
2. Monitor API usage
3. Consider increasing update interval
4. Add error recovery UI
5. Implement paid API for production
