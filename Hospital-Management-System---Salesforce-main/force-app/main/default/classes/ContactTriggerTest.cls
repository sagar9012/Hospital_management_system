@isTest
public class ContactTriggerTest {
    
    @isTest
    static void testContactTriggerDeletesCandidateJob() {
        // Step 1: Create a Candidate_Job__c record
        Candidate_Job__c candidateJob = new Candidate_Job__c();
        system.debug(candidateJob);
        insert candidateJob;

        // Step 2: Create a Contact associated with the Candidate_Job__c record
        Contact testContact = new Contact(
            FirstName = 'John',
            LastName = 'Doe',
            Job_Status__c = 'Got Placed', // Initial status
            Candidate_Job__c = candidateJob.Id
        );
        system.debug(testContact);
        insert testContact;

        // Ensure Candidate_Job__c record exists before update
        System.assert([SELECT Id FROM Candidate_Job__c WHERE Id = :candidateJob.Id LIMIT 1] != null, 
                      'Candidate_Job__c record should exist before update.');

        // Step 3: Update Contact's Job_Status__c to "Got Placed"
        testContact.Job_Status__c = 'Got Placed';

        Test.startTest();
        update testContact; // Trigger should execute and delete the Candidate_Job__c record
        Test.stopTest();

        // Step 4: Validate that the Candidate_Job__c record was deleted
        List<Candidate_Job__c> deletedCandidateJobs = [SELECT Id FROM Candidate_Job__c WHERE Id = :candidateJob.Id];
        System.assertEquals(0, deletedCandidateJobs.size(), 'Candidate_Job__c record should be deleted.');
    }
}