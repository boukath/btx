// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Boitex POS';

  @override
  String get loginTitle => 'Restaurant POS';

  @override
  String get restaurantIdLabel => 'Restaurant ID';

  @override
  String get usernameLabel => 'Username';

  @override
  String get passwordLabel => 'Password';

  @override
  String get rememberMe => 'Remember me';

  @override
  String get forgotPin => 'Forgot PIN?';

  @override
  String get signIn => 'Sign In';

  @override
  String get invalidCredentials => 'Invalid credentials';

  @override
  String get fieldRequired => 'Required';

  @override
  String get contactAdmin => 'Contact administrator';

  @override
  String get floorPlan => 'Floor Plan';

  @override
  String get orders => 'Orders';

  @override
  String get payments => 'Payments';

  @override
  String get kitchen => 'Kitchen';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get settings => 'Settings';

  @override
  String get myOrders => 'My Orders';

  @override
  String get all => 'All';

  @override
  String get available => 'Available';

  @override
  String get occupied => 'Occupied';

  @override
  String get dirty => 'Dirty';

  @override
  String get reserved => 'Reserved';

  @override
  String get paying => 'Paying';

  @override
  String get noTableSelected => 'No table selected';

  @override
  String get chooseTable => 'Choose a table';

  @override
  String get searchTables => 'Search tables or guests…';

  @override
  String get addTable => 'Add Table';

  @override
  String get tableNumber => 'Table number';

  @override
  String get seats => 'seats';

  @override
  String get table => 'Table';

  @override
  String get openTable => 'Open Table';

  @override
  String get markOccupied => 'Mark as Occupied';

  @override
  String get markDirty => 'Mark as Dirty';

  @override
  String get markAvailable => 'Mark as Available';

  @override
  String get reserveTable => 'Reserve Table';

  @override
  String get transferTable => 'Transfer Table';

  @override
  String get splitTable => 'Split Table';

  @override
  String get mergeTables => 'Merge Tables';

  @override
  String get changeSeats => 'Change Seats';

  @override
  String get assignServer => 'Assign Server';

  @override
  String get printBill => 'Print Bill';

  @override
  String get closeTable => 'Close Table';

  @override
  String get deleteTable => 'Delete Table';

  @override
  String get qrCode => 'QR Code';

  @override
  String get copyUrl => 'Copy URL';

  @override
  String get editTable => 'Edit Table';

  @override
  String get addNewTable => 'Add New Table';

  @override
  String get tableNumberHint => 'e.g. T5';

  @override
  String get numberOfSeats => 'Number of seats';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get delete => 'Delete';

  @override
  String orderForTable(String tableNumber) {
    return 'Order – Table $tableNumber';
  }

  @override
  String get menu => 'Menu';

  @override
  String get order => 'Order';

  @override
  String get seat => 'Seat';

  @override
  String get drinks => 'Drinks';

  @override
  String get specialInstructions => 'Special instructions';

  @override
  String get addToOrder => 'Add to Order';

  @override
  String get noOrderYet => 'No order yet. Add items from the menu.';

  @override
  String get clearOrder => 'Clear Order';

  @override
  String get clearOrderConfirm => 'Clear the entire order?';

  @override
  String get splitAndPay => 'Split & Pay';

  @override
  String get sendToKitchen => 'Send to Kitchen';

  @override
  String get fired => 'Fired';

  @override
  String get sendToCashier => 'Send to Cashier';

  @override
  String get pendingCustomerOrder =>
      'Customer order pending – Review and Confirm';

  @override
  String get confirmOrder => 'Confirm Order';

  @override
  String get modifiers => 'Modifiers';

  @override
  String get required => 'Required';

  @override
  String get selectOption => 'Select an option';

  @override
  String get splitCheck => 'Split Check';

  @override
  String get splitBySeat => 'Split by Seat';

  @override
  String get customSplit => 'Custom Split';

  @override
  String get equalSplit => 'Equal Split';

  @override
  String get numberOfGuests => 'Number of guests';

  @override
  String get createChecks => 'Create Checks';

  @override
  String get check => 'Check';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get discount => 'Discount';

  @override
  String get tip => 'Tip';

  @override
  String get total => 'Total';

  @override
  String get pay => 'Pay';

  @override
  String confirmPayment(String amount) {
    return 'Confirm payment of $amount?';
  }

  @override
  String get paymentSuccessful => 'Payment successful';

  @override
  String get noChecksCreated =>
      'No checks created. Go back and split the order first.';

  @override
  String get paymentProcessedMainOnly =>
      'Payment can only be processed on Main POS';

  @override
  String get dashboardTitle => 'Dashboard';

  @override
  String get overview => 'Overview';

  @override
  String get todayRevenue => 'Today\'s Revenue';

  @override
  String get activeOrders => 'Active Orders';

  @override
  String get occupancyRate => 'Occupancy Rate';

  @override
  String get pendingPayments => 'Pending Payments';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get newOrder => 'New Order';

  @override
  String get manageTables => 'Manage Tables';

  @override
  String get takePayment => 'Take Payment';

  @override
  String get reservations => 'Reservations';

  @override
  String get printReports => 'Print Reports';

  @override
  String get liveFloorStatus => 'Live Floor Status';

  @override
  String get activeOrdersFeed => 'Active Orders';

  @override
  String get noOrders => 'No active orders';

  @override
  String get dining => 'Dining';

  @override
  String get ordering => 'Ordering';

  @override
  String get seated => 'Seated';

  @override
  String minutesShort(String minutes) {
    return '${minutes}m';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get restaurantInfo => 'Restaurant Info';

  @override
  String get restaurantName => 'Restaurant Name';

  @override
  String get currency => 'Currency';

  @override
  String get manageMenu => 'Manage Menu';

  @override
  String get editFloorPlan => 'Edit Floor Plan';

  @override
  String get logout => 'Logout';

  @override
  String get profile => 'Profile';

  @override
  String get userManagement => 'User Management';

  @override
  String get manageUsers => 'Manage Users';

  @override
  String get addUser => 'Add User';

  @override
  String get editUser => 'Edit User';

  @override
  String get deleteUser => 'Delete User';

  @override
  String get deleteUserConfirm => 'Are you sure you want to delete this user?';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get fullName => 'Full Name';

  @override
  String get role => 'Role';

  @override
  String get adminRole => 'Administrator';

  @override
  String get waiterRole => 'Waiter';

  @override
  String get chefRole => 'Chef';

  @override
  String get isActive => 'Active';

  @override
  String get userSaved => 'User saved';

  @override
  String get userDeleted => 'User deleted';

  @override
  String get save => 'Save';

  @override
  String get menuManagement => 'Menu Management';

  @override
  String get addItem => 'Add Item';

  @override
  String get addMenuItem => 'Add Menu Item';

  @override
  String get editMenuItem => 'Edit Menu Item';

  @override
  String get quickAdd => 'Quick Add';

  @override
  String get generateMenuQR => 'Generate Menu QR';

  @override
  String get searchMenu => 'Search menu...';

  @override
  String get editItem => 'Edit Item';

  @override
  String get duplicateItem => 'Duplicate';

  @override
  String get deleteItem => 'Delete Item';

  @override
  String get deleteItemConfirm => 'Delete this item?';

  @override
  String get toggleAvailability => 'Toggle Availability';

  @override
  String get itemName => 'Item Name';

  @override
  String get dishName => 'Dish Name';

  @override
  String get category => 'Category';

  @override
  String get allCategories => 'All Categories';

  @override
  String get itemUnavailable => 'Unavailable';

  @override
  String get newCategory => 'New Category';

  @override
  String get price => 'Price';

  @override
  String get description => 'Description';

  @override
  String get photo => 'Photo';

  @override
  String get takePhoto => 'Take Photo';

  @override
  String get chooseFromGallery => 'Choose from Gallery';

  @override
  String get removePhoto => 'Remove Photo';

  @override
  String get dietaryTags => 'Dietary Tags';

  @override
  String get prepTime => 'Prep Time (min)';

  @override
  String get prepTimeMinutes => 'Prep Time (min)';

  @override
  String get spiceLevel => 'Spice Level';

  @override
  String get calories => 'Calories (kcal)';

  @override
  String get caloriesKcal => 'Calories (kcal)';

  @override
  String get availability => 'Available';

  @override
  String get manageModifiers => 'Manage Modifiers';

  @override
  String get noMenuItems => 'No menu items yet. Tap + to add your first dish.';

  @override
  String get menuQRTitle => 'Menu QR Code';

  @override
  String get scanToView => 'Scan to view our menu';

  @override
  String get viewFullMenu => 'View Full Menu';

  @override
  String get showMenu => 'Show Menu';

  @override
  String get modifierGroups => 'Modifier Groups';

  @override
  String get addModifierGroup => 'Add Modifier Group';

  @override
  String get groupName => 'Group Name';

  @override
  String get isRequired => 'Is Required';

  @override
  String get minSelection => 'Min Selection';

  @override
  String get maxSelection => 'Max Selection';

  @override
  String get options => 'Options';

  @override
  String get addOption => 'Add Option';

  @override
  String get optionName => 'Option Name';

  @override
  String get priceAdjustment => 'Price Adjustment';

  @override
  String get noModifiers => 'No modifiers';

  @override
  String get kitchenDisplay => 'Kitchen Display';

  @override
  String get noFiredItems => 'No fired items';

  @override
  String get notifications => 'Notifications';

  @override
  String get pendingCustomerOrders => 'Pending Customer Orders';

  @override
  String get noNotifications => 'No notifications';

  @override
  String get reservationsTitle => 'Reservations';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get floorEditor => 'Floor Plan Editor';

  @override
  String get phoneEditorDisabled =>
      'Please use a tablet or desktop to edit the floor plan.';

  @override
  String get connectionTitle => 'Connection';

  @override
  String get mainPos => 'Main POS (Server)';

  @override
  String get commandePos => 'Commande POS (Client)';

  @override
  String get startServer => 'Start Server';

  @override
  String serverRunning(String ip, String port) {
    return 'Server running on $ip:$port';
  }

  @override
  String get connect => 'Connect';

  @override
  String get connecting => 'Connecting…';

  @override
  String get connectionFailed =>
      'Cannot reach server. Ensure both devices are on the same network and the IP is correct.';

  @override
  String get help => 'Help';

  @override
  String get connectionHelp =>
      '1. Ensure Main POS firewall allows port 8080.\n2. Verify that the phone/tablet Wi‑Fi is connected to the same router.\n3. Use the IP shown on the Main POS screen.';

  @override
  String get selectTableTitle => 'Select a Table';

  @override
  String get demoMode => 'Use Demo Mode';

  @override
  String get orderReady => 'Order ready';

  @override
  String itemReady(String item, String table) {
    return 'Item ready: $item (Table $table)';
  }

  @override
  String get markAsServed => 'Mark as Served';

  @override
  String get waitingPreparation => 'Waiting for preparation';

  @override
  String get markItemServed => 'Served';

  @override
  String get markReady => 'Ready';

  @override
  String get serve => 'Serve';

  @override
  String get chefAppBarTitle => 'Kitchen – Boitex';

  @override
  String get markItemReady => 'Ready';

  @override
  String itemReadyNotification(Object item, Object table) {
    return '$item ready (Table $table)';
  }

  @override
  String get waitingForService => 'Waiting for service';

  @override
  String get noActiveTickets => 'No active orders';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get ok => 'OK';

  @override
  String get error => 'Error';

  @override
  String get success => 'Success';
}
