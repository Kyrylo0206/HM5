# Plan

## Scope

The goal of this homework is to build the logic behind a small shopping app for macOS, while keeping the public interfaces from the starter code unchanged. The work covers the three modules, the dependencies in `Package.swift`, the optional discount bonus and a set of extra tests. The design of the app screen is not graded, so the code of `ShopDemo` stays as it was.

## Module responsibilities

- `CartDomain` has no dependencies, and it holds the main rules of the app, such as products, cart lines, quantities, the subtotal and the final price with a discount.
- `CatalogData` depends only on `CartDomain`, and its job is to turn JSON data into a list of products, using either local data or a function which gets the data.
- `ShoppingApp` depends on `CartDomain` and `CatalogData`, and it connects them by keeping the catalog state and the cart in one `Shop` object.

## Steps

1. Add the two missing dependencies to `Package.swift`, because the starter code does not build without them.
2. Write the cart rules, including the checks for invalid products, unknown products and numbers which are too large for `Int`.
3. Write both catalog sources, which share one decoding function, so local and remote data are always read in the same way.
4. Write the `Shop` class, which receives its catalog source from outside and changes its state during every reload.
5. Add the discount calculation for the bonus task.
6. Add tests for each module, and then complete this plan and the worklog.

## Acceptance checks

- `swift test` finishes without any failures, including the two example tests from the starter.
- `swift package dump-package` shows exactly the dependencies from the table in the task.
- A failed action, for example adding an invalid product or removing an unknown one, does not change the cart.
- The state of `Shop` is `.loading` while the source is working, and after that it becomes `.loaded` or `.failed`.
- A negative discount, or a discount which is bigger than the subtotal, throws an error.
- The `ShopDemo` app builds and starts.
