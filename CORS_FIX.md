# CORS Issue Fix for Web Build

## Problem
All API calls are failing with "❌ All APIs failed" because of CORS restrictions in web browsers.

## Root Cause
Web browsers block cross-origin requests to financial APIs for security reasons. The CORS proxy we're using might not be working correctly.

## Solutions

### Option 1: Use a Different CORS Proxy (RECOMMENDED)
Try these alternative CORS proxies:

1. **AllOrigins** (most reliable)
   ```dart
   static const String _corsProxy = 'https://api.allorigins.win/raw?url=';
   ```

2. **CORS Anywhere (Heroku)**
   ```dart
   static const String _corsProxy = 'https://cors-anywhere.herokuapp.com/';
   ```

3. **ThingProxy**
   ```dart
   static const String _corsProxy = 'https://thingproxy.freeboard.io/fetch/';
   ```

### Option 2: Add Simulated Fallback for Development
When all APIs fail, use realistic simulated data:

```dart
Future<PriceData?> fetchPrice(String symbol) async {
  // Try real APIs first
  final realData = await _tryAllAPIs(symbol);
  if (realData != null) return realData;
  
  // Fallback to simulation for development
  print('⚠️ Using simulated data for $symbol (APIs failed)');
  return _generateSimulatedPrice(symbol);
}

PriceData _generateSimulatedPrice(String symbol) {
  final basePrice = _getBasePrice(symbol);
  final variation = (Random().nextDouble() - 0.5) * basePrice * 0.02; // ±1% variation
  return PriceData(
    symbol: symbol,
    price: basePrice + variation,
    timestamp: DateTime.now(),
    isLiveData: false, // Mark as simulated
  );
}

double _getBasePrice(String symbol) {
  const prices = {
    'BTC-USD': 45000.0,
    'ETH-USD': 2400.0,
    'SOL-USD': 120.0,
    'AVAX-USD': 35.0,
    'MATIC-USD': 0.85,
    'LINK-USD': 15.0,
    'UNI-USD': 8.0,
    'BNB-USD': 320.0,
    'XRP-USD': 0.55,
    'ADA-USD': 0.45,
    'DOT-USD': 7.5,
    'DOGE-USD': 0.08,
    'SHIB-USD': 0.00001,
  };
  return prices[symbol] ?? 100.0;
}
```

### Option 3: Run on Native (Android/iOS)
Native builds don't have CORS restrictions:
```bash
# Android
flutter run -d android

# iOS
flutter run -d ios
```

### Option 4: Use a Backend Proxy
Create a simple backend that fetches data and serves it to your app:
```javascript
// Node.js Express example
app.get('/api/price/:symbol', async (req, res) => {
  const symbol = req.params.symbol;
  const url = `https://query1.finance.yahoo.com/v8/finance/chart/${symbol}`;
  const response = await fetch(url);
  const data = await response.json();
  res.json(data);
});
```

## Quick Fix for Testing

Add this to `market_data_service.dart`:

```dart
Future<PriceData?> fetchPrice(String symbol) async {
  // Check cache first
  final cached = _priceCache[symbol];
  if (cached != null && !cached.isExpired) {
    return cached.data;
  }

  print('🔍 Fetching real data for $symbol');

  // Try real APIs
  final sources = [
    _fetchFromYahoo,
    _fetchFromFinancialModelingPrep,
    _fetchFromAlphaVantage,
    _fetchFromPolygon,
  ];

  for (final fetchFunction in sources) {
    final data = await fetchFunction(symbol);
    if (data != null) {
      _cachePrice(symbol, data);
      _updatePriceHistory(symbol, data.price);
      return data;
    }
  }

  // FALLBACK: Use simulated data for development
  if (kIsWeb) {
    print('⚠️ All APIs failed for $symbol - using simulated data for web development');
    final simulatedData = _generateSimulatedPrice(symbol);
    _cachePrice(symbol, simulatedData);
    _updatePriceHistory(symbol, simulatedData.price);
    return simulatedData;
  }

  print('❌ All APIs failed for $symbol');
  return null;
}
```

## Testing the Fix

1. **Check browser console** for CORS errors
2. **Try different CORS proxy** if current one fails
3. **Use simulated fallback** for development
4. **Test on native** for production

## Recommended Approach

For development:
- Use simulated fallback when APIs fail
- Mark data as `isLiveData: false`
- Show indicator in UI

For production:
- Deploy on native (Android/iOS)
- Or use a backend proxy
- Or use a paid API service without CORS restrictions
