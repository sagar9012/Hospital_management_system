public with sharing class ProductListController {
    // List to hold the last 5 created Product records
    public List<Product__c> recentProducts { get; set; }

    // Constructor to fetch the latest 5 Products
    public ProductListController() {
        recentProducts = [SELECT Name, Brand__c, Total_Count__c, CreatedDate 
                          FROM Product__c 
                          ORDER BY CreatedDate DESC 
                          LIMIT 5];
    }
}