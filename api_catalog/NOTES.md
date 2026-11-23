# Lab 11 notes

## Part 1

**Field types in product.json**
- number: `price` (9.99), `rating`, `stock`
- list of strings: `tags` (`["beauty","mascara"]`)
- nested object: `dimensions` (`width`, `height`, `depth`)
- list of objects: `reviews` (each has `rating`, `comment`, `date`, `reviewerName`)

**`/products/0`**
Status `404`, body `{"message":"Product with id '0' not found"}`. The body is JSON, but it is an error message and not a product, so the status has to be checked before parsing.
