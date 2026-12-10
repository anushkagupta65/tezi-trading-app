# Tezi

**Your wealth. Your market.**

Tezi is a simulated stock trading and portfolio app built with Flutter and GetX
(feature-first architecture). It runs on a mock real-time market feed with no
backend.

## Features

- **Watchlists**: create, rename, delete, add/remove stocks, drag to reorder.
- **Live market**: 10 NSE stocks with live prices; stress mode for 50 ticks/s.
- **Buy/Sell ticket**: live order value, validation, execution at the current price.
- **Holdings**: weighted average price, live P&L, sort by P&L, symbol or value.
- **Dashboard**: portfolio value, P&L, wallet, market movers, recent orders.

Wallet, watchlists, holdings and order history are stored locally and kept
across restarts. All money is handled as integer paise.

## Run

```bash
flutter pub get
flutter run
```
