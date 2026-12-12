enum MenuCuisine {
  bulgarian('Bulgarian', 'Българска'),
  mediterranean('Mediterranean', 'Средиземноморска'),
  italian('Italian', 'Италианска'),
  greek('Greek', 'Гръцка'),
  turkish('Turkish', 'Турска'),
  asian('Asian', 'Азиатска'),
  mexican('Mexican', 'Мексиканска'),
  indian('Indian', 'Индийска'),
  french('French', 'Френска'),
  middleEastern('Middle Eastern', 'Близкоизточна'),
  balkan('Balkan', 'Балканска'),
  japanese('Japanese', 'Японска');

  const MenuCuisine(this.en, this.bg);
  final String en;
  final String bg;
}

enum MenuAppliance {
  hob(
    'Hob',
    'Котлон',
    'Pans, pots and stir fries',
    'Тигани, тенджери и бързо пържене',
  ),
  oven(
    'Oven',
    'Фурна',
    'Bakes, roasts and gratins',
    'Печива, месо и запеканки',
  ),
  airFryer(
    'Air fryer',
    'Еър фрайър',
    'Crisp food with little oil',
    'Хрупкави ястия с малко мазнина',
  ),
  slowCooker(
    'Slow cooker',
    'Уред за бавно готвене',
    'Stews that cook while you work',
    'Яхнии, докато работите',
  ),
  microwave(
    'Microwave',
    'Микровълнова',
    'Quick cooking and reheating',
    'Бързо готвене и претопляне',
  ),
  blender(
    'Blender',
    'Блендер',
    'Soups, dips and smoothies',
    'Супи, разядки и смутита',
  );

  const MenuAppliance(this.en, this.bg, this.detailEn, this.detailBg);
  final String en;
  final String bg;
  final String detailEn;
  final String detailBg;
}

enum MenuStore {
  lidl('Lidl', 'Лидл', 'lidl.svg'),
  kaufland('Kaufland', 'Кауфланд', 'kaufland.svg'),
  billa('Billa', 'Била', 'billa.svg'),
  fantastico('Fantastico', 'Фантастико', 'fantastico.png'),
  metro('Metro', 'Метро', 'metro.svg');

  const MenuStore(this.en, this.bg, this.asset);
  final String en;
  final String bg;
  final String asset;
}

const menuExclusions = [
  ('Mushrooms', 'Гъби'),
  ('Coriander', 'Кориандър'),
  ('Liver', 'Дроб'),
  ('Fish', 'Риба'),
  ('Eggs', 'Яйца'),
  ('Pork', 'Свинско'),
  ('Olives', 'Маслини'),
  ('Chili peppers', 'Люти чушки'),
  ('Nuts', 'Ядки'),
];

enum MenuSlot {
  breakfast('Breakfast', 'Закуска'),
  lunch('Lunch', 'Обяд'),
  dinner('Dinner', 'Вечеря');

  const MenuSlot(this.en, this.bg);
  final String en;
  final String bg;
}

/// Reference euro cents per kilogram (or per item for eggs and peppers).
/// Prices and store assignments are bundled planning estimates.
enum MenuProduct {
  tomatoes('Tomatoes', 'Домати', 239, 179, 0, 0),
  cucumbers('Cucumbers', 'Краставици', 245, 245, 0, 1),
  feta(
    'White cheese',
    'Бяло сирене',
    1073,
    873,
    1,
    2,
    'milk dairy cheese мляко сирене',
  ),
  chicken('Chicken thighs', 'Пилешки бутчета', 659, 499, 0, 3),
  yogurt('Yogurt', 'Кисело мляко', 288, 223, 0, 4, 'milk dairy мляко'),
  orzo('Orzo', 'Орзо', 338, 258, 1, 5, 'wheat gluten pasta пшеница глутен'),
  oats('Oats', 'Овесени ядки', 170, 170, 1, null, 'gluten глутен'),
  walnuts('Walnuts', 'Орехи', 1050, 1050, 1, null, 'nuts tree nuts ядки'),
  lentils('Lentils', 'Леща', 260, 260, 1),
  rice('Rice', 'Ориз', 175, 175, 1),
  egg('Eggs', 'Яйца', 27, 24, 2, null, 'egg яйце', true),
  peppers('Sweet peppers', 'Сладки чушки', 38, 38, 0, null, '', true),
  filo(
    'Filo pastry',
    'Кори за баница',
    435,
    435,
    1,
    null,
    'wheat gluten пшеница глутен',
  ),
  beans('White beans', 'Бял боб', 280, 280, 1),
  spinach('Spinach', 'Спанак', 275, 275, 0),
  carrot('Carrots', 'Моркови', 110, 110, 2),
  apple('Apples', 'Ябълки', 155, 155, 2),
  fish('White fish', 'Бяла риба', 715, 715, 1),
  potato('Potatoes', 'Картофи', 111, 111, 0),
  chickpeas('Chickpeas', 'Нахут', 275, 275, 3),
  pasta('Pasta', 'Паста', 190, 190, 1, null, 'wheat gluten пшеница глутен'),
  bread('Bread', 'Хляб', 190, 190, 2, null, 'wheat gluten пшеница глутен'),
  lemon('Lemon', 'Лимон', 240, 240, 0),
  courgette('Courgettes', 'Тиквички', 200, 200, 3),
  bulgur('Bulgur', 'Булгур', 215, 215, 3, null, 'wheat gluten пшеница глутен'),
  soy(
    'Soy sauce',
    'Соев сос',
    485,
    485,
    4,
    null,
    'soy соя wheat gluten пшеница глутен',
  ),
  tofu('Tofu', 'Тофу', 420, 420, 4, null, 'soy соя');

  const MenuProduct(
    this.en,
    this.bg,
    this.regular,
    this.reference,
    this.store, [
    this.photo,
    this.aliases = '',
    this.byPiece = false,
  ]);
  final String en;
  final String bg;
  final int regular;
  final int reference;
  final int store;
  final int? photo;
  final String aliases;
  final bool byPiece;

  int get offerQuantity => switch (this) {
    feta || yogurt => 400,
    orzo => 500,
    egg => 1,
    _ => 1000,
  };
}

class MenuRecipe {
  const MenuRecipe(
    this.en,
    this.bg,
    this.slot,
    this.cuisine,
    this.minutes,
    this.ingredients,
    this.methodEn,
    this.methodBg, {
    this.appliance,
    this.photo,
  });

  final String en;
  final String bg;
  final MenuSlot slot;
  final MenuCuisine cuisine;
  final int minutes;
  final Map<MenuProduct, int> ingredients;
  final String methodEn;
  final String methodBg;
  final MenuAppliance? appliance;
  final int? photo;
}

const menuRecipes = [
  MenuRecipe(
    'Banitsa with yogurt',
    'Баница с кисело мляко',
    MenuSlot.breakfast,
    MenuCuisine.bulgarian,
    35,
    {
      MenuProduct.filo: 45,
      MenuProduct.egg: 1,
      MenuProduct.feta: 25,
      MenuProduct.yogurt: 50,
    },
    'Whisk half the yogurt with the eggs, crumble in the cheese and spread between layers of filo. Bake at 190°C until golden and set, about 25 minutes. Serve with the remaining yogurt.',
    'Разбийте половината мляко с яйцата, добавете натрошеното сирене и разпределете между корите. Печете на 190°C до златисто, около 25 минути. Поднесете с останалото мляко.',
    appliance: MenuAppliance.oven,
    photo: 0,
  ),
  MenuRecipe(
    'Shopska salad',
    'Шопска салата',
    MenuSlot.lunch,
    MenuCuisine.bulgarian,
    10,
    {
      MenuProduct.tomatoes: 105,
      MenuProduct.cucumbers: 75,
      MenuProduct.feta: 30,
    },
    'Dice the tomatoes and cucumbers and toss together. Crumble the cheese over the salad and serve chilled.',
    'Нарежете доматите и краставиците и ги смесете. Натрошете сиренето отгоре и сервирайте охладено.',
    photo: 1,
  ),
  MenuRecipe(
    'Baked orzo with feta',
    'Печено орзо със сирене',
    MenuSlot.dinner,
    MenuCuisine.italian,
    40,
    {MenuProduct.orzo: 70, MenuProduct.spinach: 40, MenuProduct.feta: 25},
    'Put the orzo and spinach in a baking dish. Cover with twice the volume of hot water and bake at 190°C until tender. Fold in the crumbled cheese and serve.',
    'Сложете орзото и спанака в тава. Добавете два обема гореща вода и печете на 190°C до омекване. Разбъркайте с натрошеното сирене.',
    appliance: MenuAppliance.oven,
    photo: 2,
  ),
  MenuRecipe(
    'Oats with walnuts',
    'Овесени ядки с орехи',
    MenuSlot.breakfast,
    MenuCuisine.mediterranean,
    10,
    {MenuProduct.oats: 55, MenuProduct.walnuts: 12, MenuProduct.apple: 40},
    'Simmer the oats in water until soft and creamy. Top with diced apple and chopped walnuts.',
    'Сварете овесените ядки във вода до кремообразна консистенция. Добавете нарязана ябълка и орехи.',
    appliance: MenuAppliance.hob,
    photo: 7,
  ),
  MenuRecipe(
    'Lentil soup',
    'Супа от леща',
    MenuSlot.lunch,
    MenuCuisine.turkish,
    35,
    {MenuProduct.lentils: 65, MenuProduct.carrot: 45, MenuProduct.tomatoes: 45},
    'Rinse the lentils. Simmer with diced carrot and tomato in enough water to cover until tender. Mash some of the lentils into the broth to thicken it.',
    'Измийте лещата. Сварете с нарязания морков и домат във вода до омекване. Намачкайте част от лещата, за да сгъстите супата.',
    appliance: MenuAppliance.hob,
    photo: 3,
  ),
  MenuRecipe(
    'Chicken souvlaki',
    'Пилешко сувлаки',
    MenuSlot.dinner,
    MenuCuisine.greek,
    35,
    {
      MenuProduct.chicken: 125,
      MenuProduct.yogurt: 45,
      MenuProduct.cucumbers: 55,
      MenuProduct.lemon: 15,
    },
    'Cut the chicken into pieces and toss with lemon juice. Thread onto skewers and roast at 210°C until the center reaches 74°C. Serve with chopped cucumber mixed into yogurt.',
    'Нарежете пилешкото и го овкусете с лимонов сок. Нанижете на шишчета и печете на 210°C до вътрешна температура 74°C. Поднесете с краставица, разбъркана в кисело мляко.',
    appliance: MenuAppliance.oven,
    photo: 4,
  ),
  MenuRecipe(
    'Shakshuka',
    'Шакшука',
    MenuSlot.breakfast,
    MenuCuisine.middleEastern,
    25,
    {MenuProduct.tomatoes: 130, MenuProduct.egg: 2, MenuProduct.bread: 35},
    'Simmer chopped tomatoes in a pan until thick. Make wells, crack in the eggs and cover. Cook until the whites and yolks are firm. Serve with bread.',
    'Сгответе нарязаните домати в тиган до сгъстяване. Направете вдлъбнатини, чукнете яйцата и покрийте, докато белтъците и жълтъците се стегнат. Поднесете с хляб.',
    appliance: MenuAppliance.hob,
    photo: 6,
  ),
  MenuRecipe(
    'Stuffed peppers',
    'Пълнени чушки',
    MenuSlot.lunch,
    MenuCuisine.balkan,
    45,
    {
      MenuProduct.peppers: 2,
      MenuProduct.rice: 55,
      MenuProduct.carrot: 45,
      MenuProduct.tomatoes: 65,
    },
    'Core the peppers and fill loosely with rinsed rice, chopped carrot and tomato. Stand in a baking dish with water and cover. Bake at 190°C until the rice and peppers are tender.',
    'Почистете чушките и ги напълнете с измит ориз, морков и домат. Поставете ги в тава с вода и покрийте. Печете на 190°C до омекване.',
    appliance: MenuAppliance.oven,
    photo: 5,
  ),
  MenuRecipe(
    'Lemon herb fish',
    'Бяла риба с лимон',
    MenuSlot.dinner,
    MenuCuisine.mediterranean,
    30,
    {MenuProduct.fish: 120, MenuProduct.lemon: 25, MenuProduct.potato: 135},
    'Slice the potatoes and roast at 200°C until almost tender. Add the fish and lemon slices and bake until the fish flakes easily.',
    'Нарежете картофите и печете на 200°C почти до готовност. Добавете рибата и резени лимон и печете, докато рибата се разделя лесно на парчета.',
    appliance: MenuAppliance.oven,
    photo: 8,
  ),
  MenuRecipe(
    'Apple overnight oats',
    'Нощни овесени ядки с ябълка',
    MenuSlot.breakfast,
    MenuCuisine.french,
    10,
    {MenuProduct.oats: 60, MenuProduct.yogurt: 120, MenuProduct.apple: 60},
    'Stir the oats into the yogurt with a splash of water. Refrigerate overnight and top with diced apple.',
    'Разбъркайте овесените ядки с киселото мляко и малко вода. Оставете в хладилника за една нощ и добавете нарязана ябълка.',
  ),
  MenuRecipe(
    'Tomato and white bean toast',
    'Тост с домати и бял боб',
    MenuSlot.breakfast,
    MenuCuisine.italian,
    10,
    {MenuProduct.bread: 90, MenuProduct.tomatoes: 70, MenuProduct.beans: 55},
    'Use fully cooked white beans. Roughly mash them with chopped tomatoes and spoon over slices of bread.',
    'Използвайте добре сварен бял боб. Намачкайте го с нарязаните домати и разпределете върху филиите.',
  ),
  MenuRecipe(
    'Apple porridge',
    'Каша с ябълка',
    MenuSlot.breakfast,
    MenuCuisine.asian,
    15,
    {MenuProduct.rice: 55, MenuProduct.apple: 80},
    'Simmer rice in plenty of water until it breaks down into a soft porridge. Stir in grated apple just before serving.',
    'Сварете ориза в повече вода до мека каша. Разбъркайте с настъргана ябълка преди сервиране.',
    appliance: MenuAppliance.hob,
  ),
  MenuRecipe(
    'Chickpea crunch salad',
    'Хрупкава салата с нахут',
    MenuSlot.lunch,
    MenuCuisine.mediterranean,
    10,
    {
      MenuProduct.chickpeas: 65,
      MenuProduct.cucumbers: 70,
      MenuProduct.tomatoes: 75,
      MenuProduct.lemon: 15,
    },
    'Toss fully cooked chickpeas with diced tomatoes and cucumber. Squeeze over the lemon and serve.',
    'Смесете сварения нахут с нарязаните домати и краставици. Овкусете с лимоновия сок.',
  ),
  MenuRecipe(
    'Carrot and bulgur pilaf',
    'Пилаф с булгур и моркови',
    MenuSlot.dinner,
    MenuCuisine.turkish,
    25,
    {MenuProduct.bulgur: 80, MenuProduct.carrot: 90, MenuProduct.tomatoes: 85},
    'Simmer the bulgur with grated carrots and chopped tomatoes in water until tender. Rest covered before fluffing.',
    'Сварете булгура с настърганите моркови и нарязаните домати. Оставете под капак и разрохкайте с вилица.',
    appliance: MenuAppliance.hob,
  ),
  MenuRecipe(
    'Tomato and chickpea rice',
    'Ориз с домати и нахут',
    MenuSlot.dinner,
    MenuCuisine.indian,
    35,
    {MenuProduct.rice: 75, MenuProduct.chickpeas: 55, MenuProduct.tomatoes: 95},
    'Cook the chickpeas until tender. Simmer rice with the tomatoes, then fold in the cooked chickpeas and heat through.',
    'Сварете нахута до омекване. Сварете ориза с доматите, добавете нахута и загрейте всичко заедно.',
    appliance: MenuAppliance.hob,
  ),
  MenuRecipe(
    'Rice with beans and peppers',
    'Ориз с боб и чушки',
    MenuSlot.lunch,
    MenuCuisine.mexican,
    30,
    {MenuProduct.rice: 65, MenuProduct.beans: 55, MenuProduct.peppers: 1},
    'Cook rice with diced sweet pepper. Fold in fully cooked beans, warm through and serve.',
    'Сварете ориза с нарязана сладка чушка. Добавете сварен боб, затоплете и сервирайте.',
    appliance: MenuAppliance.hob,
  ),
  MenuRecipe(
    'Soy tofu and rice',
    'Ориз с тофу и соев сос',
    MenuSlot.dinner,
    MenuCuisine.japanese,
    25,
    {
      MenuProduct.rice: 75,
      MenuProduct.tofu: 90,
      MenuProduct.carrot: 70,
      MenuProduct.soy: 10,
    },
    'Cook the rice. Sear cubed tofu and thinly sliced carrot, toss with soy sauce and serve over the rice.',
    'Сварете ориза. Запечете нарязаното тофу и морковите, добавете соев сос и сервирайте върху ориза.',
    appliance: MenuAppliance.hob,
  ),
  MenuRecipe(
    'Bean and tomato bowls',
    'Купа с боб и домати',
    MenuSlot.dinner,
    MenuCuisine.mexican,
    10,
    {MenuProduct.beans: 85, MenuProduct.tomatoes: 105, MenuProduct.bread: 70},
    'Dress fully cooked beans with chopped tomatoes and their juice. Let sit a few minutes and serve with bread.',
    'Смесете сварения боб с нарязаните домати и сока им. Оставете за няколко минути и поднесете с хляб.',
  ),
  MenuRecipe(
    'Courgette and tomato pasta',
    'Паста с тиквички и домати',
    MenuSlot.dinner,
    MenuCuisine.italian,
    25,
    {
      MenuProduct.pasta: 85,
      MenuProduct.courgette: 100,
      MenuProduct.tomatoes: 105,
    },
    'Cook the pasta. Simmer thinly sliced courgette and chopped tomato until tender, then toss with the drained pasta.',
    'Сварете пастата. Задушете нарязани тиквички и домати до омекване, след което смесете с отцедената паста.',
    appliance: MenuAppliance.hob,
  ),
  MenuRecipe(
    'Air-fried chicken and potatoes',
    'Пилешко с картофи в еър фрайър',
    MenuSlot.dinner,
    MenuCuisine.mediterranean,
    30,
    {MenuProduct.chicken: 125, MenuProduct.potato: 150, MenuProduct.lemon: 15},
    'Cut the potatoes into wedges and cook at 190°C for 10 minutes. Add the chicken in a single layer and cook until it reaches 74°C internally. Cook in batches as needed. Squeeze over the lemon.',
    'Нарежете картофите на резени и гответе на 190°C за 10 минути. Добавете пилешкото на един слой и гответе до вътрешна температура 74°C. При нужда гответе на порции. Овкусете с лимон.',
    appliance: MenuAppliance.airFryer,
  ),
  MenuRecipe(
    'Slow-cooked lentils and tomatoes',
    'Леща с домати на бавен огън',
    MenuSlot.dinner,
    MenuCuisine.turkish,
    240,
    {
      MenuProduct.lentils: 75,
      MenuProduct.tomatoes: 120,
      MenuProduct.carrot: 90,
    },
    'Put rinsed lentils and chopped carrots in a slow cooker. Cover with water and cook on high until the lentils begin to soften. Add chopped tomatoes and continue cooking until tender.',
    'Сложете измитата леща и нарязаните моркови в уреда. Покрийте с вода и гответе на висока степен до полуготовност. Добавете нарязаните домати и гответе до омекване.',
    appliance: MenuAppliance.slowCooker,
  ),
  MenuRecipe(
    'Microwave apple oats',
    'Овесени ядки с ябълка в микровълнова',
    MenuSlot.breakfast,
    MenuCuisine.french,
    10,
    {MenuProduct.oats: 65, MenuProduct.apple: 85, MenuProduct.yogurt: 50},
    'Put the oats and twice their volume in water into a large microwave-safe bowl. Heat on high in one-minute intervals, stirring each time, until soft. Top with diced apple and yogurt.',
    'Сложете овесените ядки и два обема вода в голяма купа за микровълнова фурна. Загрявайте на максимална мощност по една минута, като разбърквате, до омекване. Добавете ябълка и кисело мляко.',
    appliance: MenuAppliance.microwave,
  ),
  MenuRecipe(
    'Cold cucumber and yogurt soup',
    'Студена супа от краставици и кисело мляко',
    MenuSlot.lunch,
    MenuCuisine.bulgarian,
    10,
    {
      MenuProduct.yogurt: 180,
      MenuProduct.cucumbers: 100,
      MenuProduct.walnuts: 15,
      MenuProduct.bread: 50,
    },
    'Blend the cucumber and yogurt with a splash of cold water. Top with chopped walnuts and serve chilled with bread.',
    'Пасирайте краставицата и киселото мляко с малко студена вода. Добавете нарязани орехи и поднесете охладено с хляб.',
    appliance: MenuAppliance.blender,
  ),
];
