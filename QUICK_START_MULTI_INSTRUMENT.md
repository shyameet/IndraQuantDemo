# Quick Start: Multi-Instrument Trading

## 🚀 Get Started in 3 Steps

### Step 1: Enable Instruments (30 seconds)

1. Run the app: `flutter run`
2. Go to **Settings** tab (bottom navigation)
3. Tap **Instruments** card
4. Toggle ON the instruments you want to trade:
   - **MNQ** - Micro Nasdaq (most volatile)
   - **MES** - Micro S&P 500 (balanced)
   - **MYM** - Micro Dow (stable)
   - **M2K** - Micro Russell 2000 (small cap)

**Recommendation:** Start with 1-2 instruments for testing.

### Step 2: Configure Risk (1 minute)

1. Go back to **Settings**
2. Tap **Risk Management** card
3. Review/adjust settings:
   - Stop Loss: 10 ticks (default)
   - Take Profit: 20 ticks (default)
   - Max Risk per Trade: $50
   - Daily Max Loss: $150
   - Max Trades per Day: 3 per instrument

**Note:** These limits apply to ALL enabled instruments.

### Step 3: Start Trading (10 seconds)

1. Go to **Dashboard** tab
2. Tap **Start Automated Trading** button
3. System will:
   - Monitor all enabled instruments
   - Generate signals independently
   - Execute trades automatically
   - Track performance per instrument

## 📊 What You'll See

### Dashboard
- Total positions across all instruments
- Aggregated daily P&L
- Win/loss statistics
- Per-instrument breakdown

### Positions
- All open positions
- Real-time P&L updates
- Position details per instrument

### Settings
- Instrument toggles
- Risk parameters
- System status

## 🎯 Example Scenarios

### Scenario 1: Conservative (Single Instrument)
```
Enable: MES only
Result: Max 3 trades/day on S&P 500
Risk: Focused, lower complexity
```

### Scenario 2: Balanced (Two Instruments)
```
Enable: MNQ + MES
Result: Max 6 trades/day across both
Risk: Diversified, moderate complexity
```

### Scenario 3: Aggressive (All Instruments)
```
Enable: MNQ + MES + MYM + M2K
Result: Max 12 trades/day total
Risk: Maximum diversification, higher complexity
```

## ⚠️ Important Notes

### Risk Management
- Daily max loss ($150) applies to ENTIRE portfolio
- If portfolio hits -$150, ALL trading stops
- Trade limits (3/day) are PER instrument
- Risk per trade ($50) applies to each trade

### Trading Hours
- Futures trade 23 hours/day, 5 days/week
- Sunday 6pm - Friday 5pm ET
- Best liquidity during US market hours

### Demo Account
- Always test with NinjaTrader SIM account first
- Verify orders execute correctly
- Monitor performance for several days
- Only go live when confident

## 🔍 Monitoring Performance

### Check Statistics
1. Dashboard shows aggregated stats
2. Per-instrument breakdown available
3. Trade history filterable by instrument
4. Export data for analysis

### Key Metrics
- **Win Rate**: Percentage of winning trades
- **Profit Factor**: Gross profit / gross loss
- **Daily P&L**: Today's profit/loss
- **Total Trades**: Count across all instruments

## 🛠️ Troubleshooting

### No Signals Generated
- ✅ Check instruments are enabled in Settings
- ✅ Verify automated trading is started
- ✅ Wait for EMA crossover (may take time)

### Orders Not Executing
- ✅ Verify CrossTrade connection
- ✅ Check NinjaTrader is running
- ✅ Confirm relay server is running (for web)

### Risk Limits Blocking Trades
- ✅ Review daily P&L vs max loss
- ✅ Check trade count per instrument
- ✅ Verify risk per trade settings

## 📈 Best Practices

### 1. Start Small
- Enable 1 instrument initially
- Test for a few hours
- Gradually add more instruments

### 2. Monitor Closely
- Watch first few trades carefully
- Verify orders execute correctly
- Check P&L calculations

### 3. Adjust as Needed
- Disable underperforming instruments
- Adjust risk parameters
- Fine-tune strategy settings

### 4. Keep Records
- Export trade history regularly
- Review performance metrics
- Document what works

## 🎓 Learning Path

### Day 1: Single Instrument
- Enable MES only
- Run for 2-3 hours
- Review all trades

### Day 2-3: Add Second Instrument
- Enable MNQ
- Compare performance
- Adjust if needed

### Week 2: Full Portfolio
- Enable all 4 instruments
- Monitor correlation
- Optimize settings

## 📞 Need Help?

### Check Documentation
- `MULTI_INSTRUMENT_PORTFOLIO_GUIDE.md` - Complete guide
- `MULTI_INSTRUMENT_IMPLEMENTATION.md` - Technical details
- `AUTOMATED_TRADING_GUIDE.md` - Strategy info
- `RISK_MANAGEMENT_GUIDE.md` - Risk controls

### Common Questions

**Q: Can I trade different strategies per instrument?**
A: Currently all instruments use EMA crossover. Custom strategies per instrument coming soon.

**Q: How do I disable an instrument mid-day?**
A: Go to Settings → Instruments → Toggle OFF. Current positions remain open.

**Q: What happens if I hit daily max loss?**
A: ALL trading stops automatically. Manual override available in Settings.

**Q: Can I adjust trade limits per instrument?**
A: Currently 3 trades/day per instrument. Customization coming soon.

## ✅ Ready to Trade!

You now have everything you need to:
- Trade multiple futures simultaneously
- Track portfolio-wide performance
- Manage risk across instruments
- Monitor and optimize results

**Start with 1-2 instruments and scale up as you gain confidence!** 🚀

---

**Remember:** Always use a demo account first. Never risk money you can't afford to lose. Past performance doesn't guarantee future results.
