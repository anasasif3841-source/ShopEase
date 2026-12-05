# ShopEase Requirements and Verification Status

| Requirement | Implementation in source | Verification needed on device |
|---|---|---|
| Home screen and product catalogue | DummyJSON API | Yes |
| Search and categories | Implemented | Yes |
| Price/rating filters and sorting | Implemented | Yes |
| Compact responsive product cards | Implemented | Yes |
| Scroll-responsive search/filter panel | Hide on downward scroll; expand on upward scroll | Yes |
| Product detail and image gallery | Implemented | Yes |
| Wishlist add/remove and persistence | Implemented | Yes |
| Cart add, quantity, total and persistence | Implemented | Yes |
| Saved addresses add/edit/select/delete | Implemented with Hive | Yes |
| Cash on Delivery checkout | Implemented locally | Yes |
| Order creation and local order history | Implemented with Hive | Yes |
| Order details and demo status timeline | Implemented | Yes |
| BLoC/Cubit | Implemented for feature state | Yes |
| Clean Architecture / repository separation | Feature-based structure | Review |
| Dio, get_it, GoRouter, Hive | Implemented | Yes |
| Cached images and shimmer placeholders | Implemented | Yes |
| Light and dark themes | Implemented | Yes |
| Firebase / Stripe | Not used | N/A |
| Release APK, GitHub, screenshots and demo video | User-side deliverables | Still required |

Important: Source updates are prepared, but this environment does not have Flutter/Dart installed, so `flutter analyze`, `flutter test`, Chrome runtime testing and APK compilation have not been executed here. The product catalogue uses DummyJSON and therefore requires internet. Orders and delivery status are local demo records, not live fulfilment.
