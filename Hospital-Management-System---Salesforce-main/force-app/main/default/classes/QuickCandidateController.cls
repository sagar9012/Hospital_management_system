public class QuickCandidateController {
    public  Candidate_Job__c candidate { get; set; }
    public Boolean showMessage { get; set; } // Removed the default value assignment here

    // Constructor
    public QuickCandidateController() {
        candidate = new Candidate_Job__c();
        showMessage = false; // Initialize inside constructor
    }

    public void saveCandidate() {
        insert candidate;
        showMessage = true;
        candidate = new Candidate_Job__c(); // Reset the form
    }
}