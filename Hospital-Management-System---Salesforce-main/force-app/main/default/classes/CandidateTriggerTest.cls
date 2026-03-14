@isTest
public class CandidateTriggerTest {
    @isTest
    static void testCandidateTrigger() {
        // Create a test Candidate record
        Candidate_Job__c testCandidate = new Candidate_Job__c (Name = 'John Doe');
        insert testCandidate;
        
        // Query the Contact record that should have been created by the trigger
        Contact createdContact = [SELECT Id, LastName, Candidate__c, Job_Status__c 
                                  FROM Contact 
                                  WHERE Candidate__c = :testCandidate.Id 
                                  LIMIT 1];

        // Assertions to validate the expected behavior
        System.assertNotEquals(null, createdContact, 'A Contact record should be created.');
        System.assertEquals('John Doe', createdContact.LastName, 'LastName should match Candidate Name.');
        System.assertEquals(testCandidate.Id, createdContact.Candidate__c, 'Candidate lookup should match.');
        System.assertEquals('Searching for a Job', createdContact.Job_Status__c, 'Job Status should be set correctly.');
    }
}