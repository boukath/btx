import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Boitex POS'**
  String get appName;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Restaurant POS'**
  String get loginTitle;

  /// No description provided for @restaurantIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Restaurant ID'**
  String get restaurantIdLabel;

  /// No description provided for @usernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get usernameLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get rememberMe;

  /// No description provided for @forgotPin.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN?'**
  String get forgotPin;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid credentials'**
  String get invalidCredentials;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// No description provided for @contactAdmin.
  ///
  /// In en, this message translates to:
  /// **'Contact administrator'**
  String get contactAdmin;

  /// No description provided for @floorPlan.
  ///
  /// In en, this message translates to:
  /// **'Floor Plan'**
  String get floorPlan;

  /// No description provided for @orders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get orders;

  /// No description provided for @payments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get payments;

  /// No description provided for @kitchen.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get kitchen;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @myOrders.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get myOrders;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @occupied.
  ///
  /// In en, this message translates to:
  /// **'Occupied'**
  String get occupied;

  /// No description provided for @dirty.
  ///
  /// In en, this message translates to:
  /// **'Dirty'**
  String get dirty;

  /// No description provided for @reserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get reserved;

  /// No description provided for @paying.
  ///
  /// In en, this message translates to:
  /// **'Paying'**
  String get paying;

  /// No description provided for @noTableSelected.
  ///
  /// In en, this message translates to:
  /// **'No table selected'**
  String get noTableSelected;

  /// No description provided for @chooseTable.
  ///
  /// In en, this message translates to:
  /// **'Choose a table'**
  String get chooseTable;

  /// No description provided for @searchTables.
  ///
  /// In en, this message translates to:
  /// **'Search tables or guests…'**
  String get searchTables;

  /// No description provided for @addTable.
  ///
  /// In en, this message translates to:
  /// **'Add Table'**
  String get addTable;

  /// No description provided for @tableNumber.
  ///
  /// In en, this message translates to:
  /// **'Table number'**
  String get tableNumber;

  /// No description provided for @seats.
  ///
  /// In en, this message translates to:
  /// **'seats'**
  String get seats;

  /// No description provided for @table.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get table;

  /// No description provided for @openTable.
  ///
  /// In en, this message translates to:
  /// **'Open Table'**
  String get openTable;

  /// No description provided for @markOccupied.
  ///
  /// In en, this message translates to:
  /// **'Mark as Occupied'**
  String get markOccupied;

  /// No description provided for @markDirty.
  ///
  /// In en, this message translates to:
  /// **'Mark as Dirty'**
  String get markDirty;

  /// No description provided for @markAvailable.
  ///
  /// In en, this message translates to:
  /// **'Mark as Available'**
  String get markAvailable;

  /// No description provided for @reserveTable.
  ///
  /// In en, this message translates to:
  /// **'Reserve Table'**
  String get reserveTable;

  /// No description provided for @transferTable.
  ///
  /// In en, this message translates to:
  /// **'Transfer Table'**
  String get transferTable;

  /// No description provided for @splitTable.
  ///
  /// In en, this message translates to:
  /// **'Split Table'**
  String get splitTable;

  /// No description provided for @mergeTables.
  ///
  /// In en, this message translates to:
  /// **'Merge Tables'**
  String get mergeTables;

  /// No description provided for @changeSeats.
  ///
  /// In en, this message translates to:
  /// **'Change Seats'**
  String get changeSeats;

  /// No description provided for @assignServer.
  ///
  /// In en, this message translates to:
  /// **'Assign Server'**
  String get assignServer;

  /// No description provided for @printBill.
  ///
  /// In en, this message translates to:
  /// **'Print Bill'**
  String get printBill;

  /// No description provided for @closeTable.
  ///
  /// In en, this message translates to:
  /// **'Close Table'**
  String get closeTable;

  /// No description provided for @deleteTable.
  ///
  /// In en, this message translates to:
  /// **'Delete Table'**
  String get deleteTable;

  /// No description provided for @qrCode.
  ///
  /// In en, this message translates to:
  /// **'QR Code'**
  String get qrCode;

  /// No description provided for @copyUrl.
  ///
  /// In en, this message translates to:
  /// **'Copy URL'**
  String get copyUrl;

  /// No description provided for @editTable.
  ///
  /// In en, this message translates to:
  /// **'Edit Table'**
  String get editTable;

  /// No description provided for @addNewTable.
  ///
  /// In en, this message translates to:
  /// **'Add New Table'**
  String get addNewTable;

  /// No description provided for @tableNumberHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. T5'**
  String get tableNumberHint;

  /// No description provided for @numberOfSeats.
  ///
  /// In en, this message translates to:
  /// **'Number of seats'**
  String get numberOfSeats;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @orderForTable.
  ///
  /// In en, this message translates to:
  /// **'Order – Table {tableNumber}'**
  String orderForTable(String tableNumber);

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @order.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get order;

  /// No description provided for @seat.
  ///
  /// In en, this message translates to:
  /// **'Seat'**
  String get seat;

  /// No description provided for @drinks.
  ///
  /// In en, this message translates to:
  /// **'Drinks'**
  String get drinks;

  /// No description provided for @specialInstructions.
  ///
  /// In en, this message translates to:
  /// **'Special instructions'**
  String get specialInstructions;

  /// No description provided for @addToOrder.
  ///
  /// In en, this message translates to:
  /// **'Add to Order'**
  String get addToOrder;

  /// No description provided for @noOrderYet.
  ///
  /// In en, this message translates to:
  /// **'No order yet. Add items from the menu.'**
  String get noOrderYet;

  /// No description provided for @clearOrder.
  ///
  /// In en, this message translates to:
  /// **'Clear Order'**
  String get clearOrder;

  /// No description provided for @clearOrderConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear the entire order?'**
  String get clearOrderConfirm;

  /// No description provided for @splitAndPay.
  ///
  /// In en, this message translates to:
  /// **'Split & Pay'**
  String get splitAndPay;

  /// No description provided for @sendToKitchen.
  ///
  /// In en, this message translates to:
  /// **'Send to Kitchen'**
  String get sendToKitchen;

  /// No description provided for @fired.
  ///
  /// In en, this message translates to:
  /// **'Fired'**
  String get fired;

  /// No description provided for @sendToCashier.
  ///
  /// In en, this message translates to:
  /// **'Send to Cashier'**
  String get sendToCashier;

  /// No description provided for @pendingCustomerOrder.
  ///
  /// In en, this message translates to:
  /// **'Customer order pending – Review and Confirm'**
  String get pendingCustomerOrder;

  /// No description provided for @confirmOrder.
  ///
  /// In en, this message translates to:
  /// **'Confirm Order'**
  String get confirmOrder;

  /// No description provided for @modifiers.
  ///
  /// In en, this message translates to:
  /// **'Modifiers'**
  String get modifiers;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @selectOption.
  ///
  /// In en, this message translates to:
  /// **'Select an option'**
  String get selectOption;

  /// No description provided for @splitCheck.
  ///
  /// In en, this message translates to:
  /// **'Split Check'**
  String get splitCheck;

  /// No description provided for @splitBySeat.
  ///
  /// In en, this message translates to:
  /// **'Split by Seat'**
  String get splitBySeat;

  /// No description provided for @customSplit.
  ///
  /// In en, this message translates to:
  /// **'Custom Split'**
  String get customSplit;

  /// No description provided for @equalSplit.
  ///
  /// In en, this message translates to:
  /// **'Equal Split'**
  String get equalSplit;

  /// No description provided for @numberOfGuests.
  ///
  /// In en, this message translates to:
  /// **'Number of guests'**
  String get numberOfGuests;

  /// No description provided for @createChecks.
  ///
  /// In en, this message translates to:
  /// **'Create Checks'**
  String get createChecks;

  /// No description provided for @check.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get check;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// No description provided for @tip.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get tip;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @pay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get pay;

  /// No description provided for @confirmPayment.
  ///
  /// In en, this message translates to:
  /// **'Confirm payment of {amount}?'**
  String confirmPayment(String amount);

  /// No description provided for @paymentSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Payment successful'**
  String get paymentSuccessful;

  /// No description provided for @noChecksCreated.
  ///
  /// In en, this message translates to:
  /// **'No checks created. Go back and split the order first.'**
  String get noChecksCreated;

  /// No description provided for @paymentProcessedMainOnly.
  ///
  /// In en, this message translates to:
  /// **'Payment can only be processed on Main POS'**
  String get paymentProcessedMainOnly;

  /// No description provided for @dashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboardTitle;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @todayRevenue.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Revenue'**
  String get todayRevenue;

  /// No description provided for @activeOrders.
  ///
  /// In en, this message translates to:
  /// **'Active Orders'**
  String get activeOrders;

  /// No description provided for @occupancyRate.
  ///
  /// In en, this message translates to:
  /// **'Occupancy Rate'**
  String get occupancyRate;

  /// No description provided for @pendingPayments.
  ///
  /// In en, this message translates to:
  /// **'Pending Payments'**
  String get pendingPayments;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @newOrder.
  ///
  /// In en, this message translates to:
  /// **'New Order'**
  String get newOrder;

  /// No description provided for @manageTables.
  ///
  /// In en, this message translates to:
  /// **'Manage Tables'**
  String get manageTables;

  /// No description provided for @takePayment.
  ///
  /// In en, this message translates to:
  /// **'Take Payment'**
  String get takePayment;

  /// No description provided for @reservations.
  ///
  /// In en, this message translates to:
  /// **'Reservations'**
  String get reservations;

  /// No description provided for @printReports.
  ///
  /// In en, this message translates to:
  /// **'Print Reports'**
  String get printReports;

  /// No description provided for @liveFloorStatus.
  ///
  /// In en, this message translates to:
  /// **'Live Floor Status'**
  String get liveFloorStatus;

  /// No description provided for @activeOrdersFeed.
  ///
  /// In en, this message translates to:
  /// **'Active Orders'**
  String get activeOrdersFeed;

  /// No description provided for @noOrders.
  ///
  /// In en, this message translates to:
  /// **'No active orders'**
  String get noOrders;

  /// No description provided for @dining.
  ///
  /// In en, this message translates to:
  /// **'Dining'**
  String get dining;

  /// No description provided for @ordering.
  ///
  /// In en, this message translates to:
  /// **'Ordering'**
  String get ordering;

  /// No description provided for @seated.
  ///
  /// In en, this message translates to:
  /// **'Seated'**
  String get seated;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String minutesShort(String minutes);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @restaurantInfo.
  ///
  /// In en, this message translates to:
  /// **'Restaurant Info'**
  String get restaurantInfo;

  /// No description provided for @restaurantName.
  ///
  /// In en, this message translates to:
  /// **'Restaurant Name'**
  String get restaurantName;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @manageMenu.
  ///
  /// In en, this message translates to:
  /// **'Manage Menu'**
  String get manageMenu;

  /// No description provided for @editFloorPlan.
  ///
  /// In en, this message translates to:
  /// **'Edit Floor Plan'**
  String get editFloorPlan;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @userManagement.
  ///
  /// In en, this message translates to:
  /// **'User Management'**
  String get userManagement;

  /// No description provided for @manageUsers.
  ///
  /// In en, this message translates to:
  /// **'Manage Users'**
  String get manageUsers;

  /// No description provided for @addUser.
  ///
  /// In en, this message translates to:
  /// **'Add User'**
  String get addUser;

  /// No description provided for @editUser.
  ///
  /// In en, this message translates to:
  /// **'Edit User'**
  String get editUser;

  /// No description provided for @deleteUser.
  ///
  /// In en, this message translates to:
  /// **'Delete User'**
  String get deleteUser;

  /// No description provided for @deleteUserConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this user?'**
  String get deleteUserConfirm;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @adminRole.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get adminRole;

  /// No description provided for @waiterRole.
  ///
  /// In en, this message translates to:
  /// **'Waiter'**
  String get waiterRole;

  /// No description provided for @chefRole.
  ///
  /// In en, this message translates to:
  /// **'Chef'**
  String get chefRole;

  /// No description provided for @isActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get isActive;

  /// No description provided for @userSaved.
  ///
  /// In en, this message translates to:
  /// **'User saved'**
  String get userSaved;

  /// No description provided for @userDeleted.
  ///
  /// In en, this message translates to:
  /// **'User deleted'**
  String get userDeleted;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @menuManagement.
  ///
  /// In en, this message translates to:
  /// **'Menu Management'**
  String get menuManagement;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add Item'**
  String get addItem;

  /// No description provided for @addMenuItem.
  ///
  /// In en, this message translates to:
  /// **'Add Menu Item'**
  String get addMenuItem;

  /// No description provided for @editMenuItem.
  ///
  /// In en, this message translates to:
  /// **'Edit Menu Item'**
  String get editMenuItem;

  /// No description provided for @quickAdd.
  ///
  /// In en, this message translates to:
  /// **'Quick Add'**
  String get quickAdd;

  /// No description provided for @generateMenuQR.
  ///
  /// In en, this message translates to:
  /// **'Generate Menu QR'**
  String get generateMenuQR;

  /// No description provided for @searchMenu.
  ///
  /// In en, this message translates to:
  /// **'Search menu...'**
  String get searchMenu;

  /// No description provided for @editItem.
  ///
  /// In en, this message translates to:
  /// **'Edit Item'**
  String get editItem;

  /// No description provided for @duplicateItem.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicateItem;

  /// No description provided for @deleteItem.
  ///
  /// In en, this message translates to:
  /// **'Delete Item'**
  String get deleteItem;

  /// No description provided for @deleteItemConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this item?'**
  String get deleteItemConfirm;

  /// No description provided for @toggleAvailability.
  ///
  /// In en, this message translates to:
  /// **'Toggle Availability'**
  String get toggleAvailability;

  /// No description provided for @itemName.
  ///
  /// In en, this message translates to:
  /// **'Item Name'**
  String get itemName;

  /// No description provided for @dishName.
  ///
  /// In en, this message translates to:
  /// **'Dish Name'**
  String get dishName;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All Categories'**
  String get allCategories;

  /// No description provided for @itemUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get itemUnavailable;

  /// No description provided for @newCategory.
  ///
  /// In en, this message translates to:
  /// **'New Category'**
  String get newCategory;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photo;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGallery;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove Photo'**
  String get removePhoto;

  /// No description provided for @dietaryTags.
  ///
  /// In en, this message translates to:
  /// **'Dietary Tags'**
  String get dietaryTags;

  /// No description provided for @prepTime.
  ///
  /// In en, this message translates to:
  /// **'Prep Time (min)'**
  String get prepTime;

  /// No description provided for @prepTimeMinutes.
  ///
  /// In en, this message translates to:
  /// **'Prep Time (min)'**
  String get prepTimeMinutes;

  /// No description provided for @spiceLevel.
  ///
  /// In en, this message translates to:
  /// **'Spice Level'**
  String get spiceLevel;

  /// No description provided for @calories.
  ///
  /// In en, this message translates to:
  /// **'Calories (kcal)'**
  String get calories;

  /// No description provided for @caloriesKcal.
  ///
  /// In en, this message translates to:
  /// **'Calories (kcal)'**
  String get caloriesKcal;

  /// No description provided for @availability.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get availability;

  /// No description provided for @manageModifiers.
  ///
  /// In en, this message translates to:
  /// **'Manage Modifiers'**
  String get manageModifiers;

  /// No description provided for @noMenuItems.
  ///
  /// In en, this message translates to:
  /// **'No menu items yet. Tap + to add your first dish.'**
  String get noMenuItems;

  /// No description provided for @menuQRTitle.
  ///
  /// In en, this message translates to:
  /// **'Menu QR Code'**
  String get menuQRTitle;

  /// No description provided for @scanToView.
  ///
  /// In en, this message translates to:
  /// **'Scan to view our menu'**
  String get scanToView;

  /// No description provided for @viewFullMenu.
  ///
  /// In en, this message translates to:
  /// **'View Full Menu'**
  String get viewFullMenu;

  /// No description provided for @showMenu.
  ///
  /// In en, this message translates to:
  /// **'Show Menu'**
  String get showMenu;

  /// No description provided for @modifierGroups.
  ///
  /// In en, this message translates to:
  /// **'Modifier Groups'**
  String get modifierGroups;

  /// No description provided for @addModifierGroup.
  ///
  /// In en, this message translates to:
  /// **'Add Modifier Group'**
  String get addModifierGroup;

  /// No description provided for @groupName.
  ///
  /// In en, this message translates to:
  /// **'Group Name'**
  String get groupName;

  /// No description provided for @isRequired.
  ///
  /// In en, this message translates to:
  /// **'Is Required'**
  String get isRequired;

  /// No description provided for @minSelection.
  ///
  /// In en, this message translates to:
  /// **'Min Selection'**
  String get minSelection;

  /// No description provided for @maxSelection.
  ///
  /// In en, this message translates to:
  /// **'Max Selection'**
  String get maxSelection;

  /// No description provided for @options.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get options;

  /// No description provided for @addOption.
  ///
  /// In en, this message translates to:
  /// **'Add Option'**
  String get addOption;

  /// No description provided for @optionName.
  ///
  /// In en, this message translates to:
  /// **'Option Name'**
  String get optionName;

  /// No description provided for @priceAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Price Adjustment'**
  String get priceAdjustment;

  /// No description provided for @noModifiers.
  ///
  /// In en, this message translates to:
  /// **'No modifiers'**
  String get noModifiers;

  /// No description provided for @kitchenDisplay.
  ///
  /// In en, this message translates to:
  /// **'Kitchen Display'**
  String get kitchenDisplay;

  /// No description provided for @noFiredItems.
  ///
  /// In en, this message translates to:
  /// **'No fired items'**
  String get noFiredItems;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @pendingCustomerOrders.
  ///
  /// In en, this message translates to:
  /// **'Pending Customer Orders'**
  String get pendingCustomerOrders;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get noNotifications;

  /// No description provided for @reservationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reservations'**
  String get reservationsTitle;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @floorEditor.
  ///
  /// In en, this message translates to:
  /// **'Floor Plan Editor'**
  String get floorEditor;

  /// No description provided for @phoneEditorDisabled.
  ///
  /// In en, this message translates to:
  /// **'Please use a tablet or desktop to edit the floor plan.'**
  String get phoneEditorDisabled;

  /// No description provided for @connectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get connectionTitle;

  /// No description provided for @mainPos.
  ///
  /// In en, this message translates to:
  /// **'Main POS (Server)'**
  String get mainPos;

  /// No description provided for @commandePos.
  ///
  /// In en, this message translates to:
  /// **'Commande POS (Client)'**
  String get commandePos;

  /// No description provided for @startServer.
  ///
  /// In en, this message translates to:
  /// **'Start Server'**
  String get startServer;

  /// No description provided for @serverRunning.
  ///
  /// In en, this message translates to:
  /// **'Server running on {ip}:{port}'**
  String serverRunning(String ip, String port);

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get connecting;

  /// No description provided for @connectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach server. Ensure both devices are on the same network and the IP is correct.'**
  String get connectionFailed;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @connectionHelp.
  ///
  /// In en, this message translates to:
  /// **'1. Ensure Main POS firewall allows port 8080.\n2. Verify that the phone/tablet Wi‑Fi is connected to the same router.\n3. Use the IP shown on the Main POS screen.'**
  String get connectionHelp;

  /// No description provided for @selectTableTitle.
  ///
  /// In en, this message translates to:
  /// **'Select a Table'**
  String get selectTableTitle;

  /// No description provided for @demoMode.
  ///
  /// In en, this message translates to:
  /// **'Use Demo Mode'**
  String get demoMode;

  /// No description provided for @orderReady.
  ///
  /// In en, this message translates to:
  /// **'Order ready'**
  String get orderReady;

  /// No description provided for @itemReady.
  ///
  /// In en, this message translates to:
  /// **'Item ready: {item} (Table {table})'**
  String itemReady(String item, String table);

  /// No description provided for @markAsServed.
  ///
  /// In en, this message translates to:
  /// **'Mark as Served'**
  String get markAsServed;

  /// No description provided for @waitingPreparation.
  ///
  /// In en, this message translates to:
  /// **'Waiting for preparation'**
  String get waitingPreparation;

  /// No description provided for @markItemServed.
  ///
  /// In en, this message translates to:
  /// **'Served'**
  String get markItemServed;

  /// No description provided for @markReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get markReady;

  /// No description provided for @serve.
  ///
  /// In en, this message translates to:
  /// **'Serve'**
  String get serve;

  /// No description provided for @chefAppBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Kitchen – Boitex'**
  String get chefAppBarTitle;

  /// No description provided for @markItemReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get markItemReady;

  /// No description provided for @itemReadyNotification.
  ///
  /// In en, this message translates to:
  /// **'{item} ready (Table {table})'**
  String itemReadyNotification(Object item, Object table);

  /// No description provided for @waitingForService.
  ///
  /// In en, this message translates to:
  /// **'Waiting for service'**
  String get waitingForService;

  /// No description provided for @noActiveTickets.
  ///
  /// In en, this message translates to:
  /// **'No active orders'**
  String get noActiveTickets;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
