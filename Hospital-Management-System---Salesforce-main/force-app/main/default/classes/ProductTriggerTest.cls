@isTest
public class ProductTriggerTest {
    @testSetup
    static void setupData() {
        // Create initial Brand records
        List<Brand__c> brands = new List<Brand__c>();
        for (Integer i = 1; i <= 2; i++) {
            Brand__c brand = new Brand__c(Name = 'Brand' + i);
            brands.add(brand);
        }
        insert brands;
    }
    
    @isTest
    static void testProductInsert() {
        Test.startTest();
        
        // Insert new Product records with a Brand name
        Product__c prod1 = new Product__c(Name = 'Product1', Brand__c = 'BrandX');
        Product__c prod2 = new Product__c(Name = 'Product2', Brand__c = 'BrandY');
        insert new List<Product__c>{prod1, prod2};
        
        // Verify that Brand records were created
        List<Brand__c> createdBrands = [SELECT Id, Name FROM Brand__c WHERE Name IN ('BrandX', 'BrandY')];
        System.assertEquals(2, createdBrands.size(), 'Brand records should be created');
        
        Test.stopTest();
    }
    
    @isTest
    static void testProductUpdate() {
        // Insert a Product with a Brand
        Product__c prod = new Product__c(Name = 'Product3', Brand__c = 'BrandZ');
        insert prod;
        
        // Verify that the Brand record was created
        Brand__c brandZ = [SELECT Id FROM Brand__c WHERE Name = 'BrandZ' LIMIT 1];
        System.assertNotEquals(null, brandZ, 'BrandZ should exist');
        
        Test.startTest();
        
        // Update the Product to change its Brand
        prod.Brand__c = 'BrandNew';
        update prod;
        
        // Verify that the new Brand record was created
        Brand__c brandNew = [SELECT Id FROM Brand__c WHERE Name = 'BrandNew' LIMIT 1];
        System.assertNotEquals(null, brandNew, 'BrandNew should exist');
        
        // Verify that the old Brand is deleted
        Integer count = [SELECT COUNT() FROM Brand__c WHERE Name = 'BrandZ'];
        System.assertEquals(0, count, 'BrandZ should be deleted');
        
        Test.stopTest();
    }
}