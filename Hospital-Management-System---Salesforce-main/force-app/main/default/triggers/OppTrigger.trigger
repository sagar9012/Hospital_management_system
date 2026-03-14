trigger OppTrigger on Opportunity (after update) {
    // Create a list to store the sharing records
    List<OpportunityShare> sharingRecords = new List<OpportunityShare>();

    // Find the user who should get Read access (Tom Stewart)
    User selectedUser;
    List<User> users = [SELECT Id FROM User WHERE Name = 'Tom Stewart' LIMIT 1];

    // If the user exists, store their ID
    if (!users.isEmpty()) {
        selectedUser = users[0]; // Get the first user from the list
    } else {
        return; // Stop the trigger if the user is not found
    }

    // Loop through each updated Opportunity record
    for (Opportunity opp : Trigger.new) {
        // Get the old version of the Opportunity (before update)
        Opportunity oldOpp = Trigger.oldMap.get(opp.Id);

        // Check if the StageName was changed to "Closed Won"
        if (oldOpp.StageName != 'Closed Won' && opp.StageName == 'Closed Won') {
            // Create a new sharing record
            OpportunityShare newShare = new OpportunityShare();
            newShare.OpportunityId = opp.Id; // Set the Opportunity ID
            newShare.UserOrGroupId = selectedUser.Id; // Assign the user
            newShare.OpportunityAccessLevel = 'Read'; // Give Read access
            newShare.RowCause = Schema.OpportunityShare.RowCause.Manual; // Manual sharing

            // Add this sharing record to the list
            sharingRecords.add(newShare);
        }
    }

    // Insert all the sharing records in one go (bulk processing)
    if (!sharingRecords.isEmpty()) {
        insert sharingRecords;
    }
}