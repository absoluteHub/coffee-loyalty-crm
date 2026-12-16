// Creates orders with lines for a period. Run three times, changing the period:
// 180 -> 121, then 120 -> 61, then 60 -> 1.
// All orders are created with status New. They are moved to Paid by a separate script.

final Integer FROM_DAYS_AGO = 60;
final Integer TO_DAYS_AGO = 1;
final Double WALK_IN_RATIO = 0.6;

Integer randomInt(Integer max) {
    return (Math.random() * max).intValue();
}

String obtainSegment(Integer customerIndex) {
    Integer bucket = Math.mod(customerIndex, 20);
    if (bucket <= 2) {
        return 'REGULAR';
    }
    if (bucket <= 9) {
        return 'OCCASIONAL';
    }
    if (bucket <= 15) {
        return 'ONE_TIME';
    }
    if (bucket <= 18) {
        return 'LAPSED';
    }
    return 'NO_ORDERS';
}

Double obtainVisitProbability(Integer customerIndex, Integer daysAgo) {
    String segment = obtainSegment(customerIndex);
    if (segment == 'REGULAR') {
        return 0.2;
    }
    if (segment == 'OCCASIONAL') {
        return 0.04;
    }
    if (segment == 'LAPSED' && daysAgo > 60) {
        return 0.06;
    }
    if (segment == 'ONE_TIME') {
        Boolean isFirstVisit = daysAgo == Math.mod(customerIndex * 37, 180) + 1;
        Boolean isSecondVisit = Math.mod(customerIndex, 3) == 0 && daysAgo == Math.mod(customerIndex * 53, 180) + 1;
        if (isFirstVisit || isSecondVisit) {
            return 1;
        }
    }
    return 0;
}

Integer obtainOrderHour() {
    List<Integer> weightedHourList = new List<Integer>{
        8, 8, 8, 9, 9, 9, 9, 10, 10, 10, 11, 12, 12, 13, 13, 13, 14, 15, 16, 17, 17, 18, 19, 20
    };
    return weightedHourList[randomInt(weightedHourList.size())];
}

Decimal obtainUnitPrice(Menu_Item__c menuItem, Integer daysAgo) {
    if (menuItem.Name == 'Капучино' && daysAgo > 60) {
        return 70;
    }
    return menuItem.Price__c;
}

void addLine(Map<Id, Order_Menu_Item__c> menuItemToLineMap, Menu_Item__c menuItem, Integer daysAgo) {
    Order_Menu_Item__c line = menuItemToLineMap.get(menuItem.Id);
    if (line != null) {
        line.Quantity__c += 1;
        return;
    }
    Integer quantity = Math.random() < 0.15 ? 2 : 1;
    menuItemToLineMap.put(menuItem.Id, new Order_Menu_Item__c(
        Menu_Item__c = menuItem.Id,
        Quantity__c = quantity,
        Unit_Price__c = obtainUnitPrice(menuItem, daysAgo)
    ));
}

Menu_Item__c pickDrink(List<Menu_Item__c> drinkList, List<Menu_Item__c> seasonalDrinkList, Integer daysAgo) {
    if (daysAgo > 60 && !seasonalDrinkList.isEmpty() && Math.random() < 0.1) {
        return seasonalDrinkList[randomInt(seasonalDrinkList.size())];
    }
    return drinkList[randomInt(drinkList.size())];
}

List<Order_Menu_Item__c> buildLineList(
    List<Menu_Item__c> drinkList,
    List<Menu_Item__c> seasonalDrinkList,
    List<Menu_Item__c> sideList,
    Integer daysAgo
) {
    Map<Id, Order_Menu_Item__c> menuItemToLineMap = new Map<Id, Order_Menu_Item__c>();
    if (Math.random() < 0.9) {
        addLine(menuItemToLineMap, pickDrink(drinkList, seasonalDrinkList, daysAgo), daysAgo);
    } else {
        addLine(menuItemToLineMap, sideList[randomInt(sideList.size())], daysAgo);
    }
    if (Math.random() < 0.5) {
        addLine(menuItemToLineMap, sideList[randomInt(sideList.size())], daysAgo);
    }
    if (Math.random() < 0.15) {
        addLine(menuItemToLineMap, pickDrink(drinkList, seasonalDrinkList, daysAgo), daysAgo);
    }
    if (Math.random() < 0.05) {
        addLine(menuItemToLineMap, sideList[randomInt(sideList.size())], daysAgo);
    }
    return menuItemToLineMap.values();
}

List<Menu_Item__c> drinkList = new List<Menu_Item__c>();
List<Menu_Item__c> seasonalDrinkList = new List<Menu_Item__c>();
List<Menu_Item__c> sideList = new List<Menu_Item__c>();
for (Menu_Item__c menuItem : [SELECT Id, Name, Type__c, Price__c, Is_Active__c FROM Menu_Item__c]) {
    if (menuItem.Type__c != 'Drink') {
        sideList.add(menuItem);
    } else if (menuItem.Is_Active__c) {
        drinkList.add(menuItem);
    } else {
        seasonalDrinkList.add(menuItem);
    }
}

List<Coffee_Customer__c> customerList = [SELECT Id FROM Coffee_Customer__c ORDER BY Id];

Date today = Date.today();
List<Coffee_Order__c> orderList = new List<Coffee_Order__c>();
List<List<Order_Menu_Item__c>> lineGroupList = new List<List<Order_Menu_Item__c>>();

for (Integer daysAgo = FROM_DAYS_AGO; daysAgo >= TO_DAYS_AGO; daysAgo--) {
    List<Id> visitorIdList = new List<Id>();
    for (Integer i = 0; i < customerList.size(); i++) {
        if (Math.random() < obtainVisitProbability(i, daysAgo)) {
            visitorIdList.add(customerList[i].Id);
        }
    }
    Integer walkInCount = (visitorIdList.size() * WALK_IN_RATIO + Math.random()).intValue();
    for (Integer i = 0; i < walkInCount; i++) {
        visitorIdList.add(null);
    }

    Date orderDay = today.addDays(-daysAgo);
    for (Id customerId : visitorIdList) {
        orderList.add(new Coffee_Order__c(
            Coffee_Customer__c = customerId,
            Status__c = 'New',
            Order_Date__c = Datetime.newInstance(orderDay, Time.newInstance(obtainOrderHour(), randomInt(60), 0, 0))
        ));
        lineGroupList.add(buildLineList(drinkList, seasonalDrinkList, sideList, daysAgo));
    }
}
insert orderList;

List<Order_Menu_Item__c> lineToInsertList = new List<Order_Menu_Item__c>();
for (Integer i = 0; i < orderList.size(); i++) {
    for (Order_Menu_Item__c line : lineGroupList[i]) {
        line.Coffee_Order__c = orderList[i].Id;
        lineToInsertList.add(line);
    }
}
insert lineToInsertList;

System.debug('Orders: ' + orderList.size() + ', lines: ' + lineToInsertList.size());
