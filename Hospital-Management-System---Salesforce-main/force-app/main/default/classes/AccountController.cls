public with sharing class AccountController {
    @AuraEnabled(cacheable=true)
    public static List<Account> getLatestAccounts() {
        return [SELECT Id, Name, Website FROM Account ORDER BY CreatedDate DESC LIMIT 5];
    }

    @AuraEnabled
    public static void updateAccounts(List<Account> accounts) {
        try {
            update accounts;
        } catch (DmlException e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}