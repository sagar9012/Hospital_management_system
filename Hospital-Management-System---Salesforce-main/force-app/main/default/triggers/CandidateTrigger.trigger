trigger CandidateTrigger on Candidate_Job__c (after insert) {
            List<Contact> contactsToInsert = new List<Contact>();

    for (Candidate_Job__c candidateRecord : Trigger.new) {
        // Check if a Contact already exists for this Candidate
        Integer existingContacts = [SELECT COUNT() FROM Contact WHERE Candidate_Job__c = :candidateRecord.Id];

        if (existingContacts == 0) {
            // Create a new Contact record for this Candidate
            Contact newContact = new Contact(
                LastName = candidateRecord.Name, 
                Candidate_Job__c = candidateRecord.Id, 
                Job_Status__c = 'Searching for a Job' 
            );
            contactsToInsert.add(newContact);
        }
    }
            insert contactsToInsert;

}