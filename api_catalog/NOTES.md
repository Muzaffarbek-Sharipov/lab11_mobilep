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
