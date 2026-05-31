# Boitex Menu Pro Implementation Plan

Transform the basic menu management into a premium, feature-rich menu engine with dish photography, advanced attributes, drag-and-drop organization, and live sync.

## User Review Required

- **Image Storage**: Images will be stored in the app's document directory under `menu_images/`.
- **Static Server**: The `CustomerWebServer` will be modified to serve these images on port 8081.
- **Sync Logic**: Only URLs are synced via WebSockets. Commande POS devices will download and cache images using `cached_network_image`.

## Proposed Changes

### Dependencies

#### [pubspec.yaml](file:///C:/Project/btx/pubspec.yaml)
- Add `image_picker`, `image`, `path_provider`, `qr_flutter`, `cached_network_image`.

---

### Models & Logic

#### [menu_item.dart](file:///C:/Project/btx/lib/src/features/menu/models/menu_item.dart)
- Update `MenuItem` with: `imageUrl`, `description`, `dietaryTags`, `prepTimeMinutes`, `isAvailable`, `sortOrder`, `spiceLevel`, `calories`.
- Update `toMap`, `fromMap`, and `copyWith`.

#### [menu_provider.dart](file:///C:/Project/btx/lib/src/features/menu/providers/menu_provider.dart)
- Add methods for reordering: `updateItemSortOrder`, `reorderCategories`.
- Ensure state updates trigger sync.

#### [NEW] [image_utils.dart](file:///C:/Project/btx/lib/src/core/utils/image_utils.dart)
- Utility to pick, resize (max 800px), and save images to local storage.

---

### Networking & Sync

#### [http_server.dart](file:///C:/Project/btx/lib/src/core/network/http_server.dart)
- Modify `CustomerWebServer` to serve static files from the `menu_images` directory when the path starts with `/images/`.

#### [sync_message_handler.dart](file:///C:/Project/btx/lib/src/core/network/sync_message_handler.dart)
- Add handling for `menu_updated` messages to ensure all clients stay in sync when an item is modified or reordered.

#### [sync_service.dart](file:///C:/Project/btx/lib/src/core/network/sync_service.dart)
- Add helper methods to broadcast menu changes.

---

### UI Components (Presentation)

#### [NEW] [menu_item_editor_screen.dart](file:///C:/Project/btx/lib/src/features/menu/presentation/screens/menu_item_editor_screen.dart)
- Full-screen editor with photo picker, rich attributes, and modifier management.

#### [NEW] [menu_item_photo_picker.dart](file:///C:/Project/btx/lib/src/features/menu/presentation/widgets/menu_item_photo_picker.dart)
- Widget for capturing/uploading dish photos.

#### [NEW] [dietary_tags_selector.dart](file:///C:/Project/btx/lib/src/features/menu/presentation/widgets/dietary_tags_selector.dart)
- Multi-select chips for dietary tags.

#### [NEW] [modifier_editor_sheet.dart](file:///C:/Project/btx/lib/src/features/menu/presentation/widgets/modifier_editor_sheet.dart)
- Polished bottom sheet for managing modifier groups and options.

#### [NEW] [quick_add_dialog.dart](file:///C:/Project/btx/lib/src/features/menu/presentation/widgets/quick_add_dialog.dart)
- Streamlined dialog for fast item creation.

#### [NEW] [menu_qr_dialog.dart](file:///C:/Project/btx/lib/src/features/menu/presentation/widgets/menu_qr_dialog.dart)
- Generates and displays a QR code for the customer menu.

#### [menu_management_screen.dart](file:///C:/Project/btx/lib/src/features/menu/presentation/screens/menu_management_screen.dart)
- Complete redesign with `ReorderableListView`, grouping, search, and thumbnails.

#### [menu_item_card.dart](file:///C:/Project/btx/lib/src/features/order/presentation/widgets/menu_item_card.dart)
- Update to display item images with a placeholder fallback.

---

### Navigation & Localization

#### [router.dart](file:///C:/Project/btx/lib/src/core/router/router.dart)
- Add route for the full-screen menu item editor.

#### [app_en.arb](file:///C:/Project/btx/lib/l10n/app_en.arb), [app_fr.arb](file:///C:/Project/btx/lib/l10n/app_fr.arb), [app_ar.arb](file:///C:/Project/btx/lib/l10n/app_ar.arb)
- Add all required localization keys for the new features.

## Verification Plan

### Automated Tests
- Run `flutter test` to ensure no regressions in existing logic.

### Manual Verification
- **Main POS**: Add a new item with a photo, dietary tags, and price.
- **Main POS**: Reorder categories and items via drag-and-drop.
- **Commande POS**: Verify that the new item appears with its photo and tags.
- **Commande POS**: Verify that the order matches the Main POS.
- **QR Code**: Generate a QR code and verify it contains the correct URL.
- **Search**: Test filtering by name, category, and dietary tags.
- **Quick Add**: Test fast item creation.
- **Offline**: Disable network on Commande POS and verify cached images are displayed.
