# api_catalog

Lab 11: a product catalogue that reads from [DummyJSON](https://dummyjson.com) with Cubit and Bloc.

- `lib/models` hand-written models with `fromJson`
- `lib/data/product_api.dart` the only place that talks to the network
- `lib/cubit` product list and details
- `lib/bloc` search with `restartable()`
- `lib/screens`, `lib/widgets` the three screens

```
flutter pub get
flutter run
flutter test
```

Answers to the lab questions are in [NOTES.md](NOTES.md).
