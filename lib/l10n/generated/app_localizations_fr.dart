// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Boitex POS';

  @override
  String get loginTitle => 'Restaurant POS';

  @override
  String get restaurantIdLabel => 'ID Restaurant';

  @override
  String get usernameLabel => 'Nom d\'utilisateur';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get rememberMe => 'Se souvenir de moi';

  @override
  String get forgotPin => 'Code PIN oublié ?';

  @override
  String get signIn => 'Se connecter';

  @override
  String get invalidCredentials => 'Identifiants invalides';

  @override
  String get fieldRequired => 'Requis';

  @override
  String get contactAdmin => 'Contacter l\'administrateur';

  @override
  String get floorPlan => 'Plan de salle';

  @override
  String get orders => 'Commandes';

  @override
  String get payments => 'Paiements';

  @override
  String get kitchen => 'Cuisine';

  @override
  String get dashboard => 'Tableau de bord';

  @override
  String get settings => 'Paramètres';

  @override
  String get myOrders => 'Mes commandes';

  @override
  String get all => 'Tout';

  @override
  String get available => 'Disponible';

  @override
  String get occupied => 'Occupé';

  @override
  String get dirty => 'Sale';

  @override
  String get reserved => 'Réservé';

  @override
  String get paying => 'En paiement';

  @override
  String get noTableSelected => 'Aucune table sélectionnée';

  @override
  String get chooseTable => 'Choisir une table';

  @override
  String get searchTables => 'Rechercher tables ou clients…';

  @override
  String get addTable => 'Ajouter table';

  @override
  String get tableNumber => 'N° de table';

  @override
  String get seats => 'places';

  @override
  String get table => 'Table';

  @override
  String get openTable => 'Ouvrir table';

  @override
  String get markOccupied => 'Marquer comme occupé';

  @override
  String get markDirty => 'Marquer comme sale';

  @override
  String get markAvailable => 'Marquer comme disponible';

  @override
  String get reserveTable => 'Réserver table';

  @override
  String get transferTable => 'Transférer table';

  @override
  String get splitTable => 'Diviser table';

  @override
  String get mergeTables => 'Fusionner tables';

  @override
  String get changeSeats => 'Changer places';

  @override
  String get assignServer => 'Assigner serveur';

  @override
  String get printBill => 'Imprimer l\'addition';

  @override
  String get closeTable => 'Fermer table';

  @override
  String get deleteTable => 'Supprimer table';

  @override
  String get qrCode => 'Code QR';

  @override
  String get copyUrl => 'Copier l\'URL';

  @override
  String get editTable => 'Modifier table';

  @override
  String get addNewTable => 'Ajouter nouvelle table';

  @override
  String get tableNumberHint => 'ex: T5';

  @override
  String get numberOfSeats => 'Nombre de places';

  @override
  String get cancel => 'Annuler';

  @override
  String get confirm => 'Confirmer';

  @override
  String get delete => 'Supprimer';

  @override
  String orderForTable(String tableNumber) {
    return 'Commande – Table $tableNumber';
  }

  @override
  String get menu => 'Menu';

  @override
  String get order => 'Commande';

  @override
  String get seat => 'Place';

  @override
  String get drinks => 'Boissons';

  @override
  String get specialInstructions => 'Instructions spéciales';

  @override
  String get addToOrder => 'Ajouter à la commande';

  @override
  String get noOrderYet => 'Aucune commande. Ajoutez des articles du menu.';

  @override
  String get clearOrder => 'Vider la commande';

  @override
  String get clearOrderConfirm => 'Vider toute la commande ?';

  @override
  String get splitAndPay => 'Partager & Payer';

  @override
  String get sendToKitchen => 'Envoyer en cuisine';

  @override
  String get fired => 'Lancé';

  @override
  String get sendToCashier => 'Envoyer à la caisse';

  @override
  String get pendingCustomerOrder =>
      'Commande client en attente – Vérifier et Confirmer';

  @override
  String get confirmOrder => 'Confirmer la commande';

  @override
  String get modifiers => 'Modificateurs';

  @override
  String get required => 'Requis';

  @override
  String get selectOption => 'Sélectionnez une option';

  @override
  String get splitCheck => 'Partager l\'addition';

  @override
  String get splitBySeat => 'Par place';

  @override
  String get customSplit => 'Partage personnalisé';

  @override
  String get equalSplit => 'Partage égal';

  @override
  String get numberOfGuests => 'Nombre de clients';

  @override
  String get createChecks => 'Créer les additions';

  @override
  String get check => 'Addition';

  @override
  String get subtotal => 'Sous-total';

  @override
  String get discount => 'Remise';

  @override
  String get tip => 'Pourboire';

  @override
  String get total => 'Total';

  @override
  String get pay => 'Payer';

  @override
  String confirmPayment(String amount) {
    return 'Confirmer le paiement de $amount ?';
  }

  @override
  String get paymentSuccessful => 'Paiement réussi';

  @override
  String get noChecksCreated =>
      'Aucune addition créée. Partagez d\'abord la commande.';

  @override
  String get paymentProcessedMainOnly =>
      'Le paiement ne peut être traité que sur le POS principal';

  @override
  String get dashboardTitle => 'Tableau de bord';

  @override
  String get overview => 'Vue d\'ensemble';

  @override
  String get todayRevenue => 'Chiffre d\'affaires';

  @override
  String get activeOrders => 'Commandes actives';

  @override
  String get occupancyRate => 'Taux d\'occupation';

  @override
  String get pendingPayments => 'Paiements en attente';

  @override
  String get quickActions => 'Actions rapides';

  @override
  String get newOrder => 'Nouvelle commande';

  @override
  String get manageTables => 'Gérer les tables';

  @override
  String get takePayment => 'Prendre paiement';

  @override
  String get reservations => 'Réservations';

  @override
  String get printReports => 'Imprimer rapports';

  @override
  String get liveFloorStatus => 'Statut de la salle';

  @override
  String get activeOrdersFeed => 'Commandes actives';

  @override
  String get noOrders => 'Aucune commande active';

  @override
  String get dining => 'En cours';

  @override
  String get ordering => 'Commande';

  @override
  String get seated => 'Installé';

  @override
  String minutesShort(String minutes) {
    return '${minutes}m';
  }

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get restaurantInfo => 'Infos restaurant';

  @override
  String get restaurantName => 'Nom du restaurant';

  @override
  String get currency => 'Devise';

  @override
  String get manageMenu => 'Gérer le menu';

  @override
  String get editFloorPlan => 'Modifier plan de salle';

  @override
  String get logout => 'Déconnexion';

  @override
  String get profile => 'Profil';

  @override
  String get userManagement => 'Gestion utilisateurs';

  @override
  String get manageUsers => 'Gérer les utilisateurs';

  @override
  String get addUser => 'Ajouter un utilisateur';

  @override
  String get editUser => 'Modifier l\'utilisateur';

  @override
  String get deleteUser => 'Supprimer l\'utilisateur';

  @override
  String get deleteUserConfirm =>
      'Êtes-vous sûr de vouloir supprimer cet utilisateur ?';

  @override
  String get username => 'Nom d\'utilisateur';

  @override
  String get password => 'Mot de passe';

  @override
  String get fullName => 'Nom complet';

  @override
  String get role => 'Rôle';

  @override
  String get adminRole => 'Administrateur';

  @override
  String get waiterRole => 'Serveur';

  @override
  String get chefRole => 'Cuisinier';

  @override
  String get isActive => 'Actif';

  @override
  String get userSaved => 'Utilisateur enregistré';

  @override
  String get userDeleted => 'Utilisateur supprimé';

  @override
  String get save => 'Enregistrer';

  @override
  String get menuManagement => 'Gestion du menu';

  @override
  String get addItem => 'Ajouter article';

  @override
  String get addMenuItem => 'Ajouter Menu Item';

  @override
  String get editMenuItem => 'Modifier Menu Item';

  @override
  String get quickAdd => 'Ajout rapide';

  @override
  String get generateMenuQR => 'Générer QR Menu';

  @override
  String get searchMenu => 'Rechercher dans le menu...';

  @override
  String get editItem => 'Modifier article';

  @override
  String get duplicateItem => 'Dupliquer l\'article';

  @override
  String get deleteItem => 'Supprimer l\'article';

  @override
  String get deleteItemConfirm => 'Supprimer cet article ?';

  @override
  String get toggleAvailability => 'Changer disponibilité';

  @override
  String get itemName => 'Nom de l\'article';

  @override
  String get dishName => 'Nom du plat';

  @override
  String get category => 'Catégorie';

  @override
  String get allCategories => 'Toutes catégories';

  @override
  String get itemUnavailable => 'Indisponible';

  @override
  String get newCategory => 'Nouvelle catégorie';

  @override
  String get price => 'Prix';

  @override
  String get description => 'Description';

  @override
  String get photo => 'Photo';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get chooseFromGallery => 'Choisir de la galerie';

  @override
  String get removePhoto => 'Supprimer la photo';

  @override
  String get dietaryTags => 'Régimes alimentaires';

  @override
  String get prepTime => 'Temps prép. (min)';

  @override
  String get prepTimeMinutes => 'Temps prép. (min)';

  @override
  String get spiceLevel => 'Niveau d\'épice';

  @override
  String get calories => 'Calories (kcal)';

  @override
  String get caloriesKcal => 'Calories (kcal)';

  @override
  String get availability => 'Disponible';

  @override
  String get manageModifiers => 'Gérer modificateurs';

  @override
  String get noMenuItems =>
      'Aucun article. Appuyez sur + pour ajouter votre premier plat.';

  @override
  String get menuQRTitle => 'Code QR du Menu';

  @override
  String get scanToView => 'Scannez pour voir notre menu';

  @override
  String get viewFullMenu => 'Voir le menu complet';

  @override
  String get showMenu => 'Afficher le menu';

  @override
  String get modifierGroups => 'Groupes de modificateurs';

  @override
  String get addModifierGroup => 'Ajouter groupe';

  @override
  String get groupName => 'Nom du groupe';

  @override
  String get isRequired => 'Requis';

  @override
  String get minSelection => 'Sél. Min';

  @override
  String get maxSelection => 'Sél. Max';

  @override
  String get options => 'Options';

  @override
  String get addOption => 'Ajouter option';

  @override
  String get optionName => 'Nom de l\'option';

  @override
  String get priceAdjustment => 'Ajustement prix';

  @override
  String get noModifiers => 'Aucun modificateur';

  @override
  String get kitchenDisplay => 'Écran cuisine';

  @override
  String get noFiredItems => 'Aucun article lancé';

  @override
  String get notifications => 'Notifications';

  @override
  String get pendingCustomerOrders => 'Commandes clients en attente';

  @override
  String get noNotifications => 'Aucune notification';

  @override
  String get reservationsTitle => 'Réservations';

  @override
  String get comingSoon => 'Bientôt disponible';

  @override
  String get floorEditor => 'Éditeur de plan';

  @override
  String get phoneEditorDisabled =>
      'Utilisez une tablette ou un ordinateur pour modifier le plan.';

  @override
  String get connectionTitle => 'Connexion';

  @override
  String get mainPos => 'POS Principal (Serveur)';

  @override
  String get commandePos => 'POS Commande (Client)';

  @override
  String get startServer => 'Démarrer Serveur';

  @override
  String serverRunning(String ip, String port) {
    return 'Serveur actif sur $ip:$port';
  }

  @override
  String get connect => 'Connecter';

  @override
  String get connecting => 'Connexion…';

  @override
  String get connectionFailed =>
      'Serveur injoignable. Vérifiez le réseau et l\'IP.';

  @override
  String get help => 'Aide';

  @override
  String get connectionHelp =>
      '1. Autorisez le port 8080 sur le POS principal.\n2. Connectez les appareils au même Wi-Fi.\n3. Utilisez l\'IP affichée sur le POS principal.';

  @override
  String get selectTableTitle => 'Sélectionner une table';

  @override
  String get demoMode => 'Mode Démo';

  @override
  String get orderReady => 'Commande prête';

  @override
  String itemReady(String item, String table) {
    return 'Plat prêt : $item (Table $table)';
  }

  @override
  String get markAsServed => 'Marquer comme Servi';

  @override
  String get waitingPreparation => 'En attente de préparation';

  @override
  String get markItemServed => 'Servi';

  @override
  String get markReady => 'Prêt';

  @override
  String get serve => 'Servi';

  @override
  String get chefAppBarTitle => 'Cuisine – Boitex';

  @override
  String get markItemReady => 'Prêt';

  @override
  String itemReadyNotification(Object item, Object table) {
    return '$item prêt (Table $table)';
  }

  @override
  String get waitingForService => 'En attente de service';

  @override
  String get noActiveTickets => 'Aucune commande en cours';

  @override
  String get yes => 'Oui';

  @override
  String get no => 'Non';

  @override
  String get ok => 'OK';

  @override
  String get error => 'Erreur';

  @override
  String get success => 'Succès';
}
