trigger PreventDuplicateRecord on Account (before insert, before update) {
    // Create a Set to store unique account names from the incoming records
    Set<String> accountNames = new Set<String>();

    // Iterate over the incoming Account records to collect names
    for (Account acc : Trigger.new) {
        accountNames.add(acc.Name);
    }

    // Query existing accounts with the same names

    Map<String, Account> existingAccounts = new Map<String, Account>();
    if (!accountNames.isEmpty()) {
		List<Account> matchingAccounts  = [SELECT Id, Name FROM Account WHERE Name IN :accountNames];
	
		// Store queried accounts in a Map for easy lookup
    
   		for (Account acc : matchingAccounts ) {
        	existingAccounts.put(acc.Name, acc);
      	}
    }
    
    // Check for duplicates and add error messages
    for (Account acc : Trigger.new) {
        if (existingAccounts.containsKey(acc.Name)) {
            acc.addError('The account already exists.');
        }
    }

}