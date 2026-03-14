trigger ProductTrigger on Product__c (after insert , after update) {
    // Handle after insert event
    if (Trigger.isAfter && Trigger.isInsert) {
        // Map to store Brand Name and corresponding Brand record
        Map<String, Brand__c> brandMap = new Map<String, Brand__c>();
        
        // Iterate through new Product records
        for (Product__c  prod : Trigger.new) {
            if (prod.Brand__c != null) {
                // Create a new Brand record if the Brand field is populated
                Brand__c newBrand = new Brand__c();
                newBrand.Name = prod.Brand__c;
                brandMap.put(prod.Brand__c, newBrand);
            }
        }
        
        // Insert new Brand records
        if (!brandMap.isEmpty()) {
            insert brandMap.values();
        }
    }
    
    // Handle after update event
    if (Trigger.isAfter && Trigger.isUpdate) {
        // Map to store Brand Name and corresponding Brand record for insert/update
        Map<String, Brand__c> brandMap = new Map<String, Brand__c>();
        
        // Set to store Brand Names for deletion
        Set<String> brandsToDelete = new Set<String>();
        
        // Iterate through updated Product records
        for (Product__c prod : Trigger.new) {
            Product__c oldProd = Trigger.oldMap.get(prod.Id);
            
            // Check if the Brand field was updated
            if (prod.Brand__c != oldProd.Brand__c) {
                // If the Brand field is populated, create/update a Brand record
                if (prod.Brand__c != null) {
                    Brand__c newBrand = new Brand__c();
                    newBrand.Name = prod.Brand__c;
                    brandMap.put(prod.Brand__c, newBrand);
                }
                
                // If the Brand field was removed, add the old Brand name to the delete set
                if (oldProd.Brand__c != null) {
                    brandsToDelete.add(oldProd.Brand__c);
                }
            }
        }
        
        // Insert/update Brand records
        if (!brandMap.isEmpty()) {
            upsert brandMap.values() Brand.Fields.Name; // Upsert by Brand Name
        }
        
        // Delete Brand records if the Brand field was removed
        if (!brandsToDelete.isEmpty()) {
            List<Brand__c> brandsToDeleteList = [SELECT Id FROM Brand__c WHERE Name IN :brandsToDelete];
            if (!brandsToDeleteList.isEmpty()) {
                delete brandsToDeleteList;
            }
        }
    }
}