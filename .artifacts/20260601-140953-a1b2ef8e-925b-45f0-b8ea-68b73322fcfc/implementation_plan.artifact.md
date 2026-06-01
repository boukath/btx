# Full‑Screen Toggle + Left Action Bar Widget Separation

This plan outlines the steps to add a full-screen toggle button to the `CommandCentreScreen` and refactor the `LeftActionBar` to use separate widget files for its action buttons.

## User Review Required

- **Action Buttons Already Exist**: During research, I found that `TableActionButton`, `SendActionButton`, `ReceiptActionButton`, `CancelActionButton`, `TransferActionButton`, `MoreActionButton`, and `SettingsActionButton` already exist in `lib/src/features/command_centre/presentation/widgets/`. I will update them to ensure they perfectly match the new requirements if needed, and refactor `LeftActionBar` to use them.
- **Full-Screen Implementation**: I will use `SystemChrome.setEnabledSystemUIMode` as requested. Note that on some Android versions/devices, "full-screen" behavior might vary slightly depending on the OS navigation bar settings.

## Proposed Changes

### Command Centre Component

#### [NEW] [fullscreen_toggle_button.dart](file:///C:/Project/btx/lib/src/features/command_centre/presentation/widgets/fullscreen_toggle_button.dart)

- Implement a floating circular button (40x40dp).
- Use `SystemChrome.setEnabledSystemUIMode` to toggle full-screen.
- State managed via `useState` (using `flutter_hooks`) or a simple `StatefulWidget`.

#### [command_centre_screen.dart](file:///C:/Project/btx/lib/src/features/command_centre/presentation/screens/command_centre_screen.dart)

- Wrap the `LayoutBuilder` content or the `Stack` in the `CommandCentreScreen` to include the `FullscreenToggleButton`.
- Position it at the top-right of the menu area with 16dp margins.

#### [left_action_bar.dart](file:///C:/Project/btx/lib/src/features/command_centre/presentation/widgets/left_action_bar.dart)

- Remove the internal `_BarButton` and `_ConfirmCancelDialog` classes.
- Replace the `Column` children with the seven new/existing specialized action button widgets.
- Ensure the layout matches the 80dp width and `#FAFAFA` background.

#### [Existing Action Buttons](file:///C:/Project/btx/lib/src/features/command_centre/presentation/widgets/)

- I will perform a quick pass over `table_action_button.dart`, `send_action_button.dart`, etc., to ensure they match the specific logic requested (e.g., `CancelActionButton` being red when enabled).

---

## Verification Plan

### Automated Tests
- I will check if there are existing widget tests for `CommandCentreScreen` and run them.
- Command: `flutter test lib/src/features/command_centre/presentation/screens/command_centre_screen_test.dart` (if it exists).

### Manual Verification
- Since I am an AI, I cannot "see" the app in real-time, but I will:
    - Use `analyze_file` to ensure no syntax errors or linting issues.
    - Review the generated code against the design requirements.
    - (If requested) I can use `render_compose_preview` if applicable, although this is standard Flutter, not Compose. (Wait, `render_compose_preview` is for Jetpack Compose. For Flutter, I'll rely on static analysis and code review).
    - I can take a screenshot if I had a running device, but since I am in a development environment, I will focus on code correctness.
