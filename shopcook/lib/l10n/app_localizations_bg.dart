// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bulgarian (`bg`).
class AppLocalizationsBg extends AppLocalizations {
  AppLocalizationsBg([String locale = 'bg']) : super(locale);

  @override
  String get appTitle => 'ShopCook';

  @override
  String get appTagline => 'Пазарувай за седмицата, готви каквото си планирал.';

  @override
  String get actionCancel => 'Отказ';

  @override
  String get actionSave => 'Запази';

  @override
  String get actionCreate => 'Създай';

  @override
  String get actionDelete => 'Изтрий';

  @override
  String get actionRemove => 'Премахни';

  @override
  String get actionAdd => 'Добави';

  @override
  String get actionRename => 'Преименувай';

  @override
  String get actionUndo => 'Върни';

  @override
  String get actionConfirm => 'Потвърди';

  @override
  String get actionTryAgain => 'Опитай отново';

  @override
  String get errorGeneric => 'Нещо се обърка';

  @override
  String get navLists => 'Списъци';

  @override
  String get navPlan => 'План';

  @override
  String get navSettings => 'Настройки';

  @override
  String get listsLoadError => 'Списъците не се заредиха';

  @override
  String get listsLoadErrorDetail =>
      'Списъците се пазят на това устройство, така че това обикновено е временно.';

  @override
  String get listsEmptyTitle => 'Още няма списъци';

  @override
  String get listsEmptyMessage =>
      'Списъкът събира ястията, които ще готвиш, и всичко, което трябва да купиш за тях.';

  @override
  String get listsEmptyAction => 'Създай списък';

  @override
  String get listsNewTitle => 'Нов списък';

  @override
  String get listsNewHint => 'напр. Седмично пазаруване';

  @override
  String get listsRenameTitle => 'Преименувай списъка';

  @override
  String get listsDuplicate => 'Дублирай';

  @override
  String get listsDuplicateSubtitle => 'Ястия и продукти, всички без отметка';

  @override
  String get listsDuplicateTitle => 'Дублиране на списък';

  @override
  String listsCopyName(String name) {
    return '$name (копие)';
  }

  @override
  String listsDuplicated(String name) {
    return 'Създаден е „$name“';
  }

  @override
  String listsDeleteTitle(String name) {
    return 'Да изтрия ли „$name“?';
  }

  @override
  String get listsDeleteMessage =>
      'Това ще премахне и ястията, продуктите и рецептите в него. Можеш да върнеш действието веднага след това.';

  @override
  String listsDeleted(String name) {
    return '„$name“ е изтрит';
  }

  @override
  String get listCardEmpty =>
      'Празен — отвори го, за да добавиш ястия и продукти.';

  @override
  String get listCardAllPicked => 'Всичко е взето';

  @override
  String listCardLeftToBuy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Остават $count за купуване',
      one: 'Остава 1 за купуване',
    );
    return '$_temp0';
  }

  @override
  String get listDetailShoppingMode => 'Режим пазаруване';

  @override
  String get listDetailMealsError => 'Ястията не се заредиха';

  @override
  String get listDetailOtherItems => 'Други продукти';

  @override
  String get listDetailItemsError => 'Продуктите не се заредиха';

  @override
  String get listDetailUnassignedNote =>
      'Всичко, което добавиш без да избереш ястие, идва тук — млякото и препаратът за чинии.';

  @override
  String get listDetailComposerHint => 'Добави — напр. „2 кг картофи“';

  @override
  String get mealNewTitle => 'Ново ястие';

  @override
  String get mealNewHint => 'напр. Спагети болонезе';

  @override
  String get mealRenameTitle => 'Преименувай ястието';

  @override
  String get mealDelete => 'Изтрий ястието';

  @override
  String mealDeleted(String name) {
    return '„$name“ е изтрито';
  }

  @override
  String get mealActions => 'Действия с ястието';

  @override
  String get mealMarkCooked => 'Отбележи като сготвено';

  @override
  String get mealUnmarkCooked => 'Още не е сготвено';

  @override
  String mealCooked(String name) {
    return '„$name“ е сготвено. Добър апетит!';
  }

  @override
  String get planRecentlyCooked => 'Наскоро сготвени';

  @override
  String planCookedOn(String date) {
    return 'Сготвено: $date';
  }

  @override
  String get mealCardNoIngredients =>
      'Още няма съставки — отвори го, за да добавиш или да намериш рецепта.';

  @override
  String get itemActions => 'Действия с продукта';

  @override
  String get itemEdit => 'Редактирай';

  @override
  String get itemEditTitle => 'Редактиране на продукт';

  @override
  String get itemEditHint => 'напр. 2 кг картофи';

  @override
  String get listClearTicked => 'Изчисти отметнатите';

  @override
  String listClearedTicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Изчистени са $count отметнати продукта',
      one: 'Изчистен е 1 отметнат продукт',
    );
    return '$_temp0';
  }

  @override
  String get itemFindRecipes => 'Намери рецепти';

  @override
  String get itemFindRecipesFromList => 'Какво да сготвя с това?';

  @override
  String get itemFindRecipesFromMeal => 'Какво друго да сготвя с това?';

  @override
  String get itemMoveToMeal => 'Премести в ястие';

  @override
  String itemRemoved(String name) {
    return '$name е премахнат';
  }

  @override
  String get itemMoveNeedsMeal =>
      'Първо създай ястие, после премести продукти в него.';

  @override
  String itemMoveTitle(String name) {
    return 'Премести „$name“ в';
  }

  @override
  String get mealPlanDay => 'Планирай ден за това ястие';

  @override
  String mealPlannedFor(String date) {
    return 'Планирано за $date';
  }

  @override
  String get mealFindRecipe => 'Намери рецепта';

  @override
  String get mealIngredients => 'Съставки';

  @override
  String get mealIngredientsError => 'Съставките не се заредиха';

  @override
  String get mealIngredientsEmpty =>
      'Още няма съставки. Добави ги на ръка или намери рецепта и внеси продуктите от нея наведнъж.';

  @override
  String get mealComposerHint => 'Добави съставка';

  @override
  String get mealRecipe => 'Рецепта';

  @override
  String get mealRecipeError => 'Рецептата не се зареди';

  @override
  String get mealRecipeEmpty =>
      'Още няма прикачена рецепта. Намери една и съставките от нея ще се внесат направо в ястието.';

  @override
  String get mealMoveDay => 'Премести на друг ден';

  @override
  String get mealGiveDay => 'Определи ден';

  @override
  String get mealClearDay => 'Извади от плана';

  @override
  String mealCookOn(String name) {
    return 'Готвене на $name на';
  }

  @override
  String get recipeSourceVideo => 'YouTube';

  @override
  String get recipeSourceWeb => 'Рецепта от сайт';

  @override
  String get recipeImport => 'Внеси съставките';

  @override
  String get recipeRemoveTooltip => 'Премахни рецептата';

  @override
  String get recipeRemoveTitle => 'Да премахна ли рецептата?';

  @override
  String get recipeRemoveMessage =>
      'Вече внесените съставки остават в списъка.';

  @override
  String get planError => 'Планът не се зареди';

  @override
  String get planEmptyTitle => 'Още няма нищо планирано';

  @override
  String get planEmptyMessage =>
      'Създай ястие в някой списък, после му определи ден тук. Съставките му идват с него.';

  @override
  String get planEmptyAction => 'Към списъците';

  @override
  String get planUnplanned => 'Още непланирани';

  @override
  String get planToday => 'Днес';

  @override
  String get planAddForDay => 'Планирай ястие за този ден';

  @override
  String get planNothing => 'Няма планирано';

  @override
  String planCookOnDay(String date) {
    return 'Готвене на $date';
  }

  @override
  String get planPickMeal => 'Избери ястие, което още няма ден.';

  @override
  String get planNoIngredients => 'Още няма съставки';

  @override
  String planBought(int checked, int total) {
    return '$checked от $total купени';
  }

  @override
  String get shopComposerHint => 'Сети ли се за нещо?';

  @override
  String get shopListError => 'Списъкът не се зареди';

  @override
  String get shopListErrorDetail =>
      'Списъкът се пази на това устройство, така че това обикновено е временно. Опитай отново.';

  @override
  String get shopEmptyTitle => 'Още няма нищо за купуване';

  @override
  String get shopEmptyMessage =>
      'Добави съставки към ястията си и ще се появят тук, подредени по щандове, за да пазаруваш направо отгоре надолу.';

  @override
  String get shopEmptyAction => 'Добави съставки';

  @override
  String get shopInBasket => 'В кошницата';

  @override
  String get shopNoneYet => 'Още нищо в кошницата';

  @override
  String get shopAllAccountedFor => 'Всичко е налице';

  @override
  String shopStillToFind(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Още $count за намиране',
      one: 'Остава още едно — почти готово',
    );
    return '$_temp0';
  }

  @override
  String shopPickedOf(int total) {
    return 'от $total взети';
  }

  @override
  String get shopDoneTitle => 'Пазаруването е готово';

  @override
  String shopDoneMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Всички $count продукта са в кошницата. Време е за готвене.',
      one: 'Единственото нещо от списъка е в кошницата.',
    );
    return '$_temp0';
  }

  @override
  String progressPickedUp(int done, int total) {
    return '$done от $total в кошницата';
  }

  @override
  String get composerAdd => 'Добави';

  @override
  String composerMergedAmount(String name, String amount) {
    return '$name вече е $amount';
  }

  @override
  String composerMergedPlain(String name) {
    return 'Вече е в списъка — $name';
  }

  @override
  String get authEmail => 'Имейл';

  @override
  String get authPassword => 'Парола';

  @override
  String get authConfirmPassword => 'Потвърди паролата';

  @override
  String get authShowPassword => 'Покажи паролата';

  @override
  String get authHidePassword => 'Скрий паролата';

  @override
  String get authEnterEmail => 'Въведи имейла си';

  @override
  String get authInvalidEmail => 'Това не изглежда като имейл';

  @override
  String get authEnterPassword => 'Въведи паролата си';

  @override
  String get authChoosePassword => 'Избери парола';

  @override
  String authPasswordTooShort(int count) {
    return 'Използвай поне $count знака';
  }

  @override
  String get authPasswordsDiffer => 'Паролите не съвпадат';

  @override
  String get authNetworkError => 'Сървърът е недостъпен. Провери връзката си.';

  @override
  String get authCheckInbox =>
      'Профилът е създаден. Провери пощата си, за да потвърдиш имейла, после влез.';

  @override
  String get loginTitle => 'Добре дошъл отново';

  @override
  String get loginSubtitle => 'Влез, за да стигнеш до списъците си.';

  @override
  String get loginSubmit => 'Вход';

  @override
  String get loginNoAccount => 'Още нямаш профил?';

  @override
  String get loginCreateOne => 'Създай';

  @override
  String get registerTitle => 'Създай профил';

  @override
  String get registerSubtitle =>
      'За да са списъците свързани с теб, а не само с този телефон.';

  @override
  String get registerSubmit => 'Създай профил';

  @override
  String get registerHaveAccount => 'Вече имаш профил?';

  @override
  String get settingsAppearance => 'Изглед';

  @override
  String get themeSystem => 'Като телефона';

  @override
  String get themeSystemSubtitle => 'Следва телефона';

  @override
  String get themeLight => 'Светла';

  @override
  String get themeDark => 'Тъмна';

  @override
  String get settingsLanguage => 'Език';

  @override
  String get languageSystem => 'Като телефона';

  @override
  String get settingsAccount => 'Акаунт';

  @override
  String get settingsSignedIn => 'Влязъл';

  @override
  String get settingsDeviceOnly =>
      'Списъците ти се пазят на този телефон. Списък, който споделиш, се пази и на сървъра на ShopCook, за да го виждат хората, с които го споделяш; нищо друго.';

  @override
  String get settingsSignOut => 'Изход';

  @override
  String get settingsSignOutTitle => 'Да излезеш ли?';

  @override
  String get settingsSignOutMessage => 'Ще трябва да влезеш отново.';

  @override
  String settingsSignOutMessageEmail(String email) {
    return 'Влязъл си като $email. Ще трябва да влезеш отново.';
  }

  @override
  String get settingsAbout => 'Относно';

  @override
  String get categoryProduce => 'Плодове и зеленчуци';

  @override
  String get categoryBakery => 'Хляб и печива';

  @override
  String get categoryMeatAndFish => 'Месо и риба';

  @override
  String get categoryDairyAndEggs => 'Млечни и яйца';

  @override
  String get categoryFrozen => 'Замразени';

  @override
  String get categoryPantry => 'Бакалия';

  @override
  String get categoryDrinks => 'Напитки';

  @override
  String get categoryHousehold => 'Домакински';

  @override
  String get categoryOther => 'Други';

  @override
  String get recipeSearchTitle => 'Намери рецепта';

  @override
  String get recipeSearchHint => 'Търси в YouTube и мрежата';

  @override
  String get recipeAttachManual => 'Прикачи линк на ръка';

  @override
  String get recipeAttachTitle => 'Прикачи линк';

  @override
  String get recipeAttachTitleField => 'Заглавие';

  @override
  String get recipeAttachUrlField => 'YouTube или адрес на рецепта';

  @override
  String get recipeAttachSubmit => 'Прикачи';

  @override
  String get recipeNoResultsTitle => 'Няма резултати';

  @override
  String get recipeNoResultsMessage =>
      'Обикновено това значи, че ключовете за търсене още не са зададени на сървъра. Все пак можеш да поставиш линк сам.';

  @override
  String get recipeNoResultsAction => 'Вместо това прикачи линк';

  @override
  String get recipeViewOpenExternally => 'Отвори външно';

  @override
  String get recipeViewBadLink =>
      'Този YouTube линк не може да се разчете. Използвай „Отвори външно“.';

  @override
  String cookWith(String name) {
    return 'Готви с $name';
  }

  @override
  String get cookFromYouTube => 'От YouTube';

  @override
  String get cookOpenYouTube => 'Отвори в YouTube';

  @override
  String cookOpenYouTubeSubtitle(String query) {
    return 'Търси в YouTube за „$query рецепта“ — целия списък, не само десетте отгоре.';
  }

  @override
  String cookSearchQuery(String name) {
    return '$name рецепта';
  }

  @override
  String get cookNoResults =>
      'Още няма резултати в приложението. Появяват се, щом на сървъра се зададе YouTube API ключ — дотогава използвай бутоните горе.';

  @override
  String get cookSearchAgain => 'Потърси отново';

  @override
  String get cookAttachToMeal => 'Прикачи към ястието';

  @override
  String cookAttachToNamed(String name) {
    return 'Прикачи към $name';
  }

  @override
  String cookAttached(String name) {
    return 'Прикачено към $name.';
  }

  @override
  String get cookAttachedFallback => 'ястието';

  @override
  String get cookOpenFailed => 'Линкът не се отвори.';

  @override
  String get itemSetPrice => 'Задай цена';

  @override
  String get itemClearPrice => 'Изчисти цената';

  @override
  String itemPriceTitle(String name) {
    return 'Цена на $name';
  }

  @override
  String get itemPriceHint => 'напр. 2,40';

  @override
  String priceSoFar(String total) {
    return '$total досега';
  }

  @override
  String priceInBasket(String total) {
    return '$total в кошницата';
  }

  @override
  String priceUnpriced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count продукта са без цена',
      one: '1 продукт е без цена',
    );
    return '$_temp0';
  }

  @override
  String get itemMoveToAisle => 'Премести в друг щанд';

  @override
  String get itemAisleAuto => 'Подреди автоматично';

  @override
  String get itemAisleAutoSubtitle => 'Познай щанда по името';

  @override
  String itemAisleTitle(String name) {
    return 'Щанд за $name';
  }

  @override
  String get settingsAisleOrder => 'Ред на щандовете';

  @override
  String get settingsAisleOrderNote =>
      'Подреди ги както е в твоя магазин. Режим пазаруване следва този ред.';

  @override
  String get settingsAisleOrderReset => 'Върни по подразбиране';

  @override
  String get shareList => 'Изпрати списъка';

  @override
  String get shareAsText => 'Изпрати като текст';

  @override
  String get shareAsTextSubtitle => 'Копие за всяко приложение за съобщения';

  @override
  String get shareWithSomeone => 'Сподели с някого';

  @override
  String get shareWithSomeoneSubtitle =>
      'Двамата виждате и променяте един и същ списък';

  @override
  String get shareInvite => 'Покани някого';

  @override
  String shareInviteTitle(String name) {
    return 'Покана за „$name“';
  }

  @override
  String get shareInviteMessage =>
      'Изпрати му този код. В ShopCook натиска „Присъедини се“ в екрана със списъци и го въвежда. Кодът важи 7 дни.';

  @override
  String get shareInviteSend => 'Изпрати кода';

  @override
  String shareInviteText(String name, String link, String code) {
    return 'Присъедини се към моя списък в ShopCook „$name“: $link\n\nИли отвори ShopCook, натисни „Присъедини се“ в екрана със списъци и въведи $code. Поканата важи 7 дни.';
  }

  @override
  String get shareStop => 'Спри споделянето';

  @override
  String get shareStopMessage =>
      'Всеки запазва свое копие, но промените вече няма да стигат един до друг.';

  @override
  String get shareLeave => 'Напусни списъка';

  @override
  String get shareLeaveMessage =>
      'Запазваш копие на този телефон, но вече няма да виждаш промените на другите.';

  @override
  String get shareStopped => 'Списъкът вече не е споделен';

  @override
  String get shareOffline =>
      'Няма връзка със сървъра на ShopCook. Провери връзката си и опитай отново.';

  @override
  String get joinTitle => 'Присъединяване към споделен списък';

  @override
  String get joinHint => 'Кодът от 8 знака';

  @override
  String get joinAction => 'Присъедини се';

  @override
  String get joinBadCode =>
      'Този код не става. Може да е изтекъл — поискай нов.';

  @override
  String get introShopTitle => 'Мини през магазина веднъж';

  @override
  String get introShopBody =>
      'Добавяй продукти на един ред — „2 кг картофи“. В магазина списъкът е подреден по щандове, за да не се връщаш.';

  @override
  String get introCookTitle => 'Планирай ястия и ги сготви';

  @override
  String get introCookBody =>
      'Сложи ястие в списък, запази рецептата му от който и да е сайт и готви по нея стъпка по стъпка, с таймери.';

  @override
  String get introShareTitle => 'Сподели списък';

  @override
  String get introShareBody =>
      'Изпрати код или връзка. Двамата виждате и отмятате един и същ списък на живо.';

  @override
  String get introSkip => 'Пропусни';

  @override
  String get introNext => 'Напред';

  @override
  String get introStart => 'Започни';

  @override
  String get settingsShowIntro => 'Покажи обиколката отново';

  @override
  String get spendingTitle => 'Разходи';

  @override
  String get spendingThisMonth => 'Този месец';

  @override
  String spendingLastMonth(String amount) {
    return 'Миналия месец: $amount';
  }

  @override
  String get spendingByList => 'По списъци';

  @override
  String get spendingTopItems => 'За какво отиват най-много';

  @override
  String spendingTimes(int count) {
    return '$count пъти';
  }

  @override
  String spendingUnpriced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count продукта, купени този месец, нямат цена и не са включени.',
      one: '1 продукт, купен този месец, няма цена и не е включен.',
    );
    return '$_temp0 Добави цена от менюто на продукта.';
  }

  @override
  String get spendingEmptyTitle => 'Още няма какво да се сметне';

  @override
  String get spendingEmptyMessage =>
      'Дай цена на продуктите от менюто им и ги отмятай, докато пазаруваш. Разходите ти се появяват тук, месец по месец.';

  @override
  String get planShopWeek => 'Пазаруване за седмицата';

  @override
  String get planShopWeekShort => 'Пазарувай';

  @override
  String get planShopWeekPick => 'В кой списък да отиде всичко?';

  @override
  String get planShopWeekNothing => 'Няма нищо планирано за следващите 7 дни.';

  @override
  String planShopWeekAllThere(String list) {
    return 'Всичко нужно за ястията тази седмица вече е в „$list“.';
  }

  @override
  String get planShopWeekTitle => 'За ястията тази седмица трябва';

  @override
  String get planShopWeekFromRecipe => 'от рецептата';

  @override
  String planShopWeekAdded(int count, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавени са $count продукта',
      one: 'Добавен е 1 продукт',
    );
    return '$_temp0 в „$list“';
  }

  @override
  String get pantryTitle => 'Вкъщи';

  @override
  String get pantryNote =>
      'Пропускат се при внасяне на рецепти и пазаруването за седмицата';

  @override
  String pantryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count неща вкъщи',
      one: '1 нещо вкъщи',
      zero: 'Още нищо',
    );
    return '$_temp0';
  }

  @override
  String get pantryAddHint => 'Нещо, което имаш — напр. зехтин';

  @override
  String get pantryEmptyMessage =>
      'Добави какво държиш в шкафа. Внасянето на рецепти и пазаруването за седмицата ги пропускат, за да не ги купуваш два пъти.';

  @override
  String get itemAtHome => 'Имам го вкъщи';

  @override
  String itemAtHomeDone(String name) {
    return '„$name“ е вкъщи — внасянето на рецепти ще го пропуска';
  }

  @override
  String get settingsYourName => 'Твоето име';

  @override
  String get settingsYourNameSubtitle =>
      'Виждат го хората, с които споделяш списъци';

  @override
  String get settingsYourNameNotSet => 'Не е зададено';

  @override
  String get nameAskTitle => 'Как да те виждат другите?';

  @override
  String get nameHint => 'напр. Ани';

  @override
  String changedBy(String name) {
    return 'от $name';
  }

  @override
  String get someone => 'Някой';

  @override
  String syncNews(String who, int count, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count продукта',
      one: '1 продукт',
    );
    return '$who промени $_temp0 в „$list“';
  }

  @override
  String joinConfirmMessage(String code) {
    return 'Да се присъединиш ли към споделения списък с код $code? Двамата ще виждате и променяте един и същ списък.';
  }

  @override
  String joined(String name) {
    return 'Присъедини се към „$name“';
  }

  @override
  String get listShared => 'Споделен';

  @override
  String get listsDeleteSharedMessage =>
      'Списъкът е споделен. Изтриването тук го изважда и от споделянето; другите запазват свое копие.';

  @override
  String shareListSubject(String name) {
    return 'Списък за пазаруване: $name';
  }

  @override
  String get shareNothing => 'Още няма какво да се изпрати.';

  @override
  String get staplesTitle => 'Основни продукти';

  @override
  String get itemMarkStaple => 'Отбележи като основен';

  @override
  String get itemUnmarkStaple => 'Не е основен';

  @override
  String get staplesRestock => 'Добави основните';

  @override
  String get staplesNone =>
      'Още няма основни продукти. Отбележи нещо, което купуваш всяка седмица, и ще се появи тук.';

  @override
  String staplesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавени са $count основни продукта',
      one: 'Добавен е 1 основен продукт',
    );
    return '$_temp0';
  }

  @override
  String get staplesAllPresent => 'Всички основни продукти вече са в списъка.';

  @override
  String get navRecipes => 'Рецепти';

  @override
  String get libraryEmptyTitle => 'Още няма запазени рецепти';

  @override
  String get libraryEmptyMessage =>
      'Рецептите, които сложиш към ястие или запазиш от търсене, се събират тук — и остават, когато ястието приключи.';

  @override
  String libraryUsedIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Към $count ястия',
      one: 'Към 1 ястие',
      zero: 'Не е към ястие',
    );
    return '$_temp0';
  }

  @override
  String get libraryAddToMeal => 'Добави към ястие';

  @override
  String get libraryPickMeal => 'Към кое ястие?';

  @override
  String get libraryNoMeals => 'Първо създай ястие в някой от списъците.';

  @override
  String libraryAdded(String meal) {
    return 'Добавено към $meal';
  }

  @override
  String get libraryDeleteForGood => 'Изтрий завинаги';

  @override
  String get libraryDeleteTitle => 'Да изтрия ли рецептата завинаги?';

  @override
  String get libraryDeleteMessage =>
      'Ще бъде махната и от всички ястия, които я ползват. Вече внесените съставки остават в списъците.';

  @override
  String get libraryDeleted => 'Рецептата е изтрита';

  @override
  String get librarySearchHint => 'Търси по име или съставка';

  @override
  String libraryNoMatch(String query) {
    return 'Няма рецепта, която да съвпада с „$query“.';
  }

  @override
  String get libraryAddLink => 'Запази линк';

  @override
  String get libraryLinkTitle => 'Заглавие (по желание)';

  @override
  String get libraryLinkUrl => 'Линк към рецепта или YouTube';

  @override
  String get libraryLinkInvalid => 'Това не прилича на уеб линк.';

  @override
  String get librarySave => 'Запази в рецептите';

  @override
  String get librarySaved => 'Запазено в рецептите';

  @override
  String get mealFromLibrary => 'От твоите рецепти';

  @override
  String get mealFromLibraryNone =>
      'Няма какво да добавиш — всички запазени рецепти вече са към това ястие или още няма такива.';

  @override
  String get recipeDetachTitle => 'Да махна ли рецептата от ястието?';

  @override
  String get recipeDetachMessage =>
      'Остава в рецептите, а вече внесените съставки остават в списъка.';

  @override
  String get recipeDetached => 'Махната от ястието';

  @override
  String get importReading => 'Четене на рецептата…';

  @override
  String get importNoneFound => 'Не са намерени съставки.';

  @override
  String get importPageUnreadable => 'Страницата не може да бъде прочетена.';

  @override
  String get importUnreachable =>
      'Услугата за внасяне е недостъпна. Провери връзката си.';

  @override
  String importAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавени са $count съставки.',
      one: 'Добавена е 1 съставка.',
    );
    return '$_temp0';
  }

  @override
  String get importTitleDefault => 'Съставки';

  @override
  String get importPick => 'Избери какво да добавиш към ястието.';

  @override
  String get importSelectAll => 'Избери всички';

  @override
  String get importClearAll => 'Изчисти всички';

  @override
  String importAddCount(int count) {
    return 'Добави $count';
  }

  @override
  String get cookModeStart => 'Готви';

  @override
  String get cookModeIngredients => 'Продукти';

  @override
  String cookModeStepOf(int current, int total) {
    return 'Стъпка $current от $total';
  }

  @override
  String get cookModeGetReady => 'Приготви всичко';

  @override
  String cookModeServings(String servings) {
    return 'Порции: $servings';
  }

  @override
  String cookModeMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String get cookModeNext => 'Следваща стъпка';

  @override
  String get cookModeBack => 'Назад';

  @override
  String get cookModeStartCooking => 'Започни';

  @override
  String get cookModeDone => 'Готово';

  @override
  String cookModeTimerStart(String label) {
    return 'Таймер $label';
  }

  @override
  String cookModeTimerUp(String label) {
    return 'Времето изтече · $label';
  }

  @override
  String get cookModeTimerStop => 'Спри таймера';

  @override
  String get cookModeNoSteps =>
      'Тази страница не описва приготвянето във вид, който приложението може да прочете. Продуктите са тук, а стъпките ще намериш на самата страница.';

  @override
  String get cookModeUnavailableTitle => 'Рецептата не може да се прочете';

  @override
  String get cookModeUnavailableMessage =>
      'Режимът за готвене има нужда от данните на рецептата, а тази страница не ги предоставя. Можеш да отвориш самата страница.';

  @override
  String get cookModeOpenPage => 'Отвори страницата';

  @override
  String get cookModeOfflineTitle => 'Няма връзка';

  @override
  String get cookModeOfflineMessage =>
      'Тази рецепта още не е отваряна на този телефон, затова първия път е нужен интернет. След това работи и без връзка.';

  @override
  String shareAddItemsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добави $count продукта в…',
      one: 'Добави 1 продукт в…',
    );
    return '$_temp0';
  }

  @override
  String shareItemsAdded(int count, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавени са $count продукта в $list',
      one: 'Добавен е 1 продукт в $list',
    );
    return '$_temp0';
  }

  @override
  String get shareOpenList => 'Отвори';

  @override
  String get shareNoLists =>
      'Първо създай списък, после сподели към ShopCook отново.';

  @override
  String get shareNothingUsable =>
      'В споделеното няма нищо, което ShopCook може да използва.';

  @override
  String get scanTooltip => 'Сканирай баркод';

  @override
  String get scanTitle => 'Сканирай продукт';

  @override
  String get scanHint => 'Насочи камерата към баркода на опаковката.';

  @override
  String get scanTorch => 'Фенерче';

  @override
  String get scanNoPermission =>
      'ShopCook има нужда от камерата, за да сканира. Разреши я в настройките на телефона за ShopCook.';

  @override
  String get scanUnavailable => 'Камерата не може да се включи.';

  @override
  String get scanUnknown =>
      'Непознат продукт. Напиши името му и то ще бъде запомнено за следващия път.';

  @override
  String scanAdded(String name) {
    return 'Добавено: $name';
  }

  @override
  String get voiceTooltip => 'Добави с глас';

  @override
  String get voiceTitle => 'Кажи какво ти трябва';

  @override
  String get voiceHint =>
      'Например: „мляко, два килограма картофи и яйца“. Докосни микрофона, когато свършиш.';

  @override
  String get voiceListening => 'Слушам…';

  @override
  String get voiceUnavailable =>
      'Разпознаването на реч не е налично. Провери дали ShopCook има достъп до микрофона и дали телефонът има услуга за гласово въвеждане.';

  @override
  String get voiceConfirmTitle => 'Да добавя ли тези?';

  @override
  String voiceAddCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добави $count продукта',
      one: 'Добави 1 продукт',
    );
    return '$_temp0';
  }

  @override
  String voiceAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавени са $count продукта',
      one: 'Добавен е 1 продукт',
    );
    return '$_temp0';
  }

  @override
  String widgetSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Остават $count за купуване',
      one: 'Остава 1 за купуване',
      zero: 'Всичко е взето',
    );
    return '$_temp0';
  }

  @override
  String widgetMore(int count) {
    return '+ още $count';
  }

  @override
  String get widgetNoLists => 'Още няма списъци. Докосни, за да създадеш.';

  @override
  String get widgetAllDone =>
      'Няма какво да се купува. Докосни, за да отвориш списъка.';

  @override
  String cookModeServingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count порции',
      one: '1 порция',
    );
    return '$_temp0';
  }

  @override
  String cookModeAmounts(String factor) {
    return 'Количества $factor';
  }

  @override
  String get cookModeFewer => 'По-малко';

  @override
  String get cookModeMore => 'Повече';

  @override
  String get settingsDeleteAccount => 'Изтрий акаунта';

  @override
  String get settingsDeleteAccountTitle => 'Да изтрия ли акаунта ти?';

  @override
  String get settingsDeleteAccountMessage =>
      'Това изтрива акаунта ти в ShopCook и всичко записано към него (списъци, ястия и рецепти) на този телефон и на сървъра. Не може да се отмени.';

  @override
  String get settingsDeleteAccountConfirm => 'Изтрий завинаги';

  @override
  String get settingsDeleteFailed =>
      'Акаунтът не можа да се изтрие. Провери връзката и опитай пак.';

  @override
  String get settingsAccountDeleted => 'Акаунтът ти е изтрит.';

  @override
  String get timerChannelRunning => 'Текущи таймери';

  @override
  String get timerChannelDone => 'Таймери за готвене';

  @override
  String get timerDoneTitle => 'Времето изтече';

  @override
  String get timerExactTitle => 'Да звъни точно навреме?';

  @override
  String get timerExactMessage =>
      'Когато телефонът е заключен, Android може да забави таймера с няколко минути. Разреши „Будилници и напомняния“ за ShopCook на следващия екран и таймерите ще звънят точно навреме.';

  @override
  String get timerExactAllow => 'Към настройките';

  @override
  String get mealFromPhoto => 'От снимка';

  @override
  String get photoImportTitle => 'Съставки от снимка';

  @override
  String get photoImportCamera => 'Снимай рецептата';

  @override
  String get photoImportGallery => 'Избери снимка';

  @override
  String get photoImportNoCamera => 'Камерата не може да се отвори.';

  @override
  String get photoImportNoneFound =>
      'В снимката няма открит списък със съставки. Опитай пак, като списъкът е на фокус и се вижда целият.';

  @override
  String get useBySet => 'Добави срок на годност';

  @override
  String get useByChange => 'Промени срока на годност';

  @override
  String get useByClear => 'Премахни срока на годност';

  @override
  String get useByPickerTitle => 'Годно до';

  @override
  String get useByToday => 'Изтича днес';

  @override
  String get useByTomorrow => 'Изтича утре';

  @override
  String get useByPast => 'Срокът на годност е минал';

  @override
  String useByOn(String day) {
    return 'Годно до $day';
  }

  @override
  String get useByChannel => 'Напомняния за срок на годност';

  @override
  String useByReminderTitle(String name) {
    return '$name изтича утре';
  }

  @override
  String get useByReminderBody =>
      'Докосни за рецепти, в които да го използваш.';

  @override
  String get pantryDatesHint =>
      'Докосни продукт, за да му зададеш срок на годност. Ще получиш напомняне сутринта предишния ден.';

  @override
  String get navShop => 'Пазарувай';

  @override
  String get heroStartShopping => 'Към пазаруването';

  @override
  String get heroOpenList => 'Отвори списъка';

  @override
  String get quickAddHint =>
      'Докосни, за да добавиш. Отпред са нещата, които купуваш от този щанд.';

  @override
  String homeGreeting(String name) {
    return 'Здравей, $name';
  }

  @override
  String get homeGreetingNoName => 'Здравей';

  @override
  String get homeAddHint => 'Добави продукт…';

  @override
  String get homeAisles => 'Щандове';

  @override
  String homeToBuy(int count) {
    return 'За купуване · $count';
  }

  @override
  String get homeSeeAll => 'Виж всички';

  @override
  String get homeYourLists => 'Твоите списъци';

  @override
  String heroItemsLeft(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count продукта',
      one: '1 продукт',
      zero: 'всичко е взето',
    );
    return '$name: $_temp0';
  }

  @override
  String get homeMoreAisles => 'Още';

  @override
  String get libraryImportTitle => 'Запази рецепта от YouTube или сайт';

  @override
  String get libraryImportSubtitle => 'Съставките влизат направо в списъка.';

  @override
  String get libraryPasteLink => 'Постави линк';

  @override
  String get libraryImportAction => 'Внеси';

  @override
  String libraryFilterAll(int count) {
    return 'Всички · $count';
  }

  @override
  String libraryFilterInMeal(int count) {
    return 'В ястие · $count';
  }

  @override
  String libraryFilterNoMeal(int count) {
    return 'Без ястие · $count';
  }

  @override
  String libraryBadgeMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В $count ястия',
      one: 'В 1 ястие',
      zero: 'Без ястие',
    );
    return '$_temp0';
  }

  @override
  String get mealScreenTitle => 'Ястие';

  @override
  String mealIngredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count съставки',
      one: '1 съставка',
    );
    return '$_temp0';
  }

  @override
  String mealPlannedBadge(String day) {
    return 'В плана: $day';
  }

  @override
  String get mealTickWhatYouHave =>
      'Отметни каквото имаш — останалото влиза в списъка';

  @override
  String get settingsEdit => 'Промени';

  @override
  String get settingsAisleOrderSubtitle => 'Подреди ги като в твоя магазин';

  @override
  String get loginHeadline1 => 'Пазарувай умно.';

  @override
  String get loginHeadline2 => 'Готви с радост.';

  @override
  String get navHome => 'Начало';

  @override
  String get homeNextShop => 'Следващо пазаруване';

  @override
  String get homeTonight => 'Тази вечер';

  @override
  String get homeCook => 'Готви';

  @override
  String get homeGoodMorning => 'Добро утро';

  @override
  String get homeGoodAfternoon => 'Добър ден';

  @override
  String get homeGoodEvening => 'Добър вечер';

  @override
  String homeShopAisles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count отдела',
      one: '1 отдел',
    );
    return '$_temp0';
  }

  @override
  String homeShopMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ястия',
      one: '1 ястие',
    );
    return '$_temp0';
  }

  @override
  String get shoppingTitle => 'Пазаруване';

  @override
  String shopLeftCount(int count) {
    return 'Остават $count';
  }

  @override
  String shopFindCount(int count) {
    return 'Остават $count';
  }

  @override
  String shopBasketTotal(int total) {
    return 'от $total в кошницата';
  }

  @override
  String get listGroupAisle => 'По отдел';

  @override
  String get listGroupMeal => 'По ястие';

  @override
  String get listGroupName => 'А–Я';

  @override
  String listSharedWith(String name) {
    return 'Споделен с $name';
  }

  @override
  String get planThisWeek => 'Тази седмица';

  @override
  String get pantryDescription =>
      'Това, което вече имаш в кухнята. Докосни продукт, за да зададеш срок.';

  @override
  String get pantryUseSoon => 'Използвай скоро';

  @override
  String get pantryCookWithThese => 'Готви с тези продукти';

  @override
  String get settingsPreferences => 'Предпочитания';

  @override
  String get settingsReminders => 'Напомняния';

  @override
  String get authWelcome => 'Добре дошли отново';

  @override
  String get authForgotPassword => 'Забравена парола?';

  @override
  String get authResetSent =>
      'Ако има акаунт с този имейл, ще получиш връзка за нова парола.';

  @override
  String get authUseLocally => 'Използвай само на този телефон';

  @override
  String get authOr => 'или';

  @override
  String get introHaveAccount => 'Вече имам акаунт';

  @override
  String get introExampleItem => '2 кг картофи';

  @override
  String get introExampleAisle => 'Плодове и зеленчуци · отдел 1';

  @override
  String get mealOnList => 'В списъка';

  @override
  String get cookModeVoiceHint => 'Докосни и кажи „напред“ или „назад“';

  @override
  String get authSharingRequiresAccount =>
      'Влез в акаунт, за да споделяш списъци.';

  @override
  String get authResetTitle => 'Избери нова парола';

  @override
  String get authResetSave => 'Запази паролата';

  @override
  String get settingsEnableReminders => 'Разреши известията';

  @override
  String get activeListBadge => 'Активен списък';

  @override
  String activeListProgress(int checked, int total, int aisles) {
    String _temp0 = intl.Intl.pluralLogic(
      aisles,
      locale: localeName,
      other: '$aisles щанда остават',
      one: '1 щанд остава',
      zero: 'готово',
    );
    return '$checked от $total продукта · $_temp0';
  }

  @override
  String get homeAddByAisle => 'Добави по щанд';

  @override
  String get homeAllAisles => 'Всички';

  @override
  String get homeLessAisles => 'По-малко';

  @override
  String get homeOpenAction => 'Отвори';

  @override
  String listCardSharedWith(String names) {
    return 'Споделен с $names';
  }

  @override
  String get listCardAllBought => 'Всичко е купено';

  @override
  String listDetailProgress(int checked, int total) {
    return '$checked от $total';
  }

  @override
  String listDetailMealIngredientsInList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count съставки са в този списък',
      one: '1 съставка е в този списък',
    );
    return '$_temp0';
  }

  @override
  String listDetailForMeal(String meal) {
    return 'За: $meal';
  }

  @override
  String get listDetailFrequentlyBought => 'Често купувани';

  @override
  String get listDetailInCart => 'В количката';

  @override
  String get listDetailListActions => 'Опции за списъка';

  @override
  String librarySubtitle(int saved, int planned) {
    return '$saved запазени · $planned в плана';
  }

  @override
  String get librarySourceSites => 'Сайтове';

  @override
  String get librarySourceSiteShort => 'Сайт';

  @override
  String get libraryFilterAllLabel => 'Всички';

  @override
  String get libraryFilterInPlanLabel => 'В плана';

  @override
  String get libraryFilterNotInPlanLabel => 'Извън плана';

  @override
  String get libraryAddToPlan => 'Добави в плана';

  @override
  String get libraryInPlan => 'В плана';

  @override
  String libraryInPlanDay(String day) {
    return 'В плана · $day';
  }

  @override
  String libraryServingsShort(String count) {
    return '$count п.';
  }

  @override
  String get recipeWatchVideo => 'Гледай видеото';

  @override
  String get recipeOpenSource => 'Отвори рецептата';

  @override
  String get recipeStatTime => 'Време';

  @override
  String get recipeStatServings => 'Порции';

  @override
  String get recipeStatSteps => 'Стъпки';

  @override
  String recipeTabIngredients(int count) {
    return 'Съставки · $count';
  }

  @override
  String recipeTabSteps(int count) {
    return 'Приготвяне · $count';
  }

  @override
  String get recipeServingsTitle => 'Порции';

  @override
  String get recipeServingsHint => 'Количествата се преизчисляват';

  @override
  String recipeAlreadyInList(String list) {
    return 'Вече е в „$list“';
  }

  @override
  String get recipeHaveAtHome => 'Имам вкъщи';

  @override
  String recipeAddItemsToList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добави $count продукта в списъка',
      one: 'Добави 1 продукт в списъка',
    );
    return '$_temp0';
  }

  @override
  String get recipeAllInList => 'Всички съставки са в списъка';

  @override
  String get recipeShareTooltip => 'Сподели рецептата';

  @override
  String get recipeStepsEmpty =>
      'Отвори оригиналната рецепта, за да видиш стъпките за приготвяне.';

  @override
  String planSummaryHeader(int meals, int ingredients) {
    String _temp0 = intl.Intl.pluralLogic(
      meals,
      locale: localeName,
      other: '$meals ястия',
      one: '1 ястие',
    );
    String _temp1 = intl.Intl.pluralLogic(
      ingredients,
      locale: localeName,
      other: '$ingredients съставки',
      one: '1 съставка',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String planSummaryMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count липсват в списъка',
      one: '1 липсва в списъка',
      zero: 'Всичко е в списъка',
    );
    return '$_temp0';
  }

  @override
  String get planAddMealSlot => 'Добави ястие';

  @override
  String get planSlotMeal => 'Ястие';

  @override
  String get shopTitle => 'Пазаруване';

  @override
  String get shopScreenAwake => 'Екранът е буден';

  @override
  String shopOfTotalInCart(int total) {
    return 'от $total в количката';
  }

  @override
  String get shopAisleHint =>
      'Подредено по пътя в магазина · Плъзни → за купено';

  @override
  String get shopHereNow => 'Сега си тук';

  @override
  String get shopFinishAction => 'Приключи пазаруването';

  @override
  String shopFinishRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count продукта остават – ще се запазят за следващия път',
      one: '1 продукт остава – ще се запази за следващия път',
    );
    return '$_temp0';
  }

  @override
  String get shopFinishAllDone => 'Всички продукти са в количката';

  @override
  String get menuContinue => 'Продължи';

  @override
  String menuStep(int step) {
    return 'Стъпка $step от 6';
  }

  @override
  String get menuBudgetTitle => 'За кого\nготвим';

  @override
  String get menuBudgetIntro =>
      'Задайте седмичен бюджет и брой хора. Ще съобразим рецептите и списъка за пазаруване.';

  @override
  String get menuBudget => 'Седмичен бюджет';

  @override
  String get menuBudgetHint => 'За продуктите за всичките 21 хранения';

  @override
  String get menuBudgetInvalid => 'Въведете седмичен бюджет над нула.';

  @override
  String get menuPeople => 'Брой хора';

  @override
  String get menuPortions => 'Порции за възрастни';

  @override
  String menuPerDay(String amount) {
    return 'Около $amount на човек на ден';
  }

  @override
  String get menuFewerPeople => 'По-малко хора';

  @override
  String get menuMorePeople => 'Повече хора';

  @override
  String get menuCuisinesTitle => 'Изберете любимите\nси кухни';

  @override
  String menuCuisinesIntro(int count) {
    return 'Изберете до пет. Избрани: $count.';
  }

  @override
  String get menuExclusionsTitle => 'Има ли продукти,\nкоито избягвате';

  @override
  String get menuExclusionsIntro =>
      'Ще ги пропуснем в менюто. Добавете продуктите, които избягвате.';

  @override
  String get menuSearchProducts => 'Търсене на продукти';

  @override
  String get menuSearchPlaceholder => 'Гъби, кориандър…';

  @override
  String get menuSkipped => 'Изключени';

  @override
  String get menuSuggestions => 'Често изключвани';

  @override
  String menuAddExclusion(String product) {
    return 'Изключване на $product';
  }

  @override
  String get menuAppliancesTitle => 'Какви уреди\nимате';

  @override
  String get menuAppliancesIntro => 'Ще предложим рецепти според уредите ви.';

  @override
  String get menuStoresTitle => 'Къде обикновено\nпазарувате';

  @override
  String get menuStoresIntro =>
      'Изберете до три магазина. Използваме ориентировъчни цени за тях.';

  @override
  String get menuReferencePrices => 'Ориентировъчни цени';

  @override
  String get menuEstimateNotice =>
      'Цените са ориентировъчни и може да се различават на касата.';

  @override
  String menuReferenceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count примерни отстъпки',
      one: '1 примерна отстъпка',
    );
    return '$_temp0';
  }

  @override
  String get menuReviewTitle => 'Готови ли сте да\nпланирате седмицата';

  @override
  String get menuReviewIntro =>
      'Проверете настройките. Можете да ги промените по-късно.';

  @override
  String get menuBudgetLabel => 'Бюджет';

  @override
  String get menuPeopleLabel => 'Хора';

  @override
  String get menuCuisinesLabel => 'Кухни';

  @override
  String get menuExclusionsLabel => 'Изключени';

  @override
  String get menuAppliancesLabel => 'Уреди';

  @override
  String get menuStoresLabel => 'Магазини';

  @override
  String get menuNoSelection => 'Няма избрани';

  @override
  String menuWeeklyAmount(String amount) {
    return '$amount на седмица';
  }

  @override
  String menuAdultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count възрастни',
      one: '1 възрастен',
    );
    return '$_temp0';
  }

  @override
  String menuPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count души',
      one: '1 човек',
    );
    return '$_temp0';
  }

  @override
  String get menuBuild => 'Създай менюто';

  @override
  String get menuBuilding => 'Създаваме менюто';

  @override
  String get menuBuildingTitle => 'Подготвяме\nседмичното меню';

  @override
  String menuBuildingIntro(String amount) {
    return 'Подбираме 21 хранения според бюджета от $amount и избраните уреди.';
  }

  @override
  String get menuBuildingCuisines => 'Проверяваме предпочитаните кухни';

  @override
  String get menuBuildingExclusions => 'Проверяваме изключените продукти';

  @override
  String get menuBuildingCost => 'Разпределяме разходите за седмицата';

  @override
  String get menuBudgetErrorTitle => 'Бюджетът не стига\nза 21 хранения';

  @override
  String menuBudgetErrorIntro(String people, String amount) {
    return 'При тези настройки най-евтиното меню за $people струва около $amount на седмица.';
  }

  @override
  String get menuChoicesErrorTitle => 'Нужни са още\nварианти за рецепти';

  @override
  String get menuChoicesErrorIntro =>
      'Наличните рецепти не покриват закуска, обяд и вечеря при тези настройки.';

  @override
  String get menuWaysToFit => 'Какво можете да промените';

  @override
  String menuRaiseBudget(String amount) {
    return 'Увеличете бюджета до $amount или повече';
  }

  @override
  String get menuUseAppliances => 'Добавете уреди, с които можете да готвите';

  @override
  String get menuReviewExclusions => 'Проверете изключените продукти';

  @override
  String menuSetBudget(String amount) {
    return 'Задай бюджет $amount';
  }

  @override
  String get menuChangeChoices => 'Промени настройките';

  @override
  String get menuEmptyTitle => 'Планирайте първото\nси седмично меню';

  @override
  String get menuEmptyIntro =>
      'Посочете бюджет, брой хора и предпочитания. Ще планираме закуска, обяд и вечеря за седем дни.';

  @override
  String get menuFeatureBudget => 'В рамките на бюджета';

  @override
  String get menuFeatureBudgetInfo =>
      'Ориентировъчни цени за избраните магазини';

  @override
  String get menuFeatureSkip => 'Пропуска нежеланите продукти';

  @override
  String get menuFeatureSkipInfo => 'Съобразява се с избраните продукти';

  @override
  String get menuFeatureList => 'Един списък за пазаруване';

  @override
  String get menuFeatureListInfo => 'Всички продукти, групирани по магазин';

  @override
  String get menuStart => 'Започни планиране';

  @override
  String get menuManual => 'Ръчно планиране';

  @override
  String get menuYourWeek => 'Вашата седмица';

  @override
  String get menuOverview => 'Седмицата накратко';

  @override
  String get menuRebuild => 'Планирай отново';

  @override
  String menuBudgetSummary(String cost, String budget) {
    return '$cost от $budget';
  }

  @override
  String menuBudgetLeft(String amount) {
    return 'Остават $amount';
  }

  @override
  String menuMealCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count хранения',
      one: '1 хранене',
    );
    return '$_temp0';
  }

  @override
  String menuServings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count порции',
      one: '1 порция',
    );
    return '$_temp0';
  }

  @override
  String menuOffersSummary(String amount) {
    return 'Очаквани спестявания от $amount за менюто';
  }

  @override
  String get menuOfferTitle => 'Оферти за седмицата';

  @override
  String get menuStoreOffers => 'Оферти от магазини';

  @override
  String get menuAllStores => 'Всички магазини';

  @override
  String get menuForMenu => 'За вашето меню';

  @override
  String menuSaveAmount(String amount) {
    return 'Спестявате $amount';
  }

  @override
  String get menuOfferEmpty => 'Няма примерни отстъпки за това меню и магазин.';

  @override
  String menuForDishes(String dishes) {
    return 'За $dishes';
  }

  @override
  String get menuShopping => 'Пазаруване';

  @override
  String get menuShoppingTitle => 'Списък за пазаруване';

  @override
  String get menuShoppingEmpty =>
      'Създайте седмично меню, за да видите списъка за пазаруване.';

  @override
  String menuShoppingFromStores(String amount, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count магазина',
      one: '1 магазин',
    );
    return '$amount в $_temp0';
  }

  @override
  String get menuAnyStore => 'Всеки магазин';

  @override
  String menuItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count продукта',
      one: '1 продукт',
    );
    return '$_temp0';
  }

  @override
  String get menuOfferBadge => 'Оферта';

  @override
  String menuGrams(String amount) {
    return '$amount г';
  }

  @override
  String menuKilograms(String amount) {
    return '$amount кг';
  }

  @override
  String menuPieces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count броя',
      one: '1 брой',
    );
    return '$_temp0';
  }

  @override
  String get menuSaveError =>
      'Седмичното меню не можа да се запази. Опитайте отново.';

  @override
  String get menuDishMethod => 'Приготвяне';

  @override
  String get menuAuthWelcomeSubtitle =>
      'Влезте, за да видите седмичното меню и списъка си.';

  @override
  String get menuAuthRegisterSubtitle =>
      'Създайте профил, за да споделяте списъци за пазаруване.';

  @override
  String get menuAuthName => 'Име';

  @override
  String get menuAuthNameMissing => 'Въведете името си.';

  @override
  String get menuAuthPrivacy => 'Политика за поверителност';

  @override
  String menuAuthPasswordMeter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count знака',
      one: '1 знак',
    );
    return '$_temp0';
  }
}
