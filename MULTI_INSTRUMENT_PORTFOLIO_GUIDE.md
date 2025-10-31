# Multi-Instrument Portfolio Trading Guide

## Overview

Your trading terminal now supports **multi-instrument automated trading** with comprehensive portfolio tracking. Trade multiple futures contracts simultaneously with centralized risk management and performance analytics.

## Supported Instruments

### Micro E-mini Futures

| Symbol | Name | Tick Size | Tick Value | Margin |
|--------|------|-----------|------------|--------|
| **MNQ** | Micro E-mini Nasdaq-100 | $0.25 | $0.50 | $1,500 |
| **MES** | Micro E-mini S&P 500 | $0.25 | $1.25 | $1,200 |
| **MYM** | Micro E-mini Dow | $1.00 | $0.50 | $1,000 |
| **M2K** | Micro E-mini Russell 2000 | $0.10 | $0.50 | $800 |

## Key Features

### 1. Instrument Selection
- Enable/disable automation per instrument
- Toggle instruments on/off without stopping the system
- Risk parameters apply consistently across all instruments

### 2. Portfolio Dashboard
- **Aggregated Stats**: Total P&L, win rate, trades across all instruments
- **Per-Instrument Breakdown**: Individual performance metrics
- **Real-time Updates**: Live position tracking and P&L
- **Risk Monitoring**: Portfolio-wide risk limits

### 3. Multi-Instrument Automation
- Run EMA crossover strategy on multiple instruments simultaneously
- Independent signal generation per instrument
- Configurable trade limits per instrument (default: 3 trades/day each)
- Automatic order routing to NinjaTrader via CrossTrade

### 4. Trade History & Filtering
- Filter trades by instrument
- Export data per instrument or portfolio-wide
- Performance analytics by instrument
- Historical P&L tracking

## How to Use

### Step 1: Configure Instruments

1. Go to **Settings** → **Instruments**
2. Review the list of supported futures
3. Toggle **ON** the instruments you want to trade
4. Each instrument shows:
   - Tick size and value
   - Margin requirements
   - Current automation status

### Step 2: Set Risk Parameters

1. Go to **Settings** → **Risk Management**
2. Configure limits (apply to ALL instruments):
   - Stop Loss: 10 ticks (default)
   - Take Profit: 20 ticks (default)
   - Max Risk per Trade: $50
   - Daily Max Loss: $150
   - Max Trades per Day: 3 per instrument

### Step 3: Start Automated Trading

1. Go to **Dashboard**
2. Click **Start Automated Trading**
3. System will:
   - Monitor all enabled instruments
   - Generate signals independently for each
   - Execute trades automatically
   - Track performance per instrument

### Step 4: Monitor Portfolio

**Dashboard View:**
- Total open positions across all instruments
- Aggregated daily P&L
- Win/loss statistics portfolio-wide
- Per-instrument breakdown

**Positions View:**
- See all open positions
- Filter by instrument (coming soon)
- Real-time P&L updates
- Position details per instrument

## Portfolio Statistics

### Aggregated Metrics
- **Total Positions**: Count across all instruments
- **Total Unrealized P&L**: Sum of all open positions
- **Daily P&L**: Combined profit/loss for the day
- **Daily Trades**: Total trades across all instruments
- **Win Rate**: Portfolio-wide win percentage

### Per-Instrument Metrics
- Positions count per symbol
- P&L per instrument
- Trade count per instrument
- Individual win rates
- Instrument-specific statistics

## Trading Strategy

### EMA Crossover (Applied to Each Instrument)

**Buy Signal:**
- EMA9 crosses above EMA21
- Generates BUY order for that instrument

**Sell Signal:**
- EMA9 crosses below EMA21
- Generates SELL order for that instrument

**Trade Limits:**
- Maximum 3 trades per day per instrument
- If MNQ hits 3 trades, MES can still trade
- Independent counters for each symbol

## Risk Management

### Portfolio-Wide Limits
- Daily max loss applies to total portfolio
- If portfolio hits -$150, ALL trading stops
- Risk per trade applies to each instrument

### Per-Instrument Controls
- Enable/disable specific instruments
- Trade count limits per symbol
- Independent signal generation

### Safety Features
- Automatic trading pause on limit breach
- Visual alerts for risk violations
- Manual override available
- Position tracking per instrument

## Example Scenarios

### Scenario 1: Trade Multiple Instruments
```
Enabled: MNQ, MES, MYM
Strategy: EMA Crossover on all three

Results:
- MNQ: 2 trades, +$45
- MES: 3 trades, +$30
- MYM: 1 trade, -$15
Total: 6 trades, +$60
```

### Scenario 2: Selective Trading
```
Enabled: MNQ only
Strategy: Focus on single instrument

Results:
- MNQ: 3 trades, +$75
- Other instruments: Not trading
Total: 3 trades, +$75
```

### Scenario 3: Risk Limit Hit
```
Enabled: MNQ, MES
Daily Max Loss: $150

Trading:
- MNQ: -$80
- MES: -$75
Total: -$155

Action: System automatically stops ALL trading
```

## Performance Tracking

### Export Options
- Export all trades (portfolio-wide)
- Filter by instrument before export
- JSON format with full trade details
- Statistics included in export

### Analytics
- Win rate by instrument
- Profit factor per symbol
- Average win/loss per instrument
- Best/worst performing instruments

## Best Practices

### 1. Start Small
- Enable 1-2 instruments initially
- Test strategy performance
- Gradually add more instruments

### 2. Monitor Correlation
- Some instruments move together (MNQ/MES)
- Diversify with different sectors
- Watch for correlated losses

### 3. Adjust Risk
- Lower risk per trade with more instruments
- Portfolio risk compounds
- Consider margin requirements

### 4. Review Performance
- Check per-instrument statistics
- Disable underperforming instruments
- Focus on profitable symbols

### 5. Market Hours
- Futures trade 23/5
- Consider liquidity per instrument
- Some instruments more active at certain times

## Technical Details

### Services
- **InstrumentSettingsService**: Manages enabled instruments
- **PortfolioService**: Tracks positions and P&L across instruments
- **SignalGeneratorService**: Monitors multiple instruments simultaneously
- **AutomatedTradingService**: Routes orders per instrument

### Data Flow
```
Instrument Settings → Signal Generator → Risk Check → Order Execution
        ↓                    ↓               ↓              ↓
   Enable/Disable      Multi-Instrument   Per-Trade    CrossTrade
                       Monitoring         Limits       → NinjaTrader
```

### Storage
- Instrument settings: Persistent (SharedPreferences)
- Portfolio positions: Persistent
- Trade history: Per instrument filtering
- Statistics: Real-time calculation

## Troubleshooting

### No Signals Generated
- Check if instruments are enabled in Settings
- Verify automated trading is started
- Ensure at least one instrument is toggled ON

### Orders Not Executing
- Verify CrossTrade connection
- Check NinjaTrader is running
- Confirm instrument symbol format (MNQ1!, MES1!, etc.)

### Risk Limits Blocking Trades
- Review daily P&L vs max loss
- Check trade count per instrument
- Verify risk per trade settings

## Next Steps

1. **Test with Demo Account**
   - Enable 1-2 instruments
   - Run for a few hours
   - Review performance

2. **Optimize Strategy**
   - Adjust EMA periods per instrument
   - Fine-tune stop loss/take profit
   - Test different instrument combinations

3. **Scale Up**
   - Add more instruments gradually
   - Increase position sizes carefully
   - Monitor portfolio correlation

4. **Advanced Features** (Future)
   - Custom strategies per instrument
   - Dynamic position sizing
   - Advanced order types
   - Real-time market data integration

## Summary

You now have a professional multi-instrument automated trading system with:
- ✅ 4 supported micro futures contracts
- ✅ Enable/disable per instrument
- ✅ Portfolio-wide tracking and analytics
- ✅ Independent signal generation
- ✅ Centralized risk management
- ✅ Comprehensive performance metrics
- ✅ Trade history filtering
- ✅ Real-time P&L tracking

**Ready to trade multiple instruments simultaneously with full portfolio control!** 🚀
