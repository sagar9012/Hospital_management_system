@isTest
public class PreventDuplicateRecordTest {
    
    @isTest
    static void testPreventDuplicateInsert() {
        // Create a unique Account
        Account acc1 = new Account(Name = 'UniqueAccount');
        insert acc1;
        
        // Attempt to insert a duplicate Account
        Account acc2 = new Account(Name = 'UniqueAccount');
        
        Test.startTest();
        // Try inserting a duplicate account and expect an error
        try {
            insert acc2;
            System.assert(false, 'Expected a duplicate record error, but no error was thrown.');
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('The account already exists with this name.'), 
                          'Expected error message not found: ' + e.getMessage());
        }
        Test.stopTest();
    }

    @isTest
    static void testPreventDuplicateUpdate() {
        // Insert an account
        Account acc = new Account(Name = 'ExistingAccount');
        insert acc;
        
        // Create another account with a different name
        Account acc2 = new Account(Name = 'NewAccount');
        insert acc2;

        // Attempt to update acc2's name to match acc1's name
        acc2.Name = 'ExistingAccount';

        Test.startTest();
        try {
            update acc2;
            System.assert(false, 'Expected a duplicate record error on update, but no error was thrown.');
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('The account already exists with this name.'), 
                          'Expected error message not found: ' + e.getMessage());
        }
        Test.stopTest();
    }

    @isTest
    static void testAllowUniqueInsert() {
        Test.startTest();
        // Insert an account with a unique name
        Account acc = new Account(Name = 'CompletelyUnique');
        insert acc;

        // Verify record was inserted
        Account insertedAcc = [SELECT Id, Name FROM Account WHERE Name = 'CompletelyUnique' LIMIT 1];
        System.assertNotEquals(insertedAcc, null, 'The unique account should be inserted successfully.');
        System.assertEquals('CompletelyUnique', insertedAcc.Name, 'Account name should match.');
        Test.stopTest();
    }
}