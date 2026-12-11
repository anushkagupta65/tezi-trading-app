# Tezi

**Your wealth. Your market.**

Tezi is a simulated stock trading and portfolio management app built with
Flutter. You can follow live-updating prices for 10 NSE-listed stocks, keep
watchlists, place buy and sell orders against a virtual wallet, and track your
holdings and P&L.

> **Disclaimer:** All market data is simulated on the device. Tezi does not
> connect to NSE, BSE or any other exchange, broker or backend. The prices are
> not real.

## Contents

- [Features](#features)
- [Screenshots](#screenshots)
- [Tech stack](#tech-stack)
- [Architecture](#architecture)
- [Market simulation](#market-simulation)
- [Trading logic](#trading-logic)
- [Data persistence](#data-persistence)
- [Getting started](#getting-started)
- [Demo information](#demo-information)
- [APK download](#apk-download)
- [Walkthrough video](#walkthrough-video)

## Features

- **Watchlists:** create, rename and delete watchlists; add and remove stocks;
  drag to reorder; swipe to remove. Names must be unique, a stock can appear
  only once in a watchlist, and the same stock can be in several watchlists.
- **Live market:** 10 NSE stocks with prices that update continuously.
- **Normal and stress modes:** 1 update per second per stock, or 5 per second
  per stock (50 per second across all 10 stocks).
- **Buy/Sell:** the ticket shows a live estimate of the order value and checks
  the input as you type. Orders execute at the latest price at the moment you
  submit.
- **Holdings:** quantity, weighted average price, latest price, current value
  and live P&L in rupees and percent. Holdings can be sorted by P&L, symbol or
  current value.
- **Dashboard:** portfolio value, total P&L, available balance, the day's top
  gainers and losers, and recent orders.
- **Account:** a demo account screen with the available balance, amount
  invested, current value, total P&L, number of holdings and total orders.

## Screenshots

> Screenshots will be added before submission.

| Dashboard | Market | Watchlist |
|---|---|---|
| _Screenshot: Dashboard_ | _Screenshot: Market with stress mode toggle_ | _Screenshot: Watchlist_ |

| Buy/Sell ticket | Holdings | Account |
|---|---|---|
| _Screenshot: Order ticket_ | _Screenshot: Holdings_ | _Screenshot: Account_ |

## Tech stack

| | |
|---|---|
| Framework | Flutter (Dart SDK `^3.13.7`) |
| State management and dependency injection | [GetX](https://pub.dev/packages/get) (`get`) |
| Local persistence | [GetStorage](https://pub.dev/packages/get_storage) (`get_storage`) |
| Formatting | [`intl`](https://pub.dev/packages/intl), for Indian rupee and date formatting |

The app has no other runtime dependencies.

## Architecture

Tezi uses a **feature-first** structure: each screen is a self-contained
module, and code shared between features sits in a few common folders.

```
lib/
├── main.dart
└── app/
    ├── app_binding.dart     # Registers app-wide services once at startup
    ├── modules/             # One folder per feature
    │   ├── dashboard/
    │   ├── watchlist/
    │   ├── market_overview/
    │   ├── holdings/
    │   ├── order_ticket/
    │   ├── order_confirmation/
    │   ├── account/
    │   └── home/            # Bottom navigation shell
    ├── services/            # MarketDataService, PortfolioService, StorageService
    ├── data/                # Models, the stock list and WatchlistRepository
    ├── common_widgets/      # Shared widgets (stock rows, live prices, empty states)
    ├── core/                # Helpers (money formatting) and enums
    ├── constant/            # App configuration (feed intervals, starting balance)
    ├── routes/              # Route names and pages
    └── theme/               # Colours and theme
```

Each feature contains some of `bindings/`, `controllers/`, `views/` and
`widgets/`, depending on what it needs. Controllers are registered through GetX
bindings. App-wide services are permanent GetX services shared by every
feature.

## Market simulation

- Prices are generated locally by `MarketDataService`, a single GetX service
  that is the only source of prices in the app.
- Every tick moves each stock randomly by at most ±0.25%, rounded to the ₹0.05
  tick size, and never lets the price fall below ₹1.00.
- **Normal mode:** 1 update per stock per second.
- **Stress mode** (toggled on the Market screen): 5 updates per stock per second,
  50 per second across all 10 stocks.
- Each stock has its own reactive price, and each price display listens only
  to its own stock. A tick redraws just the affected rows rather than whole
  screens, and the same stock shows the same price everywhere.
- The change shown for each stock is measured against its price when the app
  started.

## Trading logic

All changes to the wallet, holdings and orders go through `PortfolioService`.

- **Quantity:** must be a positive whole number. Empty, zero, negative and
  fractional entries are rejected while you type.
- **Buy:** blocked if the order value is more than the available balance. The
  ticket shows the amount required and the shortfall.
- **Sell:** blocked if you hold fewer shares than you are trying to sell.
- **Execution price:** the latest price at the moment you submit, not the price
  when the ticket was opened. Each order is checked again when it executes, and
  repeated taps on Submit cannot place the same order twice.
- **Weighted average price:** stored as the total cost of the holding. Buying
  more of the same stock adds to the quantity and the total cost; the average
  is total cost ÷ quantity.
- **Partial sell:** the cost of the remaining shares is reduced in proportion,
  so their average price does not change.
- **Full sell:** the holding is removed.
- **Precision:** every amount is stored as whole paise, so there are no
  floating-point rounding errors.

## Data persistence

Saved on the device with GetStorage, and restored when the app restarts:

- Wallet balance
- Holdings and their average prices
- Order history
- Watchlists, including their names and stock order

The wallet, holdings and orders are saved together as a single record, so they
always stay consistent with each other. If saved data is missing or corrupted,
the app falls back to safe defaults.

**Market prices are not saved.** Each time the app starts, prices reset to
their initial values.

## Getting started

### Prerequisites

- Flutter SDK with a Dart version compatible with `^3.13.7`
- An Android emulator or device (or another platform supported by Flutter)

### Run

```bash
git clone https://github.com/anushkagupta65/tezi-trading-app.git
cd tezi-trading-app
git checkout main/development
flutter pub get
flutter run
```

## Demo information

- Tezi is a demo app. All trades use virtual money.
- The wallet starts with **₹1,00,000**.
- No login, API keys or backend configuration are needed. The app works fully
  offline.

## APK download

> _APK link: to be added._

## Walkthrough video

> _Video link: to be added._
