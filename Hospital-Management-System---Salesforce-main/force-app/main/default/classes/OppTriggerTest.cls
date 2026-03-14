@isTest
public class OppTriggerTest {
    @isTest
    static void testOpportunitySharingOnClosedWon() {
        // Step 1: Create a Test User
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'testuser@example.com',
            Username = 'testuser@example.com.salesforce',
            Alias = 'tuser',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1].Id,
            LanguageLocaleKey = 'en_US' 
            
        );
        system.debug(testUser);
        insert testUser;
        
        // Step 2: Create an Opportunity in an open stage
        Opportunity opp = new Opportunity(
            Name = 'Test Opportunity',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30)
        );
        insert opp;
        
        // Step 3: Update the Opportunity to "Closed Won"
        opp.StageName = 'Closed Won';
        
        Test.startTest();
        update opp;
        Test.stopTest();
        
        // Step 4: Verify that an OpportunityShare record was created
        OpportunityShare oppShare = [
            SELECT Id, UserOrGroupId, OpportunityAccessLevel, RowCause 
            FROM OpportunityShare 
            WHERE OpportunityId = :opp.Id AND RowCause = 'Manual'
            LIMIT 1
        ];
        
        System.debug(oppShare);
        
        System.assertNotEquals(null, oppShare, 'OpportunityShare should have been created.');
        System.assertEquals('Read', oppShare.OpportunityAccessLevel, 'User should have Read access.');
    }
}