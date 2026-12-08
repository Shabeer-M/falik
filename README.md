# falik — Order Checkout & Stock Validation

A Flutter checkout app: browse products, build a basket, apply a promo code and place an order against a mock backend that can reject it. Built with Clean Architecture, BLoC, `get_it` and rule-based validation.

## Features

- 100 products, loaded 20 at a time as you scroll, in list or grid view, with a product page
- Basket with quantity limits, remove confirmation and live totals
- Promo codes: valid, invalid and expired
- Stock validation that updates the shop and the basket when the backend reports less stock
- Order confirmation with the full price breakdown
- Selectable backend behaviour (normal, timeout, server error, stock changed) with retry

## Technology

| | |
|---|---|
| Framework | Flutter 3.47.9, Dart 3.13.7 |
| State | `bloc`, `flutter_bloc`, `bloc_concurrency`, `equatable` |
| Dependency injection | `get_it` |
| Formatting | `intl` |
| Testing | `flutter_test`, `bloc_test`, `mocktail` |

## Prerequisites

- Flutter 3.47.9 or newer (Dart `^3.13.7`)
- For Android: Android SDK with NDK, JDK 17 or newer
- An Android 7.0+ device or emulator

## Setup and run

```
flutter pub get
flutter run
```

No server, keys or environment variables are needed. Product photos come from `cdn.dummyjson.com`; offline, icons are shown instead.

## Architecture

```
lib/
  core/                 shared: DI, theme, widgets, Result/Failure, mock network
  features/
    checkout/
      domain/           entities, rules, use cases, repository interface (no Flutter)
      data/             mock backend, JSON models, repository implementation
      presentation/     BLoC, screens, sections, widgets, message mapping
    products/
      presentation/     shop and product page; they use the checkout BLoC
```

Dependencies point inwards: `data` and `presentation` depend on `domain`, and `domain` depends on neither.

### Request flow

```
UI  →  BLoC  →  Use case  →  Repository  →  Data source  →  Mock backend
widgets  events   PlaceOrder   exceptions     interface       checks and
         states   validates    to failures                    prices again
```

1. A widget adds an event such as `OrderSubmitted`.
2. `CheckoutBloc` calls a use case.
3. `PlaceOrder` runs `OrderValidator`; an invalid basket never leaves the app.
4. `CheckoutRepositoryImpl` turns the basket into JSON, applies a 5 second timeout and converts every exception into a typed `Failure`.
5. `CheckoutRemoteDataSource` is the seam a real HTTP client would replace.
6. `MockCheckoutRemoteDataSource` plays the server.

The result comes back as `Success` or `Failed`, so the BLoC handles errors as values and never with `try/catch`.

## State management

One `CheckoutBloc` is shared by the shop, the product page and checkout, so they cannot disagree about the basket or stock. `CheckoutState` keeps separate statuses for the catalogue, the next page, the promo and the order, so one can fail without disturbing the others.

| Event | Concurrency | Reason |
|---|---|---|
| `OrderSubmitted` | `droppable` | A second tap must not create a second order. The handler also checks the state. |
| `PromoCodeSubmitted` | `restartable` | Only the latest code matters. |
| `NextProductsRequested` | `droppable` | Scrolling fires many requests for the same page. |

While an order is being sent, basket and promo changes are ignored.

When errors are cleared:

| Error | Cleared by |
|---|---|
| Network or server error on an order | Trying again, or emptying the basket |
| Expired or invalid code at order time | Changing the promo |
| Rejected promo code | Editing the code field |
| Stock adjustment notice | Closing it, removing that product, or ordering again |



## Mock backend: JSON

Place order request:

```json
{"items": [{"productId": "bottle", "quantity": 2}], "promoCode": "SAVE10"}
```

Response:

```json
{
  "orderId": "ORD-1765180000000",
  "subtotal_minor": 11800,
  "discount_minor": 1180,
  "delivery_fee_minor": 1500,
  "vat_minor": 531,
  "total_minor": 12651,
  "placedAt": "2026-12-08T07:00:00.000Z"
}
```

Promo validation returns `{"code": "SAVE10", "discountPercent": 10}`; a product page returns `{"items": [...], "has_more": true}`. The backend is in-process, so rejections are typed exceptions rather than JSON error bodies. Each call waits 800 ms.



## Promo validation

The format is checked in the app, then the backend decides. `SAVE10` (10%) and `WELCOME20` (20%) work, `EXPIRED` has expired, anything else is invalid. A newer request replaces an older one. A rejected code removes any earlier discount. If a code is refused when ordering, it is removed from the basket and the user is told to check the total.



## Screenshots

| List view | Grid view |
|---|---|
| <img src="screenshots/list_view.png" alt="Shop screen in list view" width="300"> | <img src="screenshots/grid_view.png" alt="Shop screen in grid view" width="300"> |

## Checkout flow

Shop → product page → checkout → promo code → order placed.

| 1. Product page | 2. Checkout | 3. Invalid promo code |
|---|---|---|
| <img src="screenshots/01_product.png" alt="1. Product page" width="250"> | <img src="screenshots/02_checkout.png" alt="2. Checkout" width="250"> | <img src="screenshots/03_promo_invalid.png" alt="3. Invalid promo code" width="250"> |
| **4. Promo applied** |   | **Empty basket** |
| <img src="screenshots/04_promo_applied.png" alt="4. Promo applied" width="250"> |   | <img src="screenshots/06_empty_basket.png" alt="Empty basket" width="250"> |

## Error states

Use the flask icon in the app bar to simulate the backend.

| Network error | Server error |   |
|---|---|---|
| <img src="screenshots/07_network_error.png" alt="Network error" width="250"> | <img src="screenshots/08_server_error.png" alt="Server error" width="250"> |   |
| **Next page failed** |   |   |
| <img src="screenshots/10_load_more_error.png" alt="Next page failed" width="250"> |   |   |

### How to reproduce each state

| To see | Do this |
|---|---|
| Invalid / expired promo | Apply `NOPE123` / `EXPIRED` (valid: `SAVE10`, `WELCOME20`) |
| Network error | Flask → Timeout, then Place Order |
| Server error | Flask → Server error (500), then Place Order |
| Insufficient stock | Add 3 Wireless Headphones, Flask → Stock changed since loading, then Place Order |
| Next page failed | Flask → Server error (500), then scroll to the end of the shop |
| Sold out | Add Essence Mascara Lash Princess (1 in stock), Flask → Stock changed since loading, then Place Order |

## Testing

```
flutter analyze
flutter test
flutter test --coverage
```

| Folder | Covers |
|---|---|
| `test/checkout/domain` | pricing, rules, use cases |
| `test/checkout/data` | models, error mapping, the backend called directly with invalid requests |
| `test/checkout/bloc` | state changes, stock sync, concurrency (controlled with `Completer`) |
| `test/checkout/di_wiring_test.dart` | the rules actually registered in `get_it` |
| `test/checkout/presentation`, `test/products` | user flows and the receipt |

The tests were checked by breaking the code on purpose, 29 ways. 28 were caught. The one that was not is removing `droppable` from order submission alone, because the state check also blocks a duplicate; removing both is caught.

## Decisions and trade-offs

- **One BLoC for shop and checkout.** Basket and stock stay consistent; the class is larger than two would be.
- **Rules as separate classes.** Adding a rule means adding a class and registering it; for five rules this is more files than one function.
- **Rules exist twice (app and backend).** Deliberate. Here both share the limit constants; a real server would own its own.
- **`NonNegativeTotalRule` is kept** although `Cart` already clamps the total: it guards against a future pricing change.
- **No code generation.** Models are written by hand, which is readable at this size.
- **`Result` instead of exceptions** above the repository, so a failure cannot be forgotten.


## Build

```
flutter build apk --release
cp build/app/outputs/flutter-apk/app-release.apk apk/
```

The built APK is at [`apk/app-release.apk`](apk/app-release.apk) (Android 7.0 or newer). It is for testing, not for the Play Store.
