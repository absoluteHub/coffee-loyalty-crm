// Run once. Creates menu items and customers.

Integer randomInt(Integer max) {
    return (Math.random() * max).intValue();
}

String pickRandom(List<String> valueList) {
    return valueList[randomInt(valueList.size())];
}

List<Menu_Item__c> menuItemList = new List<Menu_Item__c>{
    new Menu_Item__c(Name = 'Еспресо', Type__c = 'Drink', Price__c = 50, Is_Active__c = true),
    new Menu_Item__c(Name = 'Допіо', Type__c = 'Drink', Price__c = 65, Is_Active__c = true),
    new Menu_Item__c(Name = 'Американо', Type__c = 'Drink', Price__c = 55, Is_Active__c = true),
    new Menu_Item__c(Name = 'Капучино', Type__c = 'Drink', Price__c = 75, Is_Active__c = true),
    new Menu_Item__c(Name = 'Лате', Type__c = 'Drink', Price__c = 80, Is_Active__c = true),
    new Menu_Item__c(Name = 'Флет вайт', Type__c = 'Drink', Price__c = 85, Is_Active__c = true),
    new Menu_Item__c(Name = 'Раф', Type__c = 'Drink', Price__c = 90, Is_Active__c = true),
    new Menu_Item__c(Name = 'Какао', Type__c = 'Drink', Price__c = 70, Is_Active__c = true),
    new Menu_Item__c(Name = 'Матча лате', Type__c = 'Drink', Price__c = 95, Is_Active__c = true),
    new Menu_Item__c(Name = 'Чай', Type__c = 'Drink', Price__c = 50, Is_Active__c = true),
    new Menu_Item__c(Name = 'Лимонад', Type__c = 'Drink', Price__c = 80, Is_Active__c = true),
    new Menu_Item__c(Name = 'Айс лате', Type__c = 'Drink', Price__c = 90, Is_Active__c = true),
    new Menu_Item__c(Name = 'Гарбузовий лате', Type__c = 'Drink', Price__c = 95, Is_Active__c = false),
    new Menu_Item__c(Name = 'Чізкейк', Type__c = 'Dessert', Price__c = 120, Is_Active__c = true),
    new Menu_Item__c(Name = 'Круасан', Type__c = 'Dessert', Price__c = 70, Is_Active__c = true),
    new Menu_Item__c(Name = 'Брауні', Type__c = 'Dessert', Price__c = 85, Is_Active__c = true),
    new Menu_Item__c(Name = 'Тірамісу', Type__c = 'Dessert', Price__c = 130, Is_Active__c = true),
    new Menu_Item__c(Name = 'Макарон', Type__c = 'Dessert', Price__c = 45, Is_Active__c = true),
    new Menu_Item__c(Name = 'Сендвіч з куркою', Type__c = 'Food', Price__c = 145, Is_Active__c = true),
    new Menu_Item__c(Name = 'Кіш зі шпинатом', Type__c = 'Food', Price__c = 135, Is_Active__c = true),
    new Menu_Item__c(Name = 'Тост з авокадо', Type__c = 'Food', Price__c = 160, Is_Active__c = true),
    new Menu_Item__c(Name = 'Гранола', Type__c = 'Food', Price__c = 115, Is_Active__c = true)
};
insert menuItemList;

final Integer CUSTOMER_COUNT = 150;

List<String> femaleNameList = new List<String>{
    'Олена', 'Анна', 'Марія', 'Катерина', 'Юлія', 'Ірина', 'Софія', 'Дарина',
    'Вікторія', 'Тетяна', 'Наталія', 'Аліна', 'Христина', 'Оксана', 'Яна'
};
List<String> maleNameList = new List<String>{
    'Андрій', 'Олександр', 'Дмитро', 'Максим', 'Іван', 'Сергій', 'Богдан', 'Артем',
    'Михайло', 'Владислав', 'Тарас', 'Денис', 'Олег', 'Роман', 'Микола'
};
List<String> surnameList = new List<String>{
    'Коваленко', 'Шевченко', 'Бондаренко', 'Ткаченко', 'Мельник', 'Кравець', 'Олійник',
    'Лисенко', 'Руденко', 'Савченко', 'Марченко', 'Поліщук', 'Бойко', 'Коваль',
    'Гончар', 'Левченко', 'Кузьменко', 'Петренко', 'Мороз', 'Семенко'
};
List<String> operatorCodeList = new List<String>{
    '50', '63', '66', '67', '68', '73', '93', '95', '96', '97', '98', '99'
};

Date today = Date.today();
Set<String> usedPhoneSet = new Set<String>();
List<Coffee_Customer__c> customerList = new List<Coffee_Customer__c>();

for (Integer i = 0; i < CUSTOMER_COUNT; i++) {
    String firstName = Math.mod(i, 2) == 0 ? pickRandom(femaleNameList) : pickRandom(maleNameList);

    String phone;
    do {
        phone = '+380' + pickRandom(operatorCodeList) + String.valueOf(1000000 + randomInt(9000000));
    } while (usedPhoneSet.contains(phone));
    usedPhoneSet.add(phone);

    Date birthday;
    if (i < 3) {
        birthday = today.addYears(-(19 + i * 6));
    } else if (i < 6) {
        birthday = today.addDays(i - 1).addYears(-(22 + i * 3));
    } else if (Math.mod(i, 12) != 5) {
        birthday = Date.newInstance(1972, 1, 1).addDays(randomInt(12500));
    }

    customerList.add(new Coffee_Customer__c(
        Name = firstName + ' ' + pickRandom(surnameList),
        Phone__c = phone,
        Birthday__c = birthday
    ));
}
insert customerList;

System.debug('Menu items: ' + menuItemList.size() + ', customers: ' + customerList.size());
