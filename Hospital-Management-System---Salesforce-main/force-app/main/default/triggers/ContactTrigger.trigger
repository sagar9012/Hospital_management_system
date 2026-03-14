trigger ContactTrigger on Contact (after update) {
      Set<Id> candidateIdsToDelete = new Set<Id>();

    // Collect Candidate IDs where Job Status changed to "Got Placed"
    for (Contact con : Trigger.new) {
        if (con.Job_Status__c == 'Got Placed') {
            candidateIdsToDelete.add(con.Candidate_Job__c);
        }
    }

    // Query the actual Candidate_job records and delete them
        List<Candidate_Job__c> candidateDelete = [SELECT Id FROM Candidate_Job__c WHERE Id IN :candidateIdsToDelete];
        delete candidateDelete;
}