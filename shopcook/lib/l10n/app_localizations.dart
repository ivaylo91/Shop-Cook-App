import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bg.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
    Locale('bg'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'ShopCook'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Shop for the week, cook what you planned.'**
  String get appTagline;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get actionCreate;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get actionRemove;

  /// No description provided for @actionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get actionAdd;

  /// No description provided for @actionRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get actionRename;

  /// No description provided for @actionUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// No description provided for @actionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get actionConfirm;

  /// No description provided for @actionTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionTryAgain;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorGeneric;

  /// No description provided for @navLists.
  ///
  /// In en, this message translates to:
  /// **'Lists'**
  String get navLists;

  /// No description provided for @navPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get navPlan;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @listsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your lists'**
  String get listsLoadError;

  /// No description provided for @listsLoadErrorDetail.
  ///
  /// In en, this message translates to:
  /// **'Your lists are stored on this device, so this is usually temporary.'**
  String get listsLoadErrorDetail;

  /// No description provided for @listsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No shopping lists yet'**
  String get listsEmptyTitle;

  /// No description provided for @listsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'A list holds the meals you are cooking and everything you need to buy for them.'**
  String get listsEmptyMessage;

  /// No description provided for @listsEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Create a list'**
  String get listsEmptyAction;

  /// No description provided for @listsNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New shopping list'**
  String get listsNewTitle;

  /// No description provided for @listsNewHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Weekly groceries'**
  String get listsNewHint;

  /// No description provided for @listsRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename list'**
  String get listsRenameTitle;

  /// No description provided for @listsDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get listsDuplicate;

  /// No description provided for @listsDuplicateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Meals and items, all unticked'**
  String get listsDuplicateSubtitle;

  /// No description provided for @listsDuplicateTitle.
  ///
  /// In en, this message translates to:
  /// **'Duplicate list'**
  String get listsDuplicateTitle;

  /// No description provided for @listsCopyName.
  ///
  /// In en, this message translates to:
  /// **'{name} (copy)'**
  String listsCopyName(String name);

  /// No description provided for @listsDuplicated.
  ///
  /// In en, this message translates to:
  /// **'Made “{name}”'**
  String listsDuplicated(String name);

  /// No description provided for @listsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String listsDeleteTitle(String name);

  /// No description provided for @listsDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This also removes its meals, items and recipes. You can undo it straight afterwards.'**
  String get listsDeleteMessage;

  /// No description provided for @listsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted \"{name}\"'**
  String listsDeleted(String name);

  /// No description provided for @listCardEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty — open it to add meals and items.'**
  String get listCardEmpty;

  /// No description provided for @listCardAllPicked.
  ///
  /// In en, this message translates to:
  /// **'Everything picked up'**
  String get listCardAllPicked;

  /// No description provided for @listCardLeftToBuy.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 left to buy} other{{count} left to buy}}'**
  String listCardLeftToBuy(int count);

  /// No description provided for @listDetailShoppingMode.
  ///
  /// In en, this message translates to:
  /// **'Shopping mode'**
  String get listDetailShoppingMode;

  /// No description provided for @listDetailMealsError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the meals'**
  String get listDetailMealsError;

  /// No description provided for @listDetailOtherItems.
  ///
  /// In en, this message translates to:
  /// **'Other items'**
  String get listDetailOtherItems;

  /// No description provided for @listDetailItemsError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the items'**
  String get listDetailItemsError;

  /// No description provided for @listDetailUnassignedNote.
  ///
  /// In en, this message translates to:
  /// **'Anything you add without picking a meal lands here — the milk and the washing-up liquid.'**
  String get listDetailUnassignedNote;

  /// No description provided for @listDetailComposerHint.
  ///
  /// In en, this message translates to:
  /// **'Add an item — try \"2 kg potatoes\"'**
  String get listDetailComposerHint;

  /// No description provided for @mealNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New meal'**
  String get mealNewTitle;

  /// No description provided for @mealNewHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Spaghetti Bolognese'**
  String get mealNewHint;

  /// No description provided for @mealRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename meal'**
  String get mealRenameTitle;

  /// No description provided for @mealDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete meal'**
  String get mealDelete;

  /// No description provided for @mealDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted \"{name}\"'**
  String mealDeleted(String name);

  /// No description provided for @mealActions.
  ///
  /// In en, this message translates to:
  /// **'Meal actions'**
  String get mealActions;

  /// No description provided for @mealMarkCooked.
  ///
  /// In en, this message translates to:
  /// **'Mark as cooked'**
  String get mealMarkCooked;

  /// No description provided for @mealUnmarkCooked.
  ///
  /// In en, this message translates to:
  /// **'Not cooked yet'**
  String get mealUnmarkCooked;

  /// No description provided for @mealCooked.
  ///
  /// In en, this message translates to:
  /// **'{name} is cooked. Enjoy!'**
  String mealCooked(String name);

  /// No description provided for @planRecentlyCooked.
  ///
  /// In en, this message translates to:
  /// **'Recently cooked'**
  String get planRecentlyCooked;

  /// No description provided for @planCookedOn.
  ///
  /// In en, this message translates to:
  /// **'Cooked {date}'**
  String planCookedOn(String date);

  /// No description provided for @mealCardNoIngredients.
  ///
  /// In en, this message translates to:
  /// **'No ingredients yet — open it to add some or find a recipe.'**
  String get mealCardNoIngredients;

  /// No description provided for @itemActions.
  ///
  /// In en, this message translates to:
  /// **'Item actions'**
  String get itemActions;

  /// No description provided for @itemEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get itemEdit;

  /// No description provided for @itemEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get itemEditTitle;

  /// No description provided for @itemEditHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 2 kg potatoes'**
  String get itemEditHint;

  /// No description provided for @listClearTicked.
  ///
  /// In en, this message translates to:
  /// **'Clear ticked'**
  String get listClearTicked;

  /// No description provided for @listClearedTicked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Cleared 1 ticked item} other{Cleared {count} ticked items}}'**
  String listClearedTicked(int count);

  /// No description provided for @itemFindRecipes.
  ///
  /// In en, this message translates to:
  /// **'Find recipes'**
  String get itemFindRecipes;

  /// No description provided for @itemFindRecipesFromList.
  ///
  /// In en, this message translates to:
  /// **'What can I cook with this?'**
  String get itemFindRecipesFromList;

  /// No description provided for @itemFindRecipesFromMeal.
  ///
  /// In en, this message translates to:
  /// **'What else can I cook with this?'**
  String get itemFindRecipesFromMeal;

  /// No description provided for @itemMoveToMeal.
  ///
  /// In en, this message translates to:
  /// **'Move to a meal'**
  String get itemMoveToMeal;

  /// No description provided for @itemRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed {name}'**
  String itemRemoved(String name);

  /// No description provided for @itemMoveNeedsMeal.
  ///
  /// In en, this message translates to:
  /// **'Create a meal first, then move items into it.'**
  String get itemMoveNeedsMeal;

  /// No description provided for @itemMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Move \"{name}\" to'**
  String itemMoveTitle(String name);

  /// No description provided for @mealPlanDay.
  ///
  /// In en, this message translates to:
  /// **'Plan a day for this meal'**
  String get mealPlanDay;

  /// No description provided for @mealPlannedFor.
  ///
  /// In en, this message translates to:
  /// **'Planned for {date}'**
  String mealPlannedFor(String date);

  /// No description provided for @mealFindRecipe.
  ///
  /// In en, this message translates to:
  /// **'Find a recipe'**
  String get mealFindRecipe;

  /// No description provided for @mealIngredients.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get mealIngredients;

  /// No description provided for @mealIngredientsError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the ingredients'**
  String get mealIngredientsError;

  /// No description provided for @mealIngredientsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No ingredients yet. Add them by hand, or find a recipe and import its list in one go.'**
  String get mealIngredientsEmpty;

  /// No description provided for @mealComposerHint.
  ///
  /// In en, this message translates to:
  /// **'Add an ingredient'**
  String get mealComposerHint;

  /// No description provided for @mealRecipe.
  ///
  /// In en, this message translates to:
  /// **'Recipe'**
  String get mealRecipe;

  /// No description provided for @mealRecipeError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the recipe'**
  String get mealRecipeError;

  /// No description provided for @mealRecipeEmpty.
  ///
  /// In en, this message translates to:
  /// **'No recipe attached yet. Find one and its ingredients can be imported straight onto this meal.'**
  String get mealRecipeEmpty;

  /// No description provided for @mealMoveDay.
  ///
  /// In en, this message translates to:
  /// **'Move to another day'**
  String get mealMoveDay;

  /// No description provided for @mealGiveDay.
  ///
  /// In en, this message translates to:
  /// **'Give it a day'**
  String get mealGiveDay;

  /// No description provided for @mealClearDay.
  ///
  /// In en, this message translates to:
  /// **'Take off the plan'**
  String get mealClearDay;

  /// No description provided for @mealCookOn.
  ///
  /// In en, this message translates to:
  /// **'Cook {name} on'**
  String mealCookOn(String name);

  /// No description provided for @recipeSourceVideo.
  ///
  /// In en, this message translates to:
  /// **'YouTube'**
  String get recipeSourceVideo;

  /// No description provided for @recipeSourceWeb.
  ///
  /// In en, this message translates to:
  /// **'Web recipe'**
  String get recipeSourceWeb;

  /// No description provided for @recipeImport.
  ///
  /// In en, this message translates to:
  /// **'Import ingredients'**
  String get recipeImport;

  /// No description provided for @recipeRemoveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove recipe'**
  String get recipeRemoveTooltip;

  /// No description provided for @recipeRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this recipe?'**
  String get recipeRemoveTitle;

  /// No description provided for @recipeRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'Ingredients already imported stay on the list.'**
  String get recipeRemoveMessage;

  /// No description provided for @planError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your plan'**
  String get planError;

  /// No description provided for @planEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned yet'**
  String get planEmptyTitle;

  /// No description provided for @planEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Create a meal inside a shopping list, then give it a day here. Its ingredients come along with it.'**
  String get planEmptyMessage;

  /// No description provided for @planEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Go to your lists'**
  String get planEmptyAction;

  /// No description provided for @planUnplanned.
  ///
  /// In en, this message translates to:
  /// **'Not yet planned'**
  String get planUnplanned;

  /// No description provided for @planToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get planToday;

  /// No description provided for @planAddForDay.
  ///
  /// In en, this message translates to:
  /// **'Plan a meal for this day'**
  String get planAddForDay;

  /// No description provided for @planNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned'**
  String get planNothing;

  /// No description provided for @planCookOnDay.
  ///
  /// In en, this message translates to:
  /// **'Cook on {date}'**
  String planCookOnDay(String date);

  /// No description provided for @planPickMeal.
  ///
  /// In en, this message translates to:
  /// **'Pick a meal that has no day yet.'**
  String get planPickMeal;

  /// No description provided for @planNoIngredients.
  ///
  /// In en, this message translates to:
  /// **'No ingredients yet'**
  String get planNoIngredients;

  /// No description provided for @planBought.
  ///
  /// In en, this message translates to:
  /// **'{checked} of {total} bought'**
  String planBought(int checked, int total);

  /// No description provided for @shopComposerHint.
  ///
  /// In en, this message translates to:
  /// **'Remembered something?'**
  String get shopComposerHint;

  /// No description provided for @shopListError.
  ///
  /// In en, this message translates to:
  /// **'Could not load this list'**
  String get shopListError;

  /// No description provided for @shopListErrorDetail.
  ///
  /// In en, this message translates to:
  /// **'The list is stored on this device, so this is usually temporary. Try again.'**
  String get shopListErrorDetail;

  /// No description provided for @shopEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to buy yet'**
  String get shopEmptyTitle;

  /// No description provided for @shopEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add ingredients to your meals and they will show up here, grouped by aisle so you can shop straight down the list.'**
  String get shopEmptyMessage;

  /// No description provided for @shopEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Add ingredients'**
  String get shopEmptyAction;

  /// No description provided for @shopInBasket.
  ///
  /// In en, this message translates to:
  /// **'In the basket'**
  String get shopInBasket;

  /// No description provided for @shopNoneYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing in the basket yet'**
  String get shopNoneYet;

  /// No description provided for @shopAllAccountedFor.
  ///
  /// In en, this message translates to:
  /// **'Every item accounted for'**
  String get shopAllAccountedFor;

  /// No description provided for @shopStillToFind.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One to go — almost there} other{{count} still to find}}'**
  String shopStillToFind(int count);

  /// No description provided for @shopPickedOf.
  ///
  /// In en, this message translates to:
  /// **'of {total} picked up'**
  String shopPickedOf(int total);

  /// No description provided for @shopDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Shopping done'**
  String get shopDoneTitle;

  /// No description provided for @shopDoneMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The one thing on your list is in the basket.} other{All {count} items are in the basket. Time to cook.}}'**
  String shopDoneMessage(int count);

  /// No description provided for @progressPickedUp.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} in the basket'**
  String progressPickedUp(int done, int total);

  /// No description provided for @composerAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get composerAdd;

  /// No description provided for @composerMergedAmount.
  ///
  /// In en, this message translates to:
  /// **'{name} is now {amount}'**
  String composerMergedAmount(String name, String amount);

  /// No description provided for @composerMergedPlain.
  ///
  /// In en, this message translates to:
  /// **'Already on the list — {name}'**
  String composerMergedPlain(String name);

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPassword;

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @authEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get authEnterEmail;

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'That does not look like an email'**
  String get authInvalidEmail;

  /// No description provided for @authEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get authEnterPassword;

  /// No description provided for @authChoosePassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a password'**
  String get authChoosePassword;

  /// No description provided for @authPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least {count} characters'**
  String authPasswordTooShort(int count);

  /// No description provided for @authPasswordsDiffer.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get authPasswordsDiffer;

  /// No description provided for @authNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check your connection.'**
  String get authNetworkError;

  /// No description provided for @authCheckInbox.
  ///
  /// In en, this message translates to:
  /// **'Account created. Check your inbox to confirm your email, then sign in.'**
  String get authCheckInbox;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to get to your shopping lists.'**
  String get loginSubtitle;

  /// No description provided for @loginSubmit.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginSubmit;

  /// No description provided for @loginNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No account yet?'**
  String get loginNoAccount;

  /// No description provided for @loginCreateOne.
  ///
  /// In en, this message translates to:
  /// **'Create one'**
  String get loginCreateOne;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'So your lists are tied to you, not just this phone.'**
  String get registerSubtitle;

  /// No description provided for @registerSubmit.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerSubmit;

  /// No description provided for @registerHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have one?'**
  String get registerHaveAccount;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Match phone'**
  String get themeSystem;

  /// No description provided for @themeSystemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Follows your phone'**
  String get themeSystemSubtitle;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Match phone'**
  String get languageSystem;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @settingsSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get settingsSignedIn;

  /// No description provided for @settingsDeviceOnly.
  ///
  /// In en, this message translates to:
  /// **'Your lists are stored on this phone. A list you share is also kept on the ShopCook server so the people you share it with can see it; nothing else is.'**
  String get settingsDeviceOnly;

  /// No description provided for @settingsSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get settingsSignOut;

  /// No description provided for @settingsSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get settingsSignOutTitle;

  /// No description provided for @settingsSignOutMessage.
  ///
  /// In en, this message translates to:
  /// **'You will need to sign in again to get back in.'**
  String get settingsSignOutMessage;

  /// No description provided for @settingsSignOutMessageEmail.
  ///
  /// In en, this message translates to:
  /// **'You are signed in as {email}. You will need to sign in again to get back in.'**
  String settingsSignOutMessageEmail(String email);

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @categoryProduce.
  ///
  /// In en, this message translates to:
  /// **'Produce'**
  String get categoryProduce;

  /// No description provided for @categoryBakery.
  ///
  /// In en, this message translates to:
  /// **'Bakery'**
  String get categoryBakery;

  /// No description provided for @categoryMeatAndFish.
  ///
  /// In en, this message translates to:
  /// **'Meat & fish'**
  String get categoryMeatAndFish;

  /// No description provided for @categoryDairyAndEggs.
  ///
  /// In en, this message translates to:
  /// **'Dairy & eggs'**
  String get categoryDairyAndEggs;

  /// No description provided for @categoryFrozen.
  ///
  /// In en, this message translates to:
  /// **'Frozen'**
  String get categoryFrozen;

  /// No description provided for @categoryPantry.
  ///
  /// In en, this message translates to:
  /// **'Pantry'**
  String get categoryPantry;

  /// No description provided for @categoryDrinks.
  ///
  /// In en, this message translates to:
  /// **'Drinks'**
  String get categoryDrinks;

  /// No description provided for @categoryHousehold.
  ///
  /// In en, this message translates to:
  /// **'Household'**
  String get categoryHousehold;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// No description provided for @recipeSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Find a recipe'**
  String get recipeSearchTitle;

  /// No description provided for @recipeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search YouTube & the web'**
  String get recipeSearchHint;

  /// No description provided for @recipeAttachManual.
  ///
  /// In en, this message translates to:
  /// **'Attach a link manually'**
  String get recipeAttachManual;

  /// No description provided for @recipeAttachTitle.
  ///
  /// In en, this message translates to:
  /// **'Attach a link'**
  String get recipeAttachTitle;

  /// No description provided for @recipeAttachTitleField.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get recipeAttachTitleField;

  /// No description provided for @recipeAttachUrlField.
  ///
  /// In en, this message translates to:
  /// **'YouTube or recipe URL'**
  String get recipeAttachUrlField;

  /// No description provided for @recipeAttachSubmit.
  ///
  /// In en, this message translates to:
  /// **'Attach'**
  String get recipeAttachSubmit;

  /// No description provided for @recipeNoResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No live results'**
  String get recipeNoResultsTitle;

  /// No description provided for @recipeNoResultsMessage.
  ///
  /// In en, this message translates to:
  /// **'This usually means the search API keys have not been set on the backend yet. You can still paste a link yourself.'**
  String get recipeNoResultsMessage;

  /// No description provided for @recipeNoResultsAction.
  ///
  /// In en, this message translates to:
  /// **'Attach a link instead'**
  String get recipeNoResultsAction;

  /// No description provided for @recipeViewOpenExternally.
  ///
  /// In en, this message translates to:
  /// **'Open externally'**
  String get recipeViewOpenExternally;

  /// No description provided for @recipeViewBadLink.
  ///
  /// In en, this message translates to:
  /// **'Could not parse this YouTube link. Use \"Open externally\".'**
  String get recipeViewBadLink;

  /// No description provided for @cookWith.
  ///
  /// In en, this message translates to:
  /// **'Cook with {name}'**
  String cookWith(String name);

  /// No description provided for @cookFromYouTube.
  ///
  /// In en, this message translates to:
  /// **'From YouTube'**
  String get cookFromYouTube;

  /// No description provided for @cookOpenYouTube.
  ///
  /// In en, this message translates to:
  /// **'Open in YouTube'**
  String get cookOpenYouTube;

  /// No description provided for @cookOpenYouTubeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Searches YouTube for \"{query} recipe\" — the full result list, not just the ten above.'**
  String cookOpenYouTubeSubtitle(String query);

  /// No description provided for @cookSearchQuery.
  ///
  /// In en, this message translates to:
  /// **'{name} recipe'**
  String cookSearchQuery(String name);

  /// No description provided for @cookNoResults.
  ///
  /// In en, this message translates to:
  /// **'No in-app results yet. These appear once a YouTube API key is set on the backend — until then, use the buttons above.'**
  String get cookNoResults;

  /// No description provided for @cookSearchAgain.
  ///
  /// In en, this message translates to:
  /// **'Search again'**
  String get cookSearchAgain;

  /// No description provided for @cookAttachToMeal.
  ///
  /// In en, this message translates to:
  /// **'Attach to meal'**
  String get cookAttachToMeal;

  /// No description provided for @cookAttachToNamed.
  ///
  /// In en, this message translates to:
  /// **'Attach to {name}'**
  String cookAttachToNamed(String name);

  /// No description provided for @cookAttached.
  ///
  /// In en, this message translates to:
  /// **'Attached to {name}.'**
  String cookAttached(String name);

  /// No description provided for @cookAttachedFallback.
  ///
  /// In en, this message translates to:
  /// **'the meal'**
  String get cookAttachedFallback;

  /// No description provided for @cookOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open that link.'**
  String get cookOpenFailed;

  /// No description provided for @itemSetPrice.
  ///
  /// In en, this message translates to:
  /// **'Set price'**
  String get itemSetPrice;

  /// No description provided for @itemClearPrice.
  ///
  /// In en, this message translates to:
  /// **'Clear price'**
  String get itemClearPrice;

  /// No description provided for @itemPriceTitle.
  ///
  /// In en, this message translates to:
  /// **'Price of {name}'**
  String itemPriceTitle(String name);

  /// No description provided for @itemPriceHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 2.40'**
  String get itemPriceHint;

  /// No description provided for @priceSoFar.
  ///
  /// In en, this message translates to:
  /// **'{total} so far'**
  String priceSoFar(String total);

  /// No description provided for @priceInBasket.
  ///
  /// In en, this message translates to:
  /// **'{total} in the basket'**
  String priceInBasket(String total);

  /// No description provided for @priceUnpriced.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item has no price} other{{count} items have no price}}'**
  String priceUnpriced(int count);

  /// No description provided for @itemMoveToAisle.
  ///
  /// In en, this message translates to:
  /// **'Move to another aisle'**
  String get itemMoveToAisle;

  /// No description provided for @itemAisleAuto.
  ///
  /// In en, this message translates to:
  /// **'Sort it automatically'**
  String get itemAisleAuto;

  /// No description provided for @itemAisleAutoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Guess the aisle from the name'**
  String get itemAisleAutoSubtitle;

  /// No description provided for @itemAisleTitle.
  ///
  /// In en, this message translates to:
  /// **'Aisle for {name}'**
  String itemAisleTitle(String name);

  /// No description provided for @settingsAisleOrder.
  ///
  /// In en, this message translates to:
  /// **'Aisle order'**
  String get settingsAisleOrder;

  /// No description provided for @settingsAisleOrderNote.
  ///
  /// In en, this message translates to:
  /// **'Drag to match the shop you actually walk. Shopping mode follows this order.'**
  String get settingsAisleOrderNote;

  /// No description provided for @settingsAisleOrderReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get settingsAisleOrderReset;

  /// No description provided for @shareList.
  ///
  /// In en, this message translates to:
  /// **'Share list'**
  String get shareList;

  /// No description provided for @shareAsText.
  ///
  /// In en, this message translates to:
  /// **'Send as text'**
  String get shareAsText;

  /// No description provided for @shareAsTextSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A copy for any messaging app'**
  String get shareAsTextSubtitle;

  /// No description provided for @shareWithSomeone.
  ///
  /// In en, this message translates to:
  /// **'Share with someone'**
  String get shareWithSomeone;

  /// No description provided for @shareWithSomeoneSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You both see and change the same list'**
  String get shareWithSomeoneSubtitle;

  /// No description provided for @shareInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite someone'**
  String get shareInvite;

  /// No description provided for @shareInviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite to “{name}”'**
  String shareInviteTitle(String name);

  /// No description provided for @shareInviteMessage.
  ///
  /// In en, this message translates to:
  /// **'Send them this code. In ShopCook they tap Join on the Lists screen and enter it. It works for 7 days.'**
  String get shareInviteMessage;

  /// No description provided for @shareInviteSend.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get shareInviteSend;

  /// No description provided for @shareInviteText.
  ///
  /// In en, this message translates to:
  /// **'Join my ShopCook list “{name}”: {link}\n\nOr open ShopCook, tap Join on the Lists screen and enter {code}. The invite works for 7 days.'**
  String shareInviteText(String name, String link, String code);

  /// No description provided for @shareStop.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing'**
  String get shareStop;

  /// No description provided for @shareStopMessage.
  ///
  /// In en, this message translates to:
  /// **'Everyone keeps their own copy, but changes will no longer reach each other.'**
  String get shareStopMessage;

  /// No description provided for @shareLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave list'**
  String get shareLeave;

  /// No description provided for @shareLeaveMessage.
  ///
  /// In en, this message translates to:
  /// **'You keep a copy on this phone, but will no longer see the others’ changes.'**
  String get shareLeaveMessage;

  /// No description provided for @shareStopped.
  ///
  /// In en, this message translates to:
  /// **'No longer shared'**
  String get shareStopped;

  /// No description provided for @shareOffline.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t reach the ShopCook server. Check your connection and try again.'**
  String get shareOffline;

  /// No description provided for @joinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join a shared list'**
  String get joinTitle;

  /// No description provided for @joinHint.
  ///
  /// In en, this message translates to:
  /// **'The 8-character code'**
  String get joinHint;

  /// No description provided for @joinAction.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get joinAction;

  /// No description provided for @joinBadCode.
  ///
  /// In en, this message translates to:
  /// **'That code didn’t work. It may have expired — ask for a new one.'**
  String get joinBadCode;

  /// No description provided for @introShopTitle.
  ///
  /// In en, this message translates to:
  /// **'Walk the shop once'**
  String get introShopTitle;

  /// No description provided for @introShopBody.
  ///
  /// In en, this message translates to:
  /// **'Add items the way you say them — “2 kg potatoes”. In the shop your list is sorted by aisle, so nothing sends you back.'**
  String get introShopBody;

  /// No description provided for @introCookTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan meals, then cook them'**
  String get introCookTitle;

  /// No description provided for @introCookBody.
  ///
  /// In en, this message translates to:
  /// **'Put a meal on a list, save its recipe from any site, and cook from it step by step, with timers.'**
  String get introCookBody;

  /// No description provided for @introShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share a list'**
  String get introShareTitle;

  /// No description provided for @introShareBody.
  ///
  /// In en, this message translates to:
  /// **'Send a code or a link. You both see and tick the same list, live.'**
  String get introShareBody;

  /// No description provided for @introSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get introSkip;

  /// No description provided for @introNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get introNext;

  /// No description provided for @introStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get introStart;

  /// No description provided for @settingsShowIntro.
  ///
  /// In en, this message translates to:
  /// **'Show the tour again'**
  String get settingsShowIntro;

  /// No description provided for @spendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get spendingTitle;

  /// No description provided for @spendingThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get spendingThisMonth;

  /// No description provided for @spendingLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month: {amount}'**
  String spendingLastMonth(String amount);

  /// No description provided for @spendingByList.
  ///
  /// In en, this message translates to:
  /// **'By list'**
  String get spendingByList;

  /// No description provided for @spendingTopItems.
  ///
  /// In en, this message translates to:
  /// **'Most spent on'**
  String get spendingTopItems;

  /// No description provided for @spendingTimes.
  ///
  /// In en, this message translates to:
  /// **'{count} times'**
  String spendingTimes(int count);

  /// No description provided for @spendingUnpriced.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item bought this month has no price, so it isn’t counted.} other{{count} items bought this month have no price, so they aren’t counted.}} Add a price from an item’s menu.'**
  String spendingUnpriced(int count);

  /// No description provided for @spendingEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to add up yet'**
  String get spendingEmptyTitle;

  /// No description provided for @spendingEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Give items a price from their menu and tick them as you buy them. What you spend shows up here, month by month.'**
  String get spendingEmptyMessage;

  /// No description provided for @planShopWeek.
  ///
  /// In en, this message translates to:
  /// **'Shop for the week'**
  String get planShopWeek;

  /// No description provided for @planShopWeekShort.
  ///
  /// In en, this message translates to:
  /// **'Shop week'**
  String get planShopWeekShort;

  /// No description provided for @planShopWeekPick.
  ///
  /// In en, this message translates to:
  /// **'Which list should it all go on?'**
  String get planShopWeekPick;

  /// No description provided for @planShopWeekNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing is planned for the next 7 days.'**
  String get planShopWeekNothing;

  /// No description provided for @planShopWeekAllThere.
  ///
  /// In en, this message translates to:
  /// **'Everything this week’s meals need is already on {list}.'**
  String planShopWeekAllThere(String list);

  /// No description provided for @planShopWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'This week’s meals need'**
  String get planShopWeekTitle;

  /// No description provided for @planShopWeekFromRecipe.
  ///
  /// In en, this message translates to:
  /// **'from the recipe'**
  String get planShopWeekFromRecipe;

  /// No description provided for @planShopWeekAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added 1 item} other{Added {count} items}} to {list}'**
  String planShopWeekAdded(int count, String list);

  /// No description provided for @pantryTitle.
  ///
  /// In en, this message translates to:
  /// **'At home'**
  String get pantryTitle;

  /// No description provided for @pantryNote.
  ///
  /// In en, this message translates to:
  /// **'Left off recipe imports and the week’s shop'**
  String get pantryNote;

  /// No description provided for @pantryCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing yet} =1{1 thing at home} other{{count} things at home}}'**
  String pantryCount(int count);

  /// No description provided for @pantryAddHint.
  ///
  /// In en, this message translates to:
  /// **'Something you have — e.g. olive oil'**
  String get pantryAddHint;

  /// No description provided for @pantryEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add what you keep in the cupboard. Recipe imports and the week’s shop leave these off, so you don’t buy them twice.'**
  String get pantryEmptyMessage;

  /// No description provided for @itemAtHome.
  ///
  /// In en, this message translates to:
  /// **'I have this at home'**
  String get itemAtHome;

  /// No description provided for @itemAtHomeDone.
  ///
  /// In en, this message translates to:
  /// **'{name} is at home — recipe imports will leave it off'**
  String itemAtHomeDone(String name);

  /// No description provided for @settingsYourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get settingsYourName;

  /// No description provided for @settingsYourNameSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shown to people you share lists with'**
  String get settingsYourNameSubtitle;

  /// No description provided for @settingsYourNameNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get settingsYourNameNotSet;

  /// No description provided for @nameAskTitle.
  ///
  /// In en, this message translates to:
  /// **'What should others see you as?'**
  String get nameAskTitle;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Anna'**
  String get nameHint;

  /// No description provided for @changedBy.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String changedBy(String name);

  /// No description provided for @someone.
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get someone;

  /// No description provided for @syncNews.
  ///
  /// In en, this message translates to:
  /// **'{who} changed {count, plural, =1{1 item} other{{count} items}} in {list}'**
  String syncNews(String who, int count, String list);

  /// No description provided for @joinConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Join the shared list with code {code}? You’ll both see and change the same list.'**
  String joinConfirmMessage(String code);

  /// No description provided for @joined.
  ///
  /// In en, this message translates to:
  /// **'Joined “{name}”'**
  String joined(String name);

  /// No description provided for @listShared.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get listShared;

  /// No description provided for @listsDeleteSharedMessage.
  ///
  /// In en, this message translates to:
  /// **'This list is shared. Deleting it here also takes it out of sharing; the others keep their own copy.'**
  String get listsDeleteSharedMessage;

  /// No description provided for @shareListSubject.
  ///
  /// In en, this message translates to:
  /// **'Shopping list: {name}'**
  String shareListSubject(String name);

  /// No description provided for @shareNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to share yet.'**
  String get shareNothing;

  /// No description provided for @staplesTitle.
  ///
  /// In en, this message translates to:
  /// **'Staples'**
  String get staplesTitle;

  /// No description provided for @itemMarkStaple.
  ///
  /// In en, this message translates to:
  /// **'Mark as a staple'**
  String get itemMarkStaple;

  /// No description provided for @itemUnmarkStaple.
  ///
  /// In en, this message translates to:
  /// **'Not a staple'**
  String get itemUnmarkStaple;

  /// No description provided for @staplesRestock.
  ///
  /// In en, this message translates to:
  /// **'Restock staples'**
  String get staplesRestock;

  /// No description provided for @staplesNone.
  ///
  /// In en, this message translates to:
  /// **'No staples yet. Mark something you buy every week and it will be offered here.'**
  String get staplesNone;

  /// No description provided for @staplesAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added 1 staple} other{Added {count} staples}}'**
  String staplesAdded(int count);

  /// No description provided for @staplesAllPresent.
  ///
  /// In en, this message translates to:
  /// **'Every staple is already on the list.'**
  String get staplesAllPresent;

  /// No description provided for @navRecipes.
  ///
  /// In en, this message translates to:
  /// **'Recipes'**
  String get navRecipes;

  /// No description provided for @libraryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No saved recipes yet'**
  String get libraryEmptyTitle;

  /// No description provided for @libraryEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Recipes you put on a meal or save from a search collect here — and stay here when the meal is done.'**
  String get libraryEmptyMessage;

  /// No description provided for @libraryUsedIn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Not on any meal} =1{On 1 meal} other{On {count} meals}}'**
  String libraryUsedIn(int count);

  /// No description provided for @libraryAddToMeal.
  ///
  /// In en, this message translates to:
  /// **'Add to a meal'**
  String get libraryAddToMeal;

  /// No description provided for @libraryPickMeal.
  ///
  /// In en, this message translates to:
  /// **'Which meal?'**
  String get libraryPickMeal;

  /// No description provided for @libraryNoMeals.
  ///
  /// In en, this message translates to:
  /// **'Create a meal in one of your lists first.'**
  String get libraryNoMeals;

  /// No description provided for @libraryAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to {meal}'**
  String libraryAdded(String meal);

  /// No description provided for @libraryDeleteForGood.
  ///
  /// In en, this message translates to:
  /// **'Delete for good'**
  String get libraryDeleteForGood;

  /// No description provided for @libraryDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this recipe for good?'**
  String get libraryDeleteTitle;

  /// No description provided for @libraryDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'It is also taken off every meal that uses it. Ingredients already imported stay on your lists.'**
  String get libraryDeleteMessage;

  /// No description provided for @libraryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Recipe deleted'**
  String get libraryDeleted;

  /// No description provided for @librarySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or ingredient'**
  String get librarySearchHint;

  /// No description provided for @libraryNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No recipe matches “{query}”.'**
  String libraryNoMatch(String query);

  /// No description provided for @libraryAddLink.
  ///
  /// In en, this message translates to:
  /// **'Save a link'**
  String get libraryAddLink;

  /// No description provided for @libraryLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Title (optional)'**
  String get libraryLinkTitle;

  /// No description provided for @libraryLinkUrl.
  ///
  /// In en, this message translates to:
  /// **'Recipe or YouTube link'**
  String get libraryLinkUrl;

  /// No description provided for @libraryLinkInvalid.
  ///
  /// In en, this message translates to:
  /// **'That does not look like a web link.'**
  String get libraryLinkInvalid;

  /// No description provided for @librarySave.
  ///
  /// In en, this message translates to:
  /// **'Save to recipes'**
  String get librarySave;

  /// No description provided for @librarySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to your recipes'**
  String get librarySaved;

  /// No description provided for @mealFromLibrary.
  ///
  /// In en, this message translates to:
  /// **'From your recipes'**
  String get mealFromLibrary;

  /// No description provided for @mealFromLibraryNone.
  ///
  /// In en, this message translates to:
  /// **'No saved recipes to add — every one is already on this meal, or there are none yet.'**
  String get mealFromLibraryNone;

  /// No description provided for @recipeDetachTitle.
  ///
  /// In en, this message translates to:
  /// **'Take this recipe off the meal?'**
  String get recipeDetachTitle;

  /// No description provided for @recipeDetachMessage.
  ///
  /// In en, this message translates to:
  /// **'It stays in your recipes, and ingredients already imported stay on the list.'**
  String get recipeDetachMessage;

  /// No description provided for @recipeDetached.
  ///
  /// In en, this message translates to:
  /// **'Taken off this meal'**
  String get recipeDetached;

  /// No description provided for @importReading.
  ///
  /// In en, this message translates to:
  /// **'Reading the recipe…'**
  String get importReading;

  /// No description provided for @importNoneFound.
  ///
  /// In en, this message translates to:
  /// **'No ingredients found.'**
  String get importNoneFound;

  /// No description provided for @importPageUnreadable.
  ///
  /// In en, this message translates to:
  /// **'That page could not be read.'**
  String get importPageUnreadable;

  /// No description provided for @importUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the importer. Check your connection.'**
  String get importUnreachable;

  /// No description provided for @importAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added 1 ingredient.} other{Added {count} ingredients.}}'**
  String importAdded(int count);

  /// No description provided for @importTitleDefault.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get importTitleDefault;

  /// No description provided for @importPick.
  ///
  /// In en, this message translates to:
  /// **'Pick what to add to this meal.'**
  String get importPick;

  /// No description provided for @importSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get importSelectAll;

  /// No description provided for @importClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get importClearAll;

  /// No description provided for @importAddCount.
  ///
  /// In en, this message translates to:
  /// **'Add {count}'**
  String importAddCount(int count);

  /// No description provided for @cookModeStart.
  ///
  /// In en, this message translates to:
  /// **'Cook'**
  String get cookModeStart;

  /// No description provided for @cookModeIngredients.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get cookModeIngredients;

  /// No description provided for @cookModeStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String cookModeStepOf(int current, int total);

  /// No description provided for @cookModeGetReady.
  ///
  /// In en, this message translates to:
  /// **'Get everything ready'**
  String get cookModeGetReady;

  /// No description provided for @cookModeServings.
  ///
  /// In en, this message translates to:
  /// **'Serves {servings}'**
  String cookModeServings(String servings);

  /// No description provided for @cookModeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String cookModeMinutes(int minutes);

  /// No description provided for @cookModeNext.
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get cookModeNext;

  /// No description provided for @cookModeBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get cookModeBack;

  /// No description provided for @cookModeStartCooking.
  ///
  /// In en, this message translates to:
  /// **'Start cooking'**
  String get cookModeStartCooking;

  /// No description provided for @cookModeDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get cookModeDone;

  /// No description provided for @cookModeTimerStart.
  ///
  /// In en, this message translates to:
  /// **'{label} timer'**
  String cookModeTimerStart(String label);

  /// No description provided for @cookModeTimerUp.
  ///
  /// In en, this message translates to:
  /// **'Time\'s up · {label}'**
  String cookModeTimerUp(String label);

  /// No description provided for @cookModeTimerStop.
  ///
  /// In en, this message translates to:
  /// **'Stop timer'**
  String get cookModeTimerStop;

  /// No description provided for @cookModeNoSteps.
  ///
  /// In en, this message translates to:
  /// **'This page doesn\'t list its method in a form the app can read. The ingredients are here; open the page for the steps.'**
  String get cookModeNoSteps;

  /// No description provided for @cookModeUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read this recipe'**
  String get cookModeUnavailableTitle;

  /// No description provided for @cookModeUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Cooking mode needs the page\'s recipe data, and this page didn\'t provide it. You can still open the page itself.'**
  String get cookModeUnavailableMessage;

  /// No description provided for @cookModeOpenPage.
  ///
  /// In en, this message translates to:
  /// **'Open the page'**
  String get cookModeOpenPage;

  /// No description provided for @cookModeOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get cookModeOfflineTitle;

  /// No description provided for @cookModeOfflineMessage.
  ///
  /// In en, this message translates to:
  /// **'This recipe hasn\'t been opened on this phone yet, so it needs the internet once. After that it works offline.'**
  String get cookModeOfflineMessage;

  /// No description provided for @shareAddItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add 1 item to…} other{Add {count} items to…}}'**
  String shareAddItemsTitle(int count);

  /// No description provided for @shareItemsAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added 1 item to {list}} other{Added {count} items to {list}}}'**
  String shareItemsAdded(int count, String list);

  /// No description provided for @shareOpenList.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get shareOpenList;

  /// No description provided for @shareNoLists.
  ///
  /// In en, this message translates to:
  /// **'Create a list first, then share to ShopCook again.'**
  String get shareNoLists;

  /// No description provided for @shareNothingUsable.
  ///
  /// In en, this message translates to:
  /// **'There was nothing in that share ShopCook could use.'**
  String get shareNothingUsable;

  /// No description provided for @scanTooltip.
  ///
  /// In en, this message translates to:
  /// **'Scan a barcode'**
  String get scanTooltip;

  /// No description provided for @scanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan a product'**
  String get scanTitle;

  /// No description provided for @scanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the barcode on the pack.'**
  String get scanHint;

  /// No description provided for @scanTorch.
  ///
  /// In en, this message translates to:
  /// **'Torch'**
  String get scanTorch;

  /// No description provided for @scanNoPermission.
  ///
  /// In en, this message translates to:
  /// **'ShopCook needs the camera to scan. Allow it in the phone’s settings for ShopCook.'**
  String get scanNoPermission;

  /// No description provided for @scanUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The camera could not be started.'**
  String get scanUnavailable;

  /// No description provided for @scanUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown product. Type its name and it will be remembered for next time.'**
  String get scanUnknown;

  /// No description provided for @scanAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {name}'**
  String scanAdded(String name);

  /// No description provided for @voiceTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add by voice'**
  String get voiceTooltip;

  /// No description provided for @voiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Say what you need'**
  String get voiceTitle;

  /// No description provided for @voiceHint.
  ///
  /// In en, this message translates to:
  /// **'For example: “milk, two kilos of potatoes and eggs”. Tap the microphone when you’re done.'**
  String get voiceHint;

  /// No description provided for @voiceListening.
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get voiceListening;

  /// No description provided for @voiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition isn’t available. Check that ShopCook may use the microphone and that the phone has a voice input service.'**
  String get voiceUnavailable;

  /// No description provided for @voiceConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Add these?'**
  String get voiceConfirmTitle;

  /// No description provided for @voiceAddCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add 1 item} other{Add {count} items}}'**
  String voiceAddCount(int count);

  /// No description provided for @voiceAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added 1 item} other{Added {count} items}}'**
  String voiceAdded(int count);

  /// No description provided for @widgetSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{All bought} =1{1 left to buy} other{{count} left to buy}}'**
  String widgetSummary(int count);

  /// No description provided for @widgetMore.
  ///
  /// In en, this message translates to:
  /// **'+ {count} more'**
  String widgetMore(int count);

  /// No description provided for @widgetNoLists.
  ///
  /// In en, this message translates to:
  /// **'No lists yet. Tap to create one.'**
  String get widgetNoLists;

  /// No description provided for @widgetAllDone.
  ///
  /// In en, this message translates to:
  /// **'Nothing left to buy. Tap to open the list.'**
  String get widgetAllDone;

  /// No description provided for @cookModeServingsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 serving} other{{count} servings}}'**
  String cookModeServingsCount(int count);

  /// No description provided for @cookModeAmounts.
  ///
  /// In en, this message translates to:
  /// **'Amounts {factor}'**
  String cookModeAmounts(String factor);

  /// No description provided for @cookModeFewer.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get cookModeFewer;

  /// No description provided for @cookModeMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get cookModeMore;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsDeleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get settingsDeleteAccountTitle;

  /// No description provided for @settingsDeleteAccountMessage.
  ///
  /// In en, this message translates to:
  /// **'This deletes your ShopCook account and everything saved under it (lists, meals and recipes), on this phone and on the server. It cannot be undone.'**
  String get settingsDeleteAccountMessage;

  /// No description provided for @settingsDeleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete for good'**
  String get settingsDeleteAccountConfirm;

  /// No description provided for @settingsDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'The account could not be deleted. Check the connection and try again.'**
  String get settingsDeleteFailed;

  /// No description provided for @settingsAccountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get settingsAccountDeleted;

  /// No description provided for @timerChannelRunning.
  ///
  /// In en, this message translates to:
  /// **'Running timers'**
  String get timerChannelRunning;

  /// No description provided for @timerChannelDone.
  ///
  /// In en, this message translates to:
  /// **'Cooking timers'**
  String get timerChannelDone;

  /// No description provided for @timerDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Time\'s up'**
  String get timerDoneTitle;

  /// No description provided for @timerExactTitle.
  ///
  /// In en, this message translates to:
  /// **'Ring on the minute?'**
  String get timerExactTitle;

  /// No description provided for @timerExactMessage.
  ///
  /// In en, this message translates to:
  /// **'With the phone locked, Android can hold a timer back for a few minutes. Allow “Alarms & reminders” for ShopCook on the next screen and timers ring exactly on time.'**
  String get timerExactMessage;

  /// No description provided for @timerExactAllow.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get timerExactAllow;

  /// No description provided for @mealFromPhoto.
  ///
  /// In en, this message translates to:
  /// **'From a photo'**
  String get mealFromPhoto;

  /// No description provided for @photoImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Ingredients from a photo'**
  String get photoImportTitle;

  /// No description provided for @photoImportCamera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of the recipe'**
  String get photoImportCamera;

  /// No description provided for @photoImportGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get photoImportGallery;

  /// No description provided for @photoImportNoCamera.
  ///
  /// In en, this message translates to:
  /// **'The camera could not be opened.'**
  String get photoImportNoCamera;

  /// No description provided for @photoImportNoneFound.
  ///
  /// In en, this message translates to:
  /// **'No ingredient list found in that photo. Try again with the list sharp and in view.'**
  String get photoImportNoneFound;

  /// No description provided for @useBySet.
  ///
  /// In en, this message translates to:
  /// **'Add a use-by date'**
  String get useBySet;

  /// No description provided for @useByChange.
  ///
  /// In en, this message translates to:
  /// **'Change the use-by date'**
  String get useByChange;

  /// No description provided for @useByClear.
  ///
  /// In en, this message translates to:
  /// **'Remove the use-by date'**
  String get useByClear;

  /// No description provided for @useByPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Use by'**
  String get useByPickerTitle;

  /// No description provided for @useByToday.
  ///
  /// In en, this message translates to:
  /// **'Use by today'**
  String get useByToday;

  /// No description provided for @useByTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Use by tomorrow'**
  String get useByTomorrow;

  /// No description provided for @useByPast.
  ///
  /// In en, this message translates to:
  /// **'Past its use-by date'**
  String get useByPast;

  /// No description provided for @useByOn.
  ///
  /// In en, this message translates to:
  /// **'Use by {day}'**
  String useByOn(String day);

  /// No description provided for @useByChannel.
  ///
  /// In en, this message translates to:
  /// **'Use-by reminders'**
  String get useByChannel;

  /// No description provided for @useByReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} should be used by tomorrow'**
  String useByReminderTitle(String name);

  /// No description provided for @useByReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Tap for recipe ideas that use it up.'**
  String get useByReminderBody;

  /// No description provided for @pantryDatesHint.
  ///
  /// In en, this message translates to:
  /// **'Tap something to give it a use-by date. You get a reminder the morning before.'**
  String get pantryDatesHint;

  /// No description provided for @navShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get navShop;

  /// No description provided for @heroStartShopping.
  ///
  /// In en, this message translates to:
  /// **'Start shopping'**
  String get heroStartShopping;

  /// No description provided for @heroOpenList.
  ///
  /// In en, this message translates to:
  /// **'Open list'**
  String get heroOpenList;

  /// No description provided for @quickAddHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to add. Things you buy from this aisle come first.'**
  String get quickAddHint;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeGreetingNoName.
  ///
  /// In en, this message translates to:
  /// **'Hi there'**
  String get homeGreetingNoName;

  /// No description provided for @homeAddHint.
  ///
  /// In en, this message translates to:
  /// **'Add a product…'**
  String get homeAddHint;

  /// No description provided for @homeAisles.
  ///
  /// In en, this message translates to:
  /// **'Aisles'**
  String get homeAisles;

  /// No description provided for @homeToBuy.
  ///
  /// In en, this message translates to:
  /// **'To buy · {count}'**
  String homeToBuy(int count);

  /// No description provided for @homeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get homeSeeAll;

  /// No description provided for @homeYourLists.
  ///
  /// In en, this message translates to:
  /// **'Your lists'**
  String get homeYourLists;

  /// No description provided for @heroItemsLeft.
  ///
  /// In en, this message translates to:
  /// **'{name}: {count, plural, =0{all picked} =1{1 item} other{{count} items}}'**
  String heroItemsLeft(String name, int count);

  /// No description provided for @homeMoreAisles.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get homeMoreAisles;

  /// No description provided for @libraryImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Save from YouTube or any site'**
  String get libraryImportTitle;

  /// No description provided for @libraryImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Its ingredients go straight onto your list'**
  String get libraryImportSubtitle;

  /// No description provided for @libraryPasteLink.
  ///
  /// In en, this message translates to:
  /// **'Paste a link'**
  String get libraryPasteLink;

  /// No description provided for @libraryImportAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get libraryImportAction;

  /// No description provided for @libraryFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All · {count}'**
  String libraryFilterAll(int count);

  /// No description provided for @libraryFilterInMeal.
  ///
  /// In en, this message translates to:
  /// **'In a meal · {count}'**
  String libraryFilterInMeal(int count);

  /// No description provided for @libraryFilterNoMeal.
  ///
  /// In en, this message translates to:
  /// **'No meal · {count}'**
  String libraryFilterNoMeal(int count);

  /// No description provided for @libraryBadgeMeals.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No meal} =1{In 1 meal} other{In {count} meals}}'**
  String libraryBadgeMeals(int count);

  /// No description provided for @mealScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get mealScreenTitle;

  /// No description provided for @mealIngredientCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 ingredient} other{{count} ingredients}}'**
  String mealIngredientCount(int count);

  /// No description provided for @mealPlannedBadge.
  ///
  /// In en, this message translates to:
  /// **'Planned: {day}'**
  String mealPlannedBadge(String day);

  /// No description provided for @mealTickWhatYouHave.
  ///
  /// In en, this message translates to:
  /// **'Tick what you already have — the rest goes on the list'**
  String get mealTickWhatYouHave;

  /// No description provided for @settingsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get settingsEdit;

  /// No description provided for @settingsAisleOrderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sort them like your own shop'**
  String get settingsAisleOrderSubtitle;

  /// No description provided for @loginHeadline1.
  ///
  /// In en, this message translates to:
  /// **'Shop smart.'**
  String get loginHeadline1;

  /// No description provided for @loginHeadline2.
  ///
  /// In en, this message translates to:
  /// **'Cook happy.'**
  String get loginHeadline2;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @homeNextShop.
  ///
  /// In en, this message translates to:
  /// **'Next shop'**
  String get homeNextShop;

  /// No description provided for @homeTonight.
  ///
  /// In en, this message translates to:
  /// **'Tonight'**
  String get homeTonight;

  /// No description provided for @homeCook.
  ///
  /// In en, this message translates to:
  /// **'Cook'**
  String get homeCook;

  /// No description provided for @homeGoodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get homeGoodMorning;

  /// No description provided for @homeGoodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get homeGoodAfternoon;

  /// No description provided for @homeGoodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get homeGoodEvening;

  /// No description provided for @homeShopAisles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 aisle} other{{count} aisles}}'**
  String homeShopAisles(int count);

  /// No description provided for @homeShopMeals.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 meal} other{{count} meals}}'**
  String homeShopMeals(int count);

  /// No description provided for @shoppingTitle.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get shoppingTitle;

  /// No description provided for @shopLeftCount.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String shopLeftCount(int count);

  /// No description provided for @shopFindCount.
  ///
  /// In en, this message translates to:
  /// **'{count} to find'**
  String shopFindCount(int count);

  /// No description provided for @shopBasketTotal.
  ///
  /// In en, this message translates to:
  /// **'of {total} in the basket'**
  String shopBasketTotal(int total);

  /// No description provided for @listGroupAisle.
  ///
  /// In en, this message translates to:
  /// **'By aisle'**
  String get listGroupAisle;

  /// No description provided for @listGroupMeal.
  ///
  /// In en, this message translates to:
  /// **'By meal'**
  String get listGroupMeal;

  /// No description provided for @listGroupName.
  ///
  /// In en, this message translates to:
  /// **'A–Z'**
  String get listGroupName;

  /// No description provided for @listSharedWith.
  ///
  /// In en, this message translates to:
  /// **'Shared with {name}'**
  String listSharedWith(String name);

  /// No description provided for @planThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get planThisWeek;

  /// No description provided for @pantryDescription.
  ///
  /// In en, this message translates to:
  /// **'What’s already in your kitchen. Tap a thing to set a use-by date.'**
  String get pantryDescription;

  /// No description provided for @pantryUseSoon.
  ///
  /// In en, this message translates to:
  /// **'Use soon'**
  String get pantryUseSoon;

  /// No description provided for @pantryCookWithThese.
  ///
  /// In en, this message translates to:
  /// **'Cook with these'**
  String get pantryCookWithThese;

  /// No description provided for @settingsPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsPreferences;

  /// No description provided for @settingsReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingsReminders;

  /// No description provided for @authWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authWelcome;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authResetSent.
  ///
  /// In en, this message translates to:
  /// **'If there’s an account for that email, a reset link is on its way.'**
  String get authResetSent;

  /// No description provided for @authUseLocally.
  ///
  /// In en, this message translates to:
  /// **'Use on this phone only'**
  String get authUseLocally;

  /// No description provided for @authOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOr;

  /// No description provided for @introHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get introHaveAccount;

  /// No description provided for @introExampleItem.
  ///
  /// In en, this message translates to:
  /// **'2 kg potatoes'**
  String get introExampleItem;

  /// No description provided for @introExampleAisle.
  ///
  /// In en, this message translates to:
  /// **'Produce · aisle 1'**
  String get introExampleAisle;

  /// No description provided for @mealOnList.
  ///
  /// In en, this message translates to:
  /// **'On list'**
  String get mealOnList;

  /// No description provided for @cookModeVoiceHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to say “next” or “back”'**
  String get cookModeVoiceHint;

  /// No description provided for @authSharingRequiresAccount.
  ///
  /// In en, this message translates to:
  /// **'Sign in to share or join lists.'**
  String get authSharingRequiresAccount;

  /// No description provided for @authResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a new password'**
  String get authResetTitle;

  /// No description provided for @authResetSave.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get authResetSave;

  /// No description provided for @settingsEnableReminders.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get settingsEnableReminders;

  /// No description provided for @activeListBadge.
  ///
  /// In en, this message translates to:
  /// **'Active list'**
  String get activeListBadge;

  /// No description provided for @activeListProgress.
  ///
  /// In en, this message translates to:
  /// **'{checked} of {total} items · {aisles, plural, =0{all done} =1{1 aisle left} other{{aisles} aisles left}}'**
  String activeListProgress(int checked, int total, int aisles);

  /// No description provided for @homeAddByAisle.
  ///
  /// In en, this message translates to:
  /// **'Add by aisle'**
  String get homeAddByAisle;

  /// No description provided for @homeAllAisles.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get homeAllAisles;

  /// No description provided for @homeLessAisles.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get homeLessAisles;

  /// No description provided for @homeOpenAction.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get homeOpenAction;

  /// No description provided for @listCardSharedWith.
  ///
  /// In en, this message translates to:
  /// **'Shared with {names}'**
  String listCardSharedWith(String names);

  /// No description provided for @listCardAllBought.
  ///
  /// In en, this message translates to:
  /// **'All bought'**
  String get listCardAllBought;

  /// No description provided for @listDetailProgress.
  ///
  /// In en, this message translates to:
  /// **'{checked} of {total}'**
  String listDetailProgress(int checked, int total);

  /// No description provided for @listDetailMealIngredientsInList.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 ingredient in this list} other{{count} ingredients in this list}}'**
  String listDetailMealIngredientsInList(int count);

  /// No description provided for @listDetailForMeal.
  ///
  /// In en, this message translates to:
  /// **'For: {meal}'**
  String listDetailForMeal(String meal);

  /// No description provided for @listDetailFrequentlyBought.
  ///
  /// In en, this message translates to:
  /// **'Frequently bought'**
  String get listDetailFrequentlyBought;

  /// No description provided for @listDetailInCart.
  ///
  /// In en, this message translates to:
  /// **'In the cart'**
  String get listDetailInCart;

  /// No description provided for @listDetailListActions.
  ///
  /// In en, this message translates to:
  /// **'List options'**
  String get listDetailListActions;

  /// No description provided for @librarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'{saved} saved · {planned} in plan'**
  String librarySubtitle(int saved, int planned);

  /// No description provided for @librarySourceSites.
  ///
  /// In en, this message translates to:
  /// **'Websites'**
  String get librarySourceSites;

  /// No description provided for @librarySourceSiteShort.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get librarySourceSiteShort;

  /// No description provided for @libraryFilterAllLabel.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get libraryFilterAllLabel;

  /// No description provided for @libraryFilterInPlanLabel.
  ///
  /// In en, this message translates to:
  /// **'In plan'**
  String get libraryFilterInPlanLabel;

  /// No description provided for @libraryFilterNotInPlanLabel.
  ///
  /// In en, this message translates to:
  /// **'Not in plan'**
  String get libraryFilterNotInPlanLabel;

  /// No description provided for @libraryAddToPlan.
  ///
  /// In en, this message translates to:
  /// **'Add to plan'**
  String get libraryAddToPlan;

  /// No description provided for @libraryInPlan.
  ///
  /// In en, this message translates to:
  /// **'In plan'**
  String get libraryInPlan;

  /// No description provided for @libraryInPlanDay.
  ///
  /// In en, this message translates to:
  /// **'In plan · {day}'**
  String libraryInPlanDay(String day);

  /// No description provided for @libraryServingsShort.
  ///
  /// In en, this message translates to:
  /// **'{count} srv.'**
  String libraryServingsShort(String count);

  /// No description provided for @recipeWatchVideo.
  ///
  /// In en, this message translates to:
  /// **'Watch video'**
  String get recipeWatchVideo;

  /// No description provided for @recipeOpenSource.
  ///
  /// In en, this message translates to:
  /// **'Open recipe'**
  String get recipeOpenSource;

  /// No description provided for @recipeStatTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get recipeStatTime;

  /// No description provided for @recipeStatServings.
  ///
  /// In en, this message translates to:
  /// **'Servings'**
  String get recipeStatServings;

  /// No description provided for @recipeStatSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get recipeStatSteps;

  /// No description provided for @recipeTabIngredients.
  ///
  /// In en, this message translates to:
  /// **'Ingredients · {count}'**
  String recipeTabIngredients(int count);

  /// No description provided for @recipeTabSteps.
  ///
  /// In en, this message translates to:
  /// **'Preparation · {count}'**
  String recipeTabSteps(int count);

  /// No description provided for @recipeServingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Servings'**
  String get recipeServingsTitle;

  /// No description provided for @recipeServingsHint.
  ///
  /// In en, this message translates to:
  /// **'Amounts recalculate automatically'**
  String get recipeServingsHint;

  /// No description provided for @recipeAlreadyInList.
  ///
  /// In en, this message translates to:
  /// **'Already in “{list}”'**
  String recipeAlreadyInList(String list);

  /// No description provided for @recipeHaveAtHome.
  ///
  /// In en, this message translates to:
  /// **'Have at home'**
  String get recipeHaveAtHome;

  /// No description provided for @recipeAddItemsToList.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add 1 item to list} other{Add {count} items to list}}'**
  String recipeAddItemsToList(int count);

  /// No description provided for @recipeAllInList.
  ///
  /// In en, this message translates to:
  /// **'All ingredients are in your list'**
  String get recipeAllInList;

  /// No description provided for @recipeShareTooltip.
  ///
  /// In en, this message translates to:
  /// **'Share recipe'**
  String get recipeShareTooltip;

  /// No description provided for @recipeStepsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Open the original recipe to read the preparation steps.'**
  String get recipeStepsEmpty;

  /// No description provided for @planSummaryHeader.
  ///
  /// In en, this message translates to:
  /// **'{meals, plural, =1{1 meal} other{{meals} meals}} · {ingredients, plural, =1{1 ingredient} other{{ingredients} ingredients}}'**
  String planSummaryHeader(int meals, int ingredients);

  /// No description provided for @planSummaryMissing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{All in your list} =1{1 missing from list} other{{count} missing from list}}'**
  String planSummaryMissing(int count);

  /// No description provided for @planAddMealSlot.
  ///
  /// In en, this message translates to:
  /// **'Add meal'**
  String get planAddMealSlot;

  /// No description provided for @planSlotMeal.
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get planSlotMeal;

  /// No description provided for @shopTitle.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get shopTitle;

  /// No description provided for @shopScreenAwake.
  ///
  /// In en, this message translates to:
  /// **'Screen awake'**
  String get shopScreenAwake;

  /// No description provided for @shopOfTotalInCart.
  ///
  /// In en, this message translates to:
  /// **'of {total} in cart'**
  String shopOfTotalInCart(int total);

  /// No description provided for @shopAisleHint.
  ///
  /// In en, this message translates to:
  /// **'Ordered by store route · Swipe → to check'**
  String get shopAisleHint;

  /// No description provided for @shopHereNow.
  ///
  /// In en, this message translates to:
  /// **'You\'re here'**
  String get shopHereNow;

  /// No description provided for @shopFinishAction.
  ///
  /// In en, this message translates to:
  /// **'Finish shopping'**
  String get shopFinishAction;

  /// No description provided for @shopFinishRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item left — kept for next time} other{{count} items left — kept for next time}}'**
  String shopFinishRemaining(int count);

  /// No description provided for @shopFinishAllDone.
  ///
  /// In en, this message translates to:
  /// **'All items are in the cart'**
  String get shopFinishAllDone;

  /// No description provided for @menuContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get menuContinue;

  /// No description provided for @menuStep.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of 6'**
  String menuStep(int step);

  /// No description provided for @menuBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Who are we\ncooking for'**
  String get menuBudgetTitle;

  /// No description provided for @menuBudgetIntro.
  ///
  /// In en, this message translates to:
  /// **'Set a weekly budget and how many people eat. Recipes and the shopping list are sized to match.'**
  String get menuBudgetIntro;

  /// No description provided for @menuBudget.
  ///
  /// In en, this message translates to:
  /// **'Weekly budget'**
  String get menuBudget;

  /// No description provided for @menuBudgetHint.
  ///
  /// In en, this message translates to:
  /// **'Covers groceries for all 21 meals'**
  String get menuBudgetHint;

  /// No description provided for @menuBudgetInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a weekly budget greater than zero.'**
  String get menuBudgetInvalid;

  /// No description provided for @menuPeople.
  ///
  /// In en, this message translates to:
  /// **'People eating'**
  String get menuPeople;

  /// No description provided for @menuPortions.
  ///
  /// In en, this message translates to:
  /// **'Adult portions'**
  String get menuPortions;

  /// No description provided for @menuPerDay.
  ///
  /// In en, this message translates to:
  /// **'About {amount} per person a day'**
  String menuPerDay(String amount);

  /// No description provided for @menuFewerPeople.
  ///
  /// In en, this message translates to:
  /// **'Fewer people'**
  String get menuFewerPeople;

  /// No description provided for @menuMorePeople.
  ///
  /// In en, this message translates to:
  /// **'More people'**
  String get menuMorePeople;

  /// No description provided for @menuCuisinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick the kitchens\nyou love most'**
  String get menuCuisinesTitle;

  /// No description provided for @menuCuisinesIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose up to five. Selected: {count}.'**
  String menuCuisinesIntro(int count);

  /// No description provided for @menuExclusionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Anything you\nwould rather skip'**
  String get menuExclusionsTitle;

  /// No description provided for @menuExclusionsIntro.
  ///
  /// In en, this message translates to:
  /// **'We leave these out of the menu. Add ingredients you avoid here.'**
  String get menuExclusionsIntro;

  /// No description provided for @menuSearchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products'**
  String get menuSearchProducts;

  /// No description provided for @menuSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Mushrooms, coriander…'**
  String get menuSearchPlaceholder;

  /// No description provided for @menuSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get menuSkipped;

  /// No description provided for @menuSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Often skipped'**
  String get menuSuggestions;

  /// No description provided for @menuAddExclusion.
  ///
  /// In en, this message translates to:
  /// **'Skip {product}'**
  String menuAddExclusion(String product);

  /// No description provided for @menuAppliancesTitle.
  ///
  /// In en, this message translates to:
  /// **'What is in\nyour kitchen'**
  String get menuAppliancesTitle;

  /// No description provided for @menuAppliancesIntro.
  ///
  /// In en, this message translates to:
  /// **'We only suggest recipes you can cook.'**
  String get menuAppliancesIntro;

  /// No description provided for @menuStoresTitle.
  ///
  /// In en, this message translates to:
  /// **'Where do you\nusually shop'**
  String get menuStoresTitle;

  /// No description provided for @menuStoresIntro.
  ///
  /// In en, this message translates to:
  /// **'Pick up to three. We use reference prices for these stores.'**
  String get menuStoresIntro;

  /// No description provided for @menuReferencePrices.
  ///
  /// In en, this message translates to:
  /// **'Reference prices'**
  String get menuReferencePrices;

  /// No description provided for @menuEstimateNotice.
  ///
  /// In en, this message translates to:
  /// **'Prices are planning estimates, and can differ at checkout.'**
  String get menuEstimateNotice;

  /// No description provided for @menuReferenceCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 reference discount} other{{count} reference discounts}}'**
  String menuReferenceCount(int count);

  /// No description provided for @menuReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to plan\nyour week'**
  String get menuReviewTitle;

  /// No description provided for @menuReviewIntro.
  ///
  /// In en, this message translates to:
  /// **'Check the details. You can change any of them later.'**
  String get menuReviewIntro;

  /// No description provided for @menuBudgetLabel.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get menuBudgetLabel;

  /// No description provided for @menuPeopleLabel.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get menuPeopleLabel;

  /// No description provided for @menuCuisinesLabel.
  ///
  /// In en, this message translates to:
  /// **'Cuisines'**
  String get menuCuisinesLabel;

  /// No description provided for @menuExclusionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Skipping'**
  String get menuExclusionsLabel;

  /// No description provided for @menuAppliancesLabel.
  ///
  /// In en, this message translates to:
  /// **'Appliances'**
  String get menuAppliancesLabel;

  /// No description provided for @menuStoresLabel.
  ///
  /// In en, this message translates to:
  /// **'Stores'**
  String get menuStoresLabel;

  /// No description provided for @menuNoSelection.
  ///
  /// In en, this message translates to:
  /// **'None selected'**
  String get menuNoSelection;

  /// No description provided for @menuWeeklyAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} a week'**
  String menuWeeklyAmount(String amount);

  /// No description provided for @menuAdultCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 adult} other{{count} adults}}'**
  String menuAdultCount(int count);

  /// No description provided for @menuPeopleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String menuPeopleCount(int count);

  /// No description provided for @menuBuild.
  ///
  /// In en, this message translates to:
  /// **'Build my week'**
  String get menuBuild;

  /// No description provided for @menuBuilding.
  ///
  /// In en, this message translates to:
  /// **'Building your week'**
  String get menuBuilding;

  /// No description provided for @menuBuildingTitle.
  ///
  /// In en, this message translates to:
  /// **'Cooking up\nyour week'**
  String get menuBuildingTitle;

  /// No description provided for @menuBuildingIntro.
  ///
  /// In en, this message translates to:
  /// **'Matching 21 meals to your {amount} budget and selected appliances.'**
  String menuBuildingIntro(String amount);

  /// No description provided for @menuBuildingCuisines.
  ///
  /// In en, this message translates to:
  /// **'Checking cuisine preferences'**
  String get menuBuildingCuisines;

  /// No description provided for @menuBuildingExclusions.
  ///
  /// In en, this message translates to:
  /// **'Checking skipped products'**
  String get menuBuildingExclusions;

  /// No description provided for @menuBuildingCost.
  ///
  /// In en, this message translates to:
  /// **'Balancing cost across the week'**
  String get menuBuildingCost;

  /// No description provided for @menuBudgetErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'This budget is\ntoo tight for 21 meals'**
  String get menuBudgetErrorTitle;

  /// No description provided for @menuBudgetErrorIntro.
  ///
  /// In en, this message translates to:
  /// **'With your choices, the least expensive menu for {people} costs about {amount} a week.'**
  String menuBudgetErrorIntro(String people, String amount);

  /// No description provided for @menuChoicesErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'We need more\nrecipe options'**
  String get menuChoicesErrorTitle;

  /// No description provided for @menuChoicesErrorIntro.
  ///
  /// In en, this message translates to:
  /// **'The available recipes don\'t cover breakfast, lunch and dinner with these choices.'**
  String get menuChoicesErrorIntro;

  /// No description provided for @menuWaysToFit.
  ///
  /// In en, this message translates to:
  /// **'Ways to make it fit'**
  String get menuWaysToFit;

  /// No description provided for @menuRaiseBudget.
  ///
  /// In en, this message translates to:
  /// **'Raise the budget to {amount} or more'**
  String menuRaiseBudget(String amount);

  /// No description provided for @menuUseAppliances.
  ///
  /// In en, this message translates to:
  /// **'Add any cooking appliances you can use'**
  String get menuUseAppliances;

  /// No description provided for @menuReviewExclusions.
  ///
  /// In en, this message translates to:
  /// **'Review the products you chose to skip'**
  String get menuReviewExclusions;

  /// No description provided for @menuSetBudget.
  ///
  /// In en, this message translates to:
  /// **'Set budget to {amount}'**
  String menuSetBudget(String amount);

  /// No description provided for @menuChangeChoices.
  ///
  /// In en, this message translates to:
  /// **'Change my choices'**
  String get menuChangeChoices;

  /// No description provided for @menuEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan your first\nweek of meals'**
  String get menuEmptyTitle;

  /// No description provided for @menuEmptyIntro.
  ///
  /// In en, this message translates to:
  /// **'Tell us your budget, who eats and what you like. We plan breakfast, lunch and dinner for seven days.'**
  String get menuEmptyIntro;

  /// No description provided for @menuFeatureBudget.
  ///
  /// In en, this message translates to:
  /// **'Stays within your budget'**
  String get menuFeatureBudget;

  /// No description provided for @menuFeatureBudgetInfo.
  ///
  /// In en, this message translates to:
  /// **'Estimated prices for selected shops'**
  String get menuFeatureBudgetInfo;

  /// No description provided for @menuFeatureSkip.
  ///
  /// In en, this message translates to:
  /// **'Skips what you do not eat'**
  String get menuFeatureSkip;

  /// No description provided for @menuFeatureSkipInfo.
  ///
  /// In en, this message translates to:
  /// **'Uses the ingredients you choose'**
  String get menuFeatureSkipInfo;

  /// No description provided for @menuFeatureList.
  ///
  /// In en, this message translates to:
  /// **'One shopping list'**
  String get menuFeatureList;

  /// No description provided for @menuFeatureListInfo.
  ///
  /// In en, this message translates to:
  /// **'Every ingredient, grouped by store'**
  String get menuFeatureListInfo;

  /// No description provided for @menuStart.
  ///
  /// In en, this message translates to:
  /// **'Start planning'**
  String get menuStart;

  /// No description provided for @menuManual.
  ///
  /// In en, this message translates to:
  /// **'Plan meals manually'**
  String get menuManual;

  /// No description provided for @menuYourWeek.
  ///
  /// In en, this message translates to:
  /// **'Your week'**
  String get menuYourWeek;

  /// No description provided for @menuOverview.
  ///
  /// In en, this message translates to:
  /// **'Week at a glance'**
  String get menuOverview;

  /// No description provided for @menuRebuild.
  ///
  /// In en, this message translates to:
  /// **'Rebuild week'**
  String get menuRebuild;

  /// No description provided for @menuBudgetSummary.
  ///
  /// In en, this message translates to:
  /// **'{cost} of {budget}'**
  String menuBudgetSummary(String cost, String budget);

  /// No description provided for @menuBudgetLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String menuBudgetLeft(String amount);

  /// No description provided for @menuMealCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 meal} other{{count} meals}}'**
  String menuMealCount(int count);

  /// No description provided for @menuServings.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 serving} other{{count} servings}}'**
  String menuServings(int count);

  /// No description provided for @menuOffersSummary.
  ///
  /// In en, this message translates to:
  /// **'Estimated savings of {amount} on this menu'**
  String menuOffersSummary(String amount);

  /// No description provided for @menuOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'This week’s offers'**
  String get menuOfferTitle;

  /// No description provided for @menuStoreOffers.
  ///
  /// In en, this message translates to:
  /// **'Store offers'**
  String get menuStoreOffers;

  /// No description provided for @menuAllStores.
  ///
  /// In en, this message translates to:
  /// **'All stores'**
  String get menuAllStores;

  /// No description provided for @menuForMenu.
  ///
  /// In en, this message translates to:
  /// **'For your menu'**
  String get menuForMenu;

  /// No description provided for @menuSaveAmount.
  ///
  /// In en, this message translates to:
  /// **'Save {amount}'**
  String menuSaveAmount(String amount);

  /// No description provided for @menuOfferEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no reference discounts for this menu and store.'**
  String get menuOfferEmpty;

  /// No description provided for @menuForDishes.
  ///
  /// In en, this message translates to:
  /// **'For {dishes}'**
  String menuForDishes(String dishes);

  /// No description provided for @menuShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get menuShopping;

  /// No description provided for @menuShoppingTitle.
  ///
  /// In en, this message translates to:
  /// **'Shopping list'**
  String get menuShoppingTitle;

  /// No description provided for @menuShoppingEmpty.
  ///
  /// In en, this message translates to:
  /// **'Build your weekly menu to see the shopping list.'**
  String get menuShoppingEmpty;

  /// No description provided for @menuShoppingFromStores.
  ///
  /// In en, this message translates to:
  /// **'{amount} in {count, plural, =1{1 store} other{{count} stores}}'**
  String menuShoppingFromStores(String amount, int count);

  /// No description provided for @menuAnyStore.
  ///
  /// In en, this message translates to:
  /// **'Any store'**
  String get menuAnyStore;

  /// No description provided for @menuItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String menuItems(int count);

  /// No description provided for @menuOfferBadge.
  ///
  /// In en, this message translates to:
  /// **'Offer'**
  String get menuOfferBadge;

  /// No description provided for @menuGrams.
  ///
  /// In en, this message translates to:
  /// **'{amount} g'**
  String menuGrams(String amount);

  /// No description provided for @menuKilograms.
  ///
  /// In en, this message translates to:
  /// **'{amount} kg'**
  String menuKilograms(String amount);

  /// No description provided for @menuPieces.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 piece} other{{count} pieces}}'**
  String menuPieces(int count);

  /// No description provided for @menuSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save your weekly menu. Try again.'**
  String get menuSaveError;

  /// No description provided for @menuDishMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get menuDishMethod;

  /// No description provided for @menuAuthWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your weekly menu and shopping list.'**
  String get menuAuthWelcomeSubtitle;

  /// No description provided for @menuAuthRegisterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create an account to share shopping lists with others.'**
  String get menuAuthRegisterSubtitle;

  /// No description provided for @menuAuthName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get menuAuthName;

  /// No description provided for @menuAuthNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get menuAuthNameMissing;

  /// No description provided for @menuAuthPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get menuAuthPrivacy;

  /// No description provided for @menuAuthPasswordMeter.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 character} other{{count} characters}}'**
  String menuAuthPasswordMeter(int count);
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
      <String>['bg', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bg':
      return AppLocalizationsBg();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
