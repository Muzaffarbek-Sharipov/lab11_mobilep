# Lab 11 notes

## Part 1

**Field types in product.json**
- number: `price` (9.99), `rating`, `stock`
- list of strings: `tags` (`["beauty","mascara"]`)
- nested object: `dimensions` (`width`, `height`, `depth`)
- list of objects: `reviews` (each has `rating`, `comment`, `date`, `reviewerName`)

**`/products/0`**
Status `404`, body `{"message":"Product with id '0' not found"}`. The body is JSON, but it is an error message and not a product, so the status has to be checked before parsing.

## Part 2

**`json['price'] as double` when the server sends `10`**
`jsonDecode` gives an `int` for `10`, and an `int` is not a `double`, so the cast throws a `TypeError` ("type 'int' is not a subtype of type 'double' in type cast"). It is found at run time, not compile time, because `json['price']` is `dynamic` and the compiler cannot see what is inside. Casting to `num` and calling `.toDouble()` works for both.

**Why test `fromJson` with a saved file**
The file never changes, so the test gives the same result every time, runs offline and fast, and does not depend on the server being up or on its data being edited. A failure means my code is wrong, not the network.

**Missing `tags`**
Decision: a missing or null `tags` key gives an empty list, because the UI can loop over it without a null check. The same goes for `images` and `reviews`. `brand` stays nullable.

## Part 4

**`?delay=3000` and leaving the screen**
The user leaves, `BlocProvider` closes the Cubit, and 3 seconds later the request finishes. Without `isClosed`, `emit` runs on a closed Cubit and throws `StateError: Cannot emit new states after calling close`, an uncaught error from a screen nobody is looking at any more. With the check, the late answer is dropped.

**`isA<...>()` in the Cubit tests**
`ProductsLoaded` has no `==`, so two instances with the same products are still different objects and `expect(..., ProductsLoaded([...]))` would fail. `isA<ProductsLoaded>()` only checks the type. To compare by value, override `==` and `hashCode` in the state classes (or extend `Equatable` and list `products` and `total` in `props`).

## Part 5

**T15, cancelling the old search**
I did not run this by hand on a device. `test/search_bloc_test.dart` ("a new search cancels the old one") does the same thing with a fake client: `phone` is answered after 300 ms, `laptop` right away, and `laptop` is sent 20 ms after `phone`. The states are `SearchLoading`, then `SearchResults` with only the Laptop product. The late `phone` answer never reaches the screen.

## Checkpoint questions

**1. One product, from response to row**
1. `http.Response.body` is a `String` (`lib/data/product_api.dart`, `_get`).
2. `jsonDecode` turns it into a `Map<String, dynamic>`, also in `_get`.
3. `ProductPage.fromJson` reads the `products` list and calls `Product.fromJson` on each `Map` (`lib/models/product_page.dart`, `lib/models/product.dart`), which also builds `Dimensions` and `Review` objects.
4. The `ProductPage` goes back to `ProductsCubit.load` (`lib/cubit/products_cubit.dart`), which puts `page.products` in a `ProductsLoaded` state.
5. `BlocBuilder` in `lib/screens/products_screen.dart` switches on the state and builds a `ProductTile` (`lib/widgets/product_tile.dart`) for each `Product`.

**2. Errors from `getProducts` and what the user sees**
- Status other than 200 (404, 500): `ApiException` with a message about the server, shown as `ProductsError` with a Retry button.
- Timeout after 10 s: `ApiException` "took too long", same screen.
- No network (`ClientException`): `ApiException` "No connection", same screen.
- Body that is not JSON (`FormatException`) or JSON of the wrong shape (`TypeError`): `ApiException` "could not read", same screen.
- When it fails during Load more, the list stays and the message shows above the Load more button.

**3. Cubit or Bloc**
A Cubit is enough when the screen just calls methods: the product list has `load`, `refresh` and `loadMore`, and each one is a plain call. A Bloc fits when there are user events that arrive in a stream and need handling rules: search gets `SearchSubmitted` and `SearchCleared`, and a new search has to cancel the old one, which needs an event transformer. Cubits have no events, so no transformer.

**4. `restartable()`**
When a new `SearchSubmitted` comes while the previous handler is still waiting for the server, the old handler is cancelled and its late `emit` is ignored. With the default transformer (`concurrent`), both run, and whichever answer arrives last wins. If `phone` is slow and `laptop` fast, the user would see laptop results first and then phone results replacing them, for a query that is no longer in the text field.

**5. Why widgets must not call `http.get` or read a `Map`**
1. Testing and reuse: a widget that calls the network can only be tested with a real server, and the same call gets copied into every screen. Behind the Cubit and the API class, tests swap in a `MockClient`.
2. Safety and clarity: a `Map` is untyped, so a wrong key or type is found only at run time, on the screen, and it spreads parsing and error handling into the UI. A model and a state catch it in one place, and the widget only draws a state the compiler checks with an exhaustive `switch`.
