trigger CasePriorityTrigger on case (before insert, before update) {
    for (case c : trigger.new) {
        if (c.Origin != Null && (c.Origin == 'Phone' || c.Origin == 'Email')) {
            c.Priority = 'High';
            
        }
        
    }

}


/* In above code
 'Trigger.new' is a list of all Case records that are being inserted or updated
 'ForLoop' goes through each Case record one by one. */