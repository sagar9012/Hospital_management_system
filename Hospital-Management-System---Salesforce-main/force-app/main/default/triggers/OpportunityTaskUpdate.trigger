trigger OpportunityTaskUpdate on Opportunity (after update) {
    List<Task> tasksToUpdate = new List<Task>();

    for (Opportunity opp : Trigger.new) {
        Opportunity oldOpp = Trigger.oldMap.get(opp.Id);

        // Check if StageName changed to "Closed Won"
        if (opp.StageName == 'Closed Won' && oldOpp.StageName != 'Closed Won') {
            // Get all related Tasks where Status is not "Completed"
            List<Task> relatedTasks = [
                SELECT Id, Status FROM Task 
                WHERE WhatId = :opp.Id AND Status != 'Completed'
            ];

            // Update the status of tasks
            for (Task t : relatedTasks) {
                t.Status = 'Completed';
                tasksToUpdate.add(t);
            }
        }
    }

    // Perform DML update if tasks need to be updated
    if (!tasksToUpdate.isEmpty()) {
        update tasksToUpdate;
    }

}