@isTest
public class QuickCandidateControllerTest {
    @isTest
    static void testSaveCandidate() {
        // Create an instance of the controller
        QuickCandidateController controller = new QuickCandidateController();
        
        // Check that the candidate object is initialized
        System.assertNotEquals(controller.candidate, null, 'Candidate should be initialized');
        
        // Set sample values for the candidate record (update these as per your object fields)
        controller.candidate.Name = 'Test Candidate';
        
        // Call the saveCandidate method
        Test.startTest();
        controller.saveCandidate();
        Test.stopTest();

        // Query the database to check if the candidate record was inserted
        Candidate__c insertedCandidate = [SELECT Id, Name FROM Candidate__c WHERE Name = 'Test Candidate' LIMIT 1];

        // Assertions
        System.assertNotEquals(insertedCandidate, null, 'Candidate record should be inserted');
        System.assertEquals('Test Candidate', insertedCandidate.Name, 'Candidate Name should match');

        // Check that showMessage is set to true after saving
        System.assertEquals(true, controller.showMessage, 'showMessage should be true after save');

        // Check if candidate object is reset after save
        System.assertEquals(null, controller.candidate.Id, 'Candidate should be reset after save');
    }
}