// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ShopCook';

  @override
  String get appTagline => 'Shop for the week, cook what you planned.';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCreate => 'Create';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionRemove => 'Remove';

  @override
  String get actionAdd => 'Add';

  @override
  String get actionRename => 'Rename';

  @override
  String get actionUndo => 'Undo';

  @override
  String get actionConfirm => 'Confirm';

  @override
  String get actionTryAgain => 'Try again';

  @override
  String get errorGeneric => 'Something went wrong';

  @override
  String get navLists => 'Lists';

  @override
  String get navPlan => 'Plan';

  @override
  String get navSettings => 'Settings';

  @override
  String get listsLoadError => 'Could not load your lists';

  @override
  String get listsLoadErrorDetail =>
      'Your lists are stored on this device, so this is usually temporary.';

  @override
  String get listsEmptyTitle => 'No shopping lists yet';

  @override
  String get listsEmptyMessage =>
      'A list holds the meals you are cooking and everything you need to buy for them.';

  @override
  String get listsEmptyAction => 'Create a list';

  @override
  String get listsNewTitle => 'New shopping list';

  @override
  String get listsNewHint => 'e.g. Weekly groceries';

  @override
  String get listsRenameTitle => 'Rename list';

  @override
  String get listsDuplicate => 'Duplicate';

  @override
  String get listsDuplicateSubtitle => 'Meals and items, all unticked';

  @override
  String get listsDuplicateTitle => 'Duplicate list';

  @override
  String listsCopyName(String name) {
    return '$name (copy)';
  }

  @override
  String listsDuplicated(String name) {
    return 'Made “$name”';
  }

  @override
  String listsDeleteTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get listsDeleteMessage =>
      'This also removes its meals, items and recipes. You can undo it straight afterwards.';

  @override
  String listsDeleted(String name) {
    return 'Deleted \"$name\"';
  }

  @override
  String get listCardEmpty => 'Empty — open it to add meals and items.';

  @override
  String get listCardAllPicked => 'Everything picked up';

  @override
  String listCardLeftToBuy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count left to buy',
      one: '1 left to buy',
    );
    return '$_temp0';
  }

  @override
  String get listDetailShoppingMode => 'Shopping mode';

  @override
  String get listDetailMealsError => 'Could not load the meals';

  @override
  String get listDetailOtherItems => 'Other items';

  @override
  String get listDetailItemsError => 'Could not load the items';

  @override
  String get listDetailUnassignedNote =>
      'Anything you add without picking a meal lands here — the milk and the washing-up liquid.';

  @override
  String get listDetailComposerHint => 'Add an item — try \"2 kg potatoes\"';

  @override
  String get mealNewTitle => 'New meal';

  @override
  String get mealNewHint => 'e.g. Spaghetti Bolognese';

  @override
  String get mealRenameTitle => 'Rename meal';

  @override
  String get mealDelete => 'Delete meal';

  @override
  String mealDeleted(String name) {
    return 'Deleted \"$name\"';
  }

  @override
  String get mealActions => 'Meal actions';

  @override
  String get mealMarkCooked => 'Mark as cooked';

  @override
  String get mealUnmarkCooked => 'Not cooked yet';

  @override
  String mealCooked(String name) {
    return '$name is cooked. Enjoy!';
  }

  @override
  String get planRecentlyCooked => 'Recently cooked';

  @override
  String planCookedOn(String date) {
    return 'Cooked $date';
  }

  @override
  String get mealCardNoIngredients =>
      'No ingredients yet — open it to add some or find a recipe.';

  @override
  String get itemActions => 'Item actions';

  @override
  String get itemEdit => 'Edit';

  @override
  String get itemEditTitle => 'Edit item';

  @override
  String get itemEditHint => 'e.g. 2 kg potatoes';

  @override
  String get listClearTicked => 'Clear ticked';

  @override
  String listClearedTicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cleared $count ticked items',
      one: 'Cleared 1 ticked item',
    );
    return '$_temp0';
  }

  @override
  String get itemFindRecipes => 'Find recipes';

  @override
  String get itemFindRecipesFromList => 'What can I cook with this?';

  @override
  String get itemFindRecipesFromMeal => 'What else can I cook with this?';

  @override
  String get itemMoveToMeal => 'Move to a meal';

  @override
  String itemRemoved(String name) {
    return 'Removed $name';
  }

  @override
  String get itemMoveNeedsMeal =>
      'Create a meal first, then move items into it.';

  @override
  String itemMoveTitle(String name) {
    return 'Move \"$name\" to';
  }

  @override
  String get mealPlanDay => 'Plan a day for this meal';

  @override
  String mealPlannedFor(String date) {
    return 'Planned for $date';
  }

  @override
  String get mealFindRecipe => 'Find a recipe';

  @override
  String get mealIngredients => 'Ingredients';

  @override
  String get mealIngredientsError => 'Could not load the ingredients';

  @override
  String get mealIngredientsEmpty =>
      'No ingredients yet. Add them by hand, or find a recipe and import its list in one go.';

  @override
  String get mealComposerHint => 'Add an ingredient';

  @override
  String get mealRecipe => 'Recipe';

  @override
  String get mealRecipeError => 'Could not load the recipe';

  @override
  String get mealRecipeEmpty =>
      'No recipe attached yet. Find one and its ingredients can be imported straight onto this meal.';

  @override
  String get mealMoveDay => 'Move to another day';

  @override
  String get mealGiveDay => 'Give it a day';

  @override
  String get mealClearDay => 'Take off the plan';

  @override
  String mealCookOn(String name) {
    return 'Cook $name on';
  }

  @override
  String get recipeSourceVideo => 'YouTube';

  @override
  String get recipeSourceWeb => 'Web recipe';

  @override
  String get recipeImport => 'Import ingredients';

  @override
  String get recipeRemoveTooltip => 'Remove recipe';

  @override
  String get recipeRemoveTitle => 'Remove this recipe?';

  @override
  String get recipeRemoveMessage =>
      'Ingredients already imported stay on the list.';

  @override
  String get planError => 'Could not load your plan';

  @override
  String get planEmptyTitle => 'Nothing planned yet';

  @override
  String get planEmptyMessage =>
      'Create a meal inside a shopping list, then give it a day here. Its ingredients come along with it.';

  @override
  String get planEmptyAction => 'Go to your lists';

  @override
  String get planUnplanned => 'Not yet planned';

  @override
  String get planToday => 'Today';

  @override
  String get planAddForDay => 'Plan a meal for this day';

  @override
  String get planNothing => 'Nothing planned';

  @override
  String planCookOnDay(String date) {
    return 'Cook on $date';
  }

  @override
  String get planPickMeal => 'Pick a meal that has no day yet.';

  @override
  String get planNoIngredients => 'No ingredients yet';

  @override
  String planBought(int checked, int total) {
    return '$checked of $total bought';
  }

  @override
  String get shopComposerHint => 'Remembered something?';

  @override
  String get shopListError => 'Could not load this list';

  @override
  String get shopListErrorDetail =>
      'The list is stored on this device, so this is usually temporary. Try again.';

  @override
  String get shopEmptyTitle => 'Nothing to buy yet';

  @override
  String get shopEmptyMessage =>
      'Add ingredients to your meals and they will show up here, grouped by aisle so you can shop straight down the list.';

  @override
  String get shopEmptyAction => 'Add ingredients';

  @override
  String get shopInBasket => 'In the basket';

  @override
  String get shopNoneYet => 'Nothing in the basket yet';

  @override
  String get shopAllAccountedFor => 'Every item accounted for';

  @override
  String shopStillToFind(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count still to find',
      one: 'One to go — almost there',
    );
    return '$_temp0';
  }

  @override
  String shopPickedOf(int total) {
    return 'of $total picked up';
  }

  @override
  String get shopDoneTitle => 'Shopping done';

  @override
  String shopDoneMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All $count items are in the basket. Time to cook.',
      one: 'The one thing on your list is in the basket.',
    );
    return '$_temp0';
  }

  @override
  String progressPickedUp(int done, int total) {
    return '$done of $total in the basket';
  }

  @override
  String get composerAdd => 'Add';

  @override
  String composerMergedAmount(String name, String amount) {
    return '$name is now $amount';
  }

  @override
  String composerMergedPlain(String name) {
    return 'Already on the list — $name';
  }

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authConfirmPassword => 'Confirm password';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authEnterEmail => 'Enter your email';

  @override
  String get authInvalidEmail => 'That does not look like an email';

  @override
  String get authEnterPassword => 'Enter your password';

  @override
  String get authChoosePassword => 'Choose a password';

  @override
  String authPasswordTooShort(int count) {
    return 'Use at least $count characters';
  }

  @override
  String get authPasswordsDiffer => 'Passwords do not match';

  @override
  String get authNetworkError =>
      'Could not reach the server. Check your connection.';

  @override
  String get authCheckInbox =>
      'Account created. Check your inbox to confirm your email, then sign in.';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to get to your shopping lists.';

  @override
  String get loginSubmit => 'Sign in';

  @override
  String get loginNoAccount => 'No account yet?';

  @override
  String get loginCreateOne => 'Create one';

  @override
  String get registerTitle => 'Create your account';

  @override
  String get registerSubtitle =>
      'So your lists are tied to you, not just this phone.';

  @override
  String get registerSubmit => 'Create account';

  @override
  String get registerHaveAccount => 'Already have one?';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get themeSystem => 'Match phone';

  @override
  String get themeSystemSubtitle => 'Follows your phone';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'Match phone';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsSignedIn => 'Signed in';

  @override
  String get settingsDeviceOnly =>
      'Your lists are stored on this phone. A list you share is also kept on the ShopCook server so the people you share it with can see it; nothing else is.';

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get settingsSignOutTitle => 'Sign out?';

  @override
  String get settingsSignOutMessage =>
      'You will need to sign in again to get back in.';

  @override
  String settingsSignOutMessageEmail(String email) {
    return 'You are signed in as $email. You will need to sign in again to get back in.';
  }

  @override
  String get settingsAbout => 'About';

  @override
  String get categoryProduce => 'Produce';

  @override
  String get categoryBakery => 'Bakery';

  @override
  String get categoryMeatAndFish => 'Meat & fish';

  @override
  String get categoryDairyAndEggs => 'Dairy & eggs';

  @override
  String get categoryFrozen => 'Frozen';

  @override
  String get categoryPantry => 'Pantry';

  @override
  String get categoryDrinks => 'Drinks';

  @override
  String get categoryHousehold => 'Household';

  @override
  String get categoryOther => 'Other';

  @override
  String get recipeSearchTitle => 'Find a recipe';

  @override
  String get recipeSearchHint => 'Search YouTube & the web';

  @override
  String get recipeAttachManual => 'Attach a link manually';

  @override
  String get recipeAttachTitle => 'Attach a link';

  @override
  String get recipeAttachTitleField => 'Title';

  @override
  String get recipeAttachUrlField => 'YouTube or recipe URL';

  @override
  String get recipeAttachSubmit => 'Attach';

  @override
  String get recipeNoResultsTitle => 'No live results';

  @override
  String get recipeNoResultsMessage =>
      'This usually means the search API keys have not been set on the backend yet. You can still paste a link yourself.';

  @override
  String get recipeNoResultsAction => 'Attach a link instead';

  @override
  String get recipeViewOpenExternally => 'Open externally';

  @override
  String get recipeViewBadLink =>
      'Could not parse this YouTube link. Use \"Open externally\".';

  @override
  String cookWith(String name) {
    return 'Cook with $name';
  }

  @override
  String get cookFromYouTube => 'From YouTube';

  @override
  String get cookOpenYouTube => 'Open in YouTube';

  @override
  String cookOpenYouTubeSubtitle(String query) {
    return 'Searches YouTube for \"$query recipe\" — the full result list, not just the ten above.';
  }

  @override
  String cookSearchQuery(String name) {
    return '$name recipe';
  }

  @override
  String get cookNoResults =>
      'No in-app results yet. These appear once a YouTube API key is set on the backend — until then, use the buttons above.';

  @override
  String get cookSearchAgain => 'Search again';

  @override
  String get cookAttachToMeal => 'Attach to meal';

  @override
  String cookAttachToNamed(String name) {
    return 'Attach to $name';
  }

  @override
  String cookAttached(String name) {
    return 'Attached to $name.';
  }

  @override
  String get cookAttachedFallback => 'the meal';

  @override
  String get cookOpenFailed => 'Could not open that link.';

  @override
  String get itemSetPrice => 'Set price';

  @override
  String get itemClearPrice => 'Clear price';

  @override
  String itemPriceTitle(String name) {
    return 'Price of $name';
  }

  @override
  String get itemPriceHint => 'e.g. 2.40';

  @override
  String priceSoFar(String total) {
    return '$total so far';
  }

  @override
  String priceInBasket(String total) {
    return '$total in the basket';
  }

  @override
  String priceUnpriced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items have no price',
      one: '1 item has no price',
    );
    return '$_temp0';
  }

  @override
  String get itemMoveToAisle => 'Move to another aisle';

  @override
  String get itemAisleAuto => 'Sort it automatically';

  @override
  String get itemAisleAutoSubtitle => 'Guess the aisle from the name';

  @override
  String itemAisleTitle(String name) {
    return 'Aisle for $name';
  }

  @override
  String get settingsAisleOrder => 'Aisle order';

  @override
  String get settingsAisleOrderNote =>
      'Drag to match the shop you actually walk. Shopping mode follows this order.';

  @override
  String get settingsAisleOrderReset => 'Reset to default';

  @override
  String get shareList => 'Share list';

  @override
  String get shareAsText => 'Send as text';

  @override
  String get shareAsTextSubtitle => 'A copy for any messaging app';

  @override
  String get shareWithSomeone => 'Share with someone';

  @override
  String get shareWithSomeoneSubtitle =>
      'You both see and change the same list';

  @override
  String get shareInvite => 'Invite someone';

  @override
  String shareInviteTitle(String name) {
    return 'Invite to “$name”';
  }

  @override
  String get shareInviteMessage =>
      'Send them this code. In ShopCook they tap Join on the Lists screen and enter it. It works for 7 days.';

  @override
  String get shareInviteSend => 'Send code';

  @override
  String shareInviteText(String name, String link, String code) {
    return 'Join my ShopCook list “$name”: $link\n\nOr open ShopCook, tap Join on the Lists screen and enter $code. The invite works for 7 days.';
  }

  @override
  String get shareStop => 'Stop sharing';

  @override
  String get shareStopMessage =>
      'Everyone keeps their own copy, but changes will no longer reach each other.';

  @override
  String get shareLeave => 'Leave list';

  @override
  String get shareLeaveMessage =>
      'You keep a copy on this phone, but will no longer see the others’ changes.';

  @override
  String get shareStopped => 'No longer shared';

  @override
  String get shareOffline =>
      'Couldn’t reach the ShopCook server. Check your connection and try again.';

  @override
  String get joinTitle => 'Join a shared list';

  @override
  String get joinHint => 'The 8-character code';

  @override
  String get joinAction => 'Join';

  @override
  String get joinBadCode =>
      'That code didn’t work. It may have expired — ask for a new one.';

  @override
  String get introShopTitle => 'Walk the shop once';

  @override
  String get introShopBody =>
      'Add items the way you say them — “2 kg potatoes”. In the shop your list is sorted by aisle, so nothing sends you back.';

  @override
  String get introCookTitle => 'Plan meals, then cook them';

  @override
  String get introCookBody =>
      'Put a meal on a list, save its recipe from any site, and cook from it step by step, with timers.';

  @override
  String get introShareTitle => 'Share a list';

  @override
  String get introShareBody =>
      'Send a code or a link. You both see and tick the same list, live.';

  @override
  String get introSkip => 'Skip';

  @override
  String get introNext => 'Next';

  @override
  String get introStart => 'Get started';

  @override
  String get settingsShowIntro => 'Show the tour again';

  @override
  String get spendingTitle => 'Spending';

  @override
  String get spendingThisMonth => 'This month';

  @override
  String spendingLastMonth(String amount) {
    return 'Last month: $amount';
  }

  @override
  String get spendingByList => 'By list';

  @override
  String get spendingTopItems => 'Most spent on';

  @override
  String spendingTimes(int count) {
    return '$count times';
  }

  @override
  String spendingUnpriced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count items bought this month have no price, so they aren’t counted.',
      one: '1 item bought this month has no price, so it isn’t counted.',
    );
    return '$_temp0 Add a price from an item’s menu.';
  }

  @override
  String get spendingEmptyTitle => 'Nothing to add up yet';

  @override
  String get spendingEmptyMessage =>
      'Give items a price from their menu and tick them as you buy them. What you spend shows up here, month by month.';

  @override
  String get planShopWeek => 'Shop for the week';

  @override
  String get planShopWeekShort => 'Shop week';

  @override
  String get planShopWeekPick => 'Which list should it all go on?';

  @override
  String get planShopWeekNothing => 'Nothing is planned for the next 7 days.';

  @override
  String planShopWeekAllThere(String list) {
    return 'Everything this week’s meals need is already on $list.';
  }

  @override
  String get planShopWeekTitle => 'This week’s meals need';

  @override
  String get planShopWeekFromRecipe => 'from the recipe';

  @override
  String planShopWeekAdded(int count, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count items',
      one: 'Added 1 item',
    );
    return '$_temp0 to $list';
  }

  @override
  String get pantryTitle => 'At home';

  @override
  String get pantryNote => 'Left off recipe imports and the week’s shop';

  @override
  String pantryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things at home',
      one: '1 thing at home',
      zero: 'Nothing yet',
    );
    return '$_temp0';
  }

  @override
  String get pantryAddHint => 'Something you have — e.g. olive oil';

  @override
  String get pantryEmptyMessage =>
      'Add what you keep in the cupboard. Recipe imports and the week’s shop leave these off, so you don’t buy them twice.';

  @override
  String get itemAtHome => 'I have this at home';

  @override
  String itemAtHomeDone(String name) {
    return '$name is at home — recipe imports will leave it off';
  }

  @override
  String get settingsYourName => 'Your name';

  @override
  String get settingsYourNameSubtitle => 'Shown to people you share lists with';

  @override
  String get settingsYourNameNotSet => 'Not set';

  @override
  String get nameAskTitle => 'What should others see you as?';

  @override
  String get nameHint => 'e.g. Anna';

  @override
  String changedBy(String name) {
    return 'by $name';
  }

  @override
  String get someone => 'Someone';

  @override
  String syncNews(String who, int count, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$who changed $_temp0 in $list';
  }

  @override
  String joinConfirmMessage(String code) {
    return 'Join the shared list with code $code? You’ll both see and change the same list.';
  }

  @override
  String joined(String name) {
    return 'Joined “$name”';
  }

  @override
  String get listShared => 'Shared';

  @override
  String get listsDeleteSharedMessage =>
      'This list is shared. Deleting it here also takes it out of sharing; the others keep their own copy.';

  @override
  String shareListSubject(String name) {
    return 'Shopping list: $name';
  }

  @override
  String get shareNothing => 'Nothing to share yet.';

  @override
  String get staplesTitle => 'Staples';

  @override
  String get itemMarkStaple => 'Mark as a staple';

  @override
  String get itemUnmarkStaple => 'Not a staple';

  @override
  String get staplesRestock => 'Restock staples';

  @override
  String get staplesNone =>
      'No staples yet. Mark something you buy every week and it will be offered here.';

  @override
  String staplesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count staples',
      one: 'Added 1 staple',
    );
    return '$_temp0';
  }

  @override
  String get staplesAllPresent => 'Every staple is already on the list.';

  @override
  String get navRecipes => 'Recipes';

  @override
  String get libraryEmptyTitle => 'No saved recipes yet';

  @override
  String get libraryEmptyMessage =>
      'Recipes you put on a meal or save from a search collect here — and stay here when the meal is done.';

  @override
  String libraryUsedIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'On $count meals',
      one: 'On 1 meal',
      zero: 'Not on any meal',
    );
    return '$_temp0';
  }

  @override
  String get libraryAddToMeal => 'Add to a meal';

  @override
  String get libraryPickMeal => 'Which meal?';

  @override
  String get libraryNoMeals => 'Create a meal in one of your lists first.';

  @override
  String libraryAdded(String meal) {
    return 'Added to $meal';
  }

  @override
  String get libraryDeleteForGood => 'Delete for good';

  @override
  String get libraryDeleteTitle => 'Delete this recipe for good?';

  @override
  String get libraryDeleteMessage =>
      'It is also taken off every meal that uses it. Ingredients already imported stay on your lists.';

  @override
  String get libraryDeleted => 'Recipe deleted';

  @override
  String get librarySearchHint => 'Search by name or ingredient';

  @override
  String libraryNoMatch(String query) {
    return 'No recipe matches “$query”.';
  }

  @override
  String get libraryAddLink => 'Save a link';

  @override
  String get libraryLinkTitle => 'Title (optional)';

  @override
  String get libraryLinkUrl => 'Recipe or YouTube link';

  @override
  String get libraryLinkInvalid => 'That does not look like a web link.';

  @override
  String get librarySave => 'Save to recipes';

  @override
  String get librarySaved => 'Saved to your recipes';

  @override
  String get mealFromLibrary => 'From your recipes';

  @override
  String get mealFromLibraryNone =>
      'No saved recipes to add — every one is already on this meal, or there are none yet.';

  @override
  String get recipeDetachTitle => 'Take this recipe off the meal?';

  @override
  String get recipeDetachMessage =>
      'It stays in your recipes, and ingredients already imported stay on the list.';

  @override
  String get recipeDetached => 'Taken off this meal';

  @override
  String get importReading => 'Reading the recipe…';

  @override
  String get importNoneFound => 'No ingredients found.';

  @override
  String get importPageUnreadable => 'That page could not be read.';

  @override
  String get importUnreachable =>
      'Could not reach the importer. Check your connection.';

  @override
  String importAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count ingredients.',
      one: 'Added 1 ingredient.',
    );
    return '$_temp0';
  }

  @override
  String get importTitleDefault => 'Ingredients';

  @override
  String get importPick => 'Pick what to add to this meal.';

  @override
  String get importSelectAll => 'Select all';

  @override
  String get importClearAll => 'Clear all';

  @override
  String importAddCount(int count) {
    return 'Add $count';
  }

  @override
  String get cookModeStart => 'Cook';

  @override
  String get cookModeIngredients => 'Ingredients';

  @override
  String cookModeStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get cookModeGetReady => 'Get everything ready';

  @override
  String cookModeServings(String servings) {
    return 'Serves $servings';
  }

  @override
  String cookModeMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get cookModeNext => 'Next step';

  @override
  String get cookModeBack => 'Back';

  @override
  String get cookModeStartCooking => 'Start cooking';

  @override
  String get cookModeDone => 'Done';

  @override
  String cookModeTimerStart(String label) {
    return '$label timer';
  }

  @override
  String cookModeTimerUp(String label) {
    return 'Time\'s up · $label';
  }

  @override
  String get cookModeTimerStop => 'Stop timer';

  @override
  String get cookModeNoSteps =>
      'This page doesn\'t list its method in a form the app can read. The ingredients are here; open the page for the steps.';

  @override
  String get cookModeUnavailableTitle => 'Couldn\'t read this recipe';

  @override
  String get cookModeUnavailableMessage =>
      'Cooking mode needs the page\'s recipe data, and this page didn\'t provide it. You can still open the page itself.';

  @override
  String get cookModeOpenPage => 'Open the page';

  @override
  String get cookModeOfflineTitle => 'No connection';

  @override
  String get cookModeOfflineMessage =>
      'This recipe hasn\'t been opened on this phone yet, so it needs the internet once. After that it works offline.';

  @override
  String shareAddItemsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count items to…',
      one: 'Add 1 item to…',
    );
    return '$_temp0';
  }

  @override
  String shareItemsAdded(int count, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count items to $list',
      one: 'Added 1 item to $list',
    );
    return '$_temp0';
  }

  @override
  String get shareOpenList => 'Open';

  @override
  String get shareNoLists =>
      'Create a list first, then share to ShopCook again.';

  @override
  String get shareNothingUsable =>
      'There was nothing in that share ShopCook could use.';

  @override
  String get scanTooltip => 'Scan a barcode';

  @override
  String get scanTitle => 'Scan a product';

  @override
  String get scanHint => 'Point the camera at the barcode on the pack.';

  @override
  String get scanTorch => 'Torch';

  @override
  String get scanNoPermission =>
      'ShopCook needs the camera to scan. Allow it in the phone’s settings for ShopCook.';

  @override
  String get scanUnavailable => 'The camera could not be started.';

  @override
  String get scanUnknown =>
      'Unknown product. Type its name and it will be remembered for next time.';

  @override
  String scanAdded(String name) {
    return 'Added $name';
  }

  @override
  String get voiceTooltip => 'Add by voice';

  @override
  String get voiceTitle => 'Say what you need';

  @override
  String get voiceHint =>
      'For example: “milk, two kilos of potatoes and eggs”. Tap the microphone when you’re done.';

  @override
  String get voiceListening => 'Listening…';

  @override
  String get voiceUnavailable =>
      'Speech recognition isn’t available. Check that ShopCook may use the microphone and that the phone has a voice input service.';

  @override
  String get voiceConfirmTitle => 'Add these?';

  @override
  String voiceAddCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count items',
      one: 'Add 1 item',
    );
    return '$_temp0';
  }

  @override
  String voiceAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count items',
      one: 'Added 1 item',
    );
    return '$_temp0';
  }

  @override
  String widgetSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count left to buy',
      one: '1 left to buy',
      zero: 'All bought',
    );
    return '$_temp0';
  }

  @override
  String widgetMore(int count) {
    return '+ $count more';
  }

  @override
  String get widgetNoLists => 'No lists yet. Tap to create one.';

  @override
  String get widgetAllDone => 'Nothing left to buy. Tap to open the list.';

  @override
  String cookModeServingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servings',
      one: '1 serving',
    );
    return '$_temp0';
  }

  @override
  String cookModeAmounts(String factor) {
    return 'Amounts $factor';
  }

  @override
  String get cookModeFewer => 'Less';

  @override
  String get cookModeMore => 'More';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsDeleteAccountTitle => 'Delete your account?';

  @override
  String get settingsDeleteAccountMessage =>
      'This deletes your ShopCook account and everything saved under it (lists, meals and recipes), on this phone and on the server. It cannot be undone.';

  @override
  String get settingsDeleteAccountConfirm => 'Delete for good';

  @override
  String get settingsDeleteFailed =>
      'The account could not be deleted. Check the connection and try again.';

  @override
  String get settingsAccountDeleted => 'Your account has been deleted.';

  @override
  String get timerChannelRunning => 'Running timers';

  @override
  String get timerChannelDone => 'Cooking timers';

  @override
  String get timerDoneTitle => 'Time\'s up';

  @override
  String get timerExactTitle => 'Ring on the minute?';

  @override
  String get timerExactMessage =>
      'With the phone locked, Android can hold a timer back for a few minutes. Allow “Alarms & reminders” for ShopCook on the next screen and timers ring exactly on time.';

  @override
  String get timerExactAllow => 'Open settings';

  @override
  String get mealFromPhoto => 'From a photo';

  @override
  String get photoImportTitle => 'Ingredients from a photo';

  @override
  String get photoImportCamera => 'Take a photo of the recipe';

  @override
  String get photoImportGallery => 'Choose a photo';

  @override
  String get photoImportNoCamera => 'The camera could not be opened.';

  @override
  String get photoImportNoneFound =>
      'No ingredient list found in that photo. Try again with the list sharp and in view.';

  @override
  String get useBySet => 'Add a use-by date';

  @override
  String get useByChange => 'Change the use-by date';

  @override
  String get useByClear => 'Remove the use-by date';

  @override
  String get useByPickerTitle => 'Use by';

  @override
  String get useByToday => 'Use by today';

  @override
  String get useByTomorrow => 'Use by tomorrow';

  @override
  String get useByPast => 'Past its use-by date';

  @override
  String useByOn(String day) {
    return 'Use by $day';
  }

  @override
  String get useByChannel => 'Use-by reminders';

  @override
  String useByReminderTitle(String name) {
    return '$name should be used by tomorrow';
  }

  @override
  String get useByReminderBody => 'Tap for recipe ideas that use it up.';

  @override
  String get pantryDatesHint =>
      'Tap something to give it a use-by date. You get a reminder the morning before.';

  @override
  String get navShop => 'Shop';

  @override
  String get heroStartShopping => 'Start shopping';

  @override
  String get heroOpenList => 'Open list';

  @override
  String get quickAddHint =>
      'Tap to add. Things you buy from this aisle come first.';

  @override
  String homeGreeting(String name) {
    return 'Hi, $name';
  }

  @override
  String get homeGreetingNoName => 'Hi there';

  @override
  String get homeAddHint => 'Add a product…';

  @override
  String get homeAisles => 'Aisles';

  @override
  String homeToBuy(int count) {
    return 'To buy · $count';
  }

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeYourLists => 'Your lists';

  @override
  String heroItemsLeft(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'all picked',
    );
    return '$name: $_temp0';
  }

  @override
  String get homeMoreAisles => 'More';

  @override
  String get libraryImportTitle => 'Save from YouTube or any site';

  @override
  String get libraryImportSubtitle =>
      'Its ingredients go straight onto your list';

  @override
  String get libraryPasteLink => 'Paste a link';

  @override
  String get libraryImportAction => 'Save';

  @override
  String libraryFilterAll(int count) {
    return 'All · $count';
  }

  @override
  String libraryFilterInMeal(int count) {
    return 'In a meal · $count';
  }

  @override
  String libraryFilterNoMeal(int count) {
    return 'No meal · $count';
  }

  @override
  String libraryBadgeMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count meals',
      one: 'In 1 meal',
      zero: 'No meal',
    );
    return '$_temp0';
  }

  @override
  String get mealScreenTitle => 'Meal';

  @override
  String mealIngredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredients',
      one: '1 ingredient',
    );
    return '$_temp0';
  }

  @override
  String mealPlannedBadge(String day) {
    return 'Planned: $day';
  }

  @override
  String get mealTickWhatYouHave =>
      'Tick what you already have — the rest goes on the list';

  @override
  String get settingsEdit => 'Edit';

  @override
  String get settingsAisleOrderSubtitle => 'Sort them like your own shop';

  @override
  String get loginHeadline1 => 'Shop smart.';

  @override
  String get loginHeadline2 => 'Cook happy.';

  @override
  String get navHome => 'Home';

  @override
  String get homeNextShop => 'Next shop';

  @override
  String get homeTonight => 'Tonight';

  @override
  String get homeCook => 'Cook';

  @override
  String get homeGoodMorning => 'Good morning';

  @override
  String get homeGoodAfternoon => 'Good afternoon';

  @override
  String get homeGoodEvening => 'Good evening';

  @override
  String homeShopAisles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aisles',
      one: '1 aisle',
    );
    return '$_temp0';
  }

  @override
  String homeShopMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meals',
      one: '1 meal',
    );
    return '$_temp0';
  }

  @override
  String get shoppingTitle => 'Shopping';

  @override
  String shopLeftCount(int count) {
    return '$count left';
  }

  @override
  String shopFindCount(int count) {
    return '$count to find';
  }

  @override
  String shopBasketTotal(int total) {
    return 'of $total in the basket';
  }

  @override
  String get listGroupAisle => 'By aisle';

  @override
  String get listGroupMeal => 'By meal';

  @override
  String get listGroupName => 'A–Z';

  @override
  String listSharedWith(String name) {
    return 'Shared with $name';
  }

  @override
  String get planThisWeek => 'This week';

  @override
  String get pantryDescription =>
      'What’s already in your kitchen. Tap a thing to set a use-by date.';

  @override
  String get pantryUseSoon => 'Use soon';

  @override
  String get pantryCookWithThese => 'Cook with these';

  @override
  String get settingsPreferences => 'Preferences';

  @override
  String get settingsReminders => 'Reminders';

  @override
  String get authWelcome => 'Welcome back';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authResetSent =>
      'If there’s an account for that email, a reset link is on its way.';

  @override
  String get authUseLocally => 'Use on this phone only';

  @override
  String get authOr => 'or';

  @override
  String get introHaveAccount => 'I already have an account';

  @override
  String get introExampleItem => '2 kg potatoes';

  @override
  String get introExampleAisle => 'Produce · aisle 1';

  @override
  String get mealOnList => 'On list';

  @override
  String get cookModeVoiceHint => 'Tap to say “next” or “back”';

  @override
  String get authSharingRequiresAccount => 'Sign in to share or join lists.';

  @override
  String get authResetTitle => 'Choose a new password';

  @override
  String get authResetSave => 'Save password';

  @override
  String get settingsEnableReminders => 'Allow notifications';

  @override
  String get activeListBadge => 'Active list';

  @override
  String activeListProgress(int checked, int total, int aisles) {
    String _temp0 = intl.Intl.pluralLogic(
      aisles,
      locale: localeName,
      other: '$aisles aisles left',
      one: '1 aisle left',
      zero: 'all done',
    );
    return '$checked of $total items · $_temp0';
  }

  @override
  String get homeAddByAisle => 'Add by aisle';

  @override
  String get homeAllAisles => 'All';

  @override
  String get homeLessAisles => 'Less';

  @override
  String get homeOpenAction => 'Open';

  @override
  String listCardSharedWith(String names) {
    return 'Shared with $names';
  }

  @override
  String get listCardAllBought => 'All bought';

  @override
  String listDetailProgress(int checked, int total) {
    return '$checked of $total';
  }

  @override
  String listDetailMealIngredientsInList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredients in this list',
      one: '1 ingredient in this list',
    );
    return '$_temp0';
  }

  @override
  String listDetailForMeal(String meal) {
    return 'For: $meal';
  }

  @override
  String get listDetailFrequentlyBought => 'Frequently bought';

  @override
  String get listDetailInCart => 'In the cart';

  @override
  String get listDetailListActions => 'List options';

  @override
  String librarySubtitle(int saved, int planned) {
    return '$saved saved · $planned in plan';
  }

  @override
  String get librarySourceSites => 'Websites';

  @override
  String get librarySourceSiteShort => 'Website';

  @override
  String get libraryFilterAllLabel => 'All';

  @override
  String get libraryFilterInPlanLabel => 'In plan';

  @override
  String get libraryFilterNotInPlanLabel => 'Not in plan';

  @override
  String get libraryAddToPlan => 'Add to plan';

  @override
  String get libraryInPlan => 'In plan';

  @override
  String libraryInPlanDay(String day) {
    return 'In plan · $day';
  }

  @override
  String libraryServingsShort(String count) {
    return '$count srv.';
  }

  @override
  String get recipeWatchVideo => 'Watch video';

  @override
  String get recipeOpenSource => 'Open recipe';

  @override
  String get recipeStatTime => 'Time';

  @override
  String get recipeStatServings => 'Servings';

  @override
  String get recipeStatSteps => 'Steps';

  @override
  String recipeTabIngredients(int count) {
    return 'Ingredients · $count';
  }

  @override
  String recipeTabSteps(int count) {
    return 'Preparation · $count';
  }

  @override
  String get recipeServingsTitle => 'Servings';

  @override
  String get recipeServingsHint => 'Amounts recalculate automatically';

  @override
  String recipeAlreadyInList(String list) {
    return 'Already in “$list”';
  }

  @override
  String get recipeHaveAtHome => 'Have at home';

  @override
  String recipeAddItemsToList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count items to list',
      one: 'Add 1 item to list',
    );
    return '$_temp0';
  }

  @override
  String get recipeAllInList => 'All ingredients are in your list';

  @override
  String get recipeShareTooltip => 'Share recipe';

  @override
  String get recipeStepsEmpty =>
      'Open the original recipe to read the preparation steps.';

  @override
  String planSummaryHeader(int meals, int ingredients) {
    String _temp0 = intl.Intl.pluralLogic(
      meals,
      locale: localeName,
      other: '$meals meals',
      one: '1 meal',
    );
    String _temp1 = intl.Intl.pluralLogic(
      ingredients,
      locale: localeName,
      other: '$ingredients ingredients',
      one: '1 ingredient',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String planSummaryMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missing from list',
      one: '1 missing from list',
      zero: 'All in your list',
    );
    return '$_temp0';
  }

  @override
  String get planAddMealSlot => 'Add meal';

  @override
  String get planSlotMeal => 'Meal';

  @override
  String get shopTitle => 'Shopping';

  @override
  String get shopScreenAwake => 'Screen awake';

  @override
  String shopOfTotalInCart(int total) {
    return 'of $total in cart';
  }

  @override
  String get shopAisleHint => 'Ordered by store route · Swipe → to check';

  @override
  String get shopHereNow => 'You\'re here';

  @override
  String get shopFinishAction => 'Finish shopping';

  @override
  String shopFinishRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items left — kept for next time',
      one: '1 item left — kept for next time',
    );
    return '$_temp0';
  }

  @override
  String get shopFinishAllDone => 'All items are in the cart';

  @override
  String get menuContinue => 'Continue';

  @override
  String menuStep(int step) {
    return 'Step $step of 6';
  }

  @override
  String get menuBudgetTitle => 'Who are we\ncooking for';

  @override
  String get menuBudgetIntro =>
      'Set a weekly budget and how many people eat. Recipes and the shopping list are sized to match.';

  @override
  String get menuBudget => 'Weekly budget';

  @override
  String get menuBudgetHint => 'Covers groceries for all 21 meals';

  @override
  String get menuBudgetInvalid => 'Enter a weekly budget greater than zero.';

  @override
  String get menuPeople => 'People eating';

  @override
  String get menuPortions => 'Adult portions';

  @override
  String menuPerDay(String amount) {
    return 'About $amount per person a day';
  }

  @override
  String get menuFewerPeople => 'Fewer people';

  @override
  String get menuMorePeople => 'More people';

  @override
  String get menuCuisinesTitle => 'Pick the kitchens\nyou love most';

  @override
  String menuCuisinesIntro(int count) {
    return 'Choose up to five. Selected: $count.';
  }

  @override
  String get menuExclusionsTitle => 'Anything you\nwould rather skip';

  @override
  String get menuExclusionsIntro =>
      'We leave these out of the menu. Add ingredients you avoid here.';

  @override
  String get menuSearchProducts => 'Search products';

  @override
  String get menuSearchPlaceholder => 'Mushrooms, coriander…';

  @override
  String get menuSkipped => 'Skipped';

  @override
  String get menuSuggestions => 'Often skipped';

  @override
  String menuAddExclusion(String product) {
    return 'Skip $product';
  }

  @override
  String get menuAppliancesTitle => 'What is in\nyour kitchen';

  @override
  String get menuAppliancesIntro => 'We only suggest recipes you can cook.';

  @override
  String get menuStoresTitle => 'Where do you\nusually shop';

  @override
  String get menuStoresIntro =>
      'Pick up to three. We use reference prices for these stores.';

  @override
  String get menuReferencePrices => 'Reference prices';

  @override
  String get menuEstimateNotice =>
      'Prices are planning estimates, and can differ at checkout.';

  @override
  String menuReferenceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reference discounts',
      one: '1 reference discount',
    );
    return '$_temp0';
  }

  @override
  String get menuReviewTitle => 'Ready to plan\nyour week';

  @override
  String get menuReviewIntro =>
      'Check the details. You can change any of them later.';

  @override
  String get menuBudgetLabel => 'Budget';

  @override
  String get menuPeopleLabel => 'People';

  @override
  String get menuCuisinesLabel => 'Cuisines';

  @override
  String get menuExclusionsLabel => 'Skipping';

  @override
  String get menuAppliancesLabel => 'Appliances';

  @override
  String get menuStoresLabel => 'Stores';

  @override
  String get menuNoSelection => 'None selected';

  @override
  String menuWeeklyAmount(String amount) {
    return '$amount a week';
  }

  @override
  String menuAdultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adults',
      one: '1 adult',
    );
    return '$_temp0';
  }

  @override
  String menuPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String get menuBuild => 'Build my week';

  @override
  String get menuBuilding => 'Building your week';

  @override
  String get menuBuildingTitle => 'Cooking up\nyour week';

  @override
  String menuBuildingIntro(String amount) {
    return 'Matching 21 meals to your $amount budget and selected appliances.';
  }

  @override
  String get menuBuildingCuisines => 'Checking cuisine preferences';

  @override
  String get menuBuildingExclusions => 'Checking skipped products';

  @override
  String get menuBuildingCost => 'Balancing cost across the week';

  @override
  String get menuBudgetErrorTitle => 'This budget is\ntoo tight for 21 meals';

  @override
  String menuBudgetErrorIntro(String people, String amount) {
    return 'With your choices, the least expensive menu for $people costs about $amount a week.';
  }

  @override
  String get menuChoicesErrorTitle => 'We need more\nrecipe options';

  @override
  String get menuChoicesErrorIntro =>
      'The available recipes don\'t cover breakfast, lunch and dinner with these choices.';

  @override
  String get menuWaysToFit => 'Ways to make it fit';

  @override
  String menuRaiseBudget(String amount) {
    return 'Raise the budget to $amount or more';
  }

  @override
  String get menuUseAppliances => 'Add any cooking appliances you can use';

  @override
  String get menuReviewExclusions => 'Review the products you chose to skip';

  @override
  String menuSetBudget(String amount) {
    return 'Set budget to $amount';
  }

  @override
  String get menuChangeChoices => 'Change my choices';

  @override
  String get menuEmptyTitle => 'Plan your first\nweek of meals';

  @override
  String get menuEmptyIntro =>
      'Tell us your budget, who eats and what you like. We plan breakfast, lunch and dinner for seven days.';

  @override
  String get menuFeatureBudget => 'Stays within your budget';

  @override
  String get menuFeatureBudgetInfo => 'Estimated prices for selected shops';

  @override
  String get menuFeatureSkip => 'Skips what you do not eat';

  @override
  String get menuFeatureSkipInfo => 'Uses the ingredients you choose';

  @override
  String get menuFeatureList => 'One shopping list';

  @override
  String get menuFeatureListInfo => 'Every ingredient, grouped by store';

  @override
  String get menuStart => 'Start planning';

  @override
  String get menuManual => 'Plan meals manually';

  @override
  String get menuYourWeek => 'Your week';

  @override
  String get menuOverview => 'Week at a glance';

  @override
  String get menuRebuild => 'Rebuild week';

  @override
  String menuBudgetSummary(String cost, String budget) {
    return '$cost of $budget';
  }

  @override
  String menuBudgetLeft(String amount) {
    return '$amount left';
  }

  @override
  String menuMealCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meals',
      one: '1 meal',
    );
    return '$_temp0';
  }

  @override
  String menuServings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servings',
      one: '1 serving',
    );
    return '$_temp0';
  }

  @override
  String menuOffersSummary(String amount) {
    return 'Estimated savings of $amount on this menu';
  }

  @override
  String get menuOfferTitle => 'This week’s offers';

  @override
  String get menuStoreOffers => 'Store offers';

  @override
  String get menuAllStores => 'All stores';

  @override
  String get menuForMenu => 'For your menu';

  @override
  String menuSaveAmount(String amount) {
    return 'Save $amount';
  }

  @override
  String get menuOfferEmpty =>
      'There are no reference discounts for this menu and store.';

  @override
  String menuForDishes(String dishes) {
    return 'For $dishes';
  }

  @override
  String get menuShopping => 'Shopping';

  @override
  String get menuShoppingTitle => 'Shopping list';

  @override
  String get menuShoppingEmpty =>
      'Build your weekly menu to see the shopping list.';

  @override
  String menuShoppingFromStores(String amount, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stores',
      one: '1 store',
    );
    return '$amount in $_temp0';
  }

  @override
  String get menuAnyStore => 'Any store';

  @override
  String menuItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get menuOfferBadge => 'Offer';

  @override
  String menuGrams(String amount) {
    return '$amount g';
  }

  @override
  String menuKilograms(String amount) {
    return '$amount kg';
  }

  @override
  String menuPieces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces',
      one: '1 piece',
    );
    return '$_temp0';
  }

  @override
  String get menuSaveError => 'Could not save your weekly menu. Try again.';

  @override
  String get menuDishMethod => 'Method';

  @override
  String get menuAuthWelcomeSubtitle =>
      'Sign in to see your weekly menu and shopping list.';

  @override
  String get menuAuthRegisterSubtitle =>
      'Create an account to share shopping lists with others.';

  @override
  String get menuAuthName => 'Name';

  @override
  String get menuAuthNameMissing => 'Enter your name.';

  @override
  String get menuAuthPrivacy => 'Privacy policy';

  @override
  String menuAuthPasswordMeter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count characters',
      one: '1 character',
    );
    return '$_temp0';
  }
}
