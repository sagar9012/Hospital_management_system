@isTest
public class ProductListControllerTest {
    
    @isTest
    static void testProductListRetrieval() {
        // Create 6 Product__c records to test the latest 5 retrieval
        List<Product__c> testProducts = new List<Product__c>();
        for (Integer i = 1; i <= 6; i++) {
            testProducts.add(new Product__c(
                Name = 'Product ' + i,
                Brand__c = 'Brand ' + i,
                Total_Count__c = i
            ));
        }
        
        // Insert test data
        insert testProducts;
        
        Test.startTest();
        // Instantiate the controller
        ProductListController controller = new ProductListController();
        Test.stopTest();
        
        // Validate that only 5 records are retrieved
        System.assertEquals(5, controller.recentProducts.size(), 'Controller should fetch exactly 5 records');
        
        // Validate that the most recent 5 products are retrieved
        List<Product__c> expectedProducts = [SELECT Name FROM Product__c ORDER BY CreatedDate DESC LIMIT 5];
        for (Integer i = 0; i < 5; i++) {
            System.assertEquals(expectedProducts[i].Name, controller.recentProducts[i].Name, 'Product order mismatch');
        }
    }
}