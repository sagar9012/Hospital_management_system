@isTest
public class TestSendReportEmail {
    @isTest
    static void testReportFileUploadTrigger() {
        // Step 1: Create a test Patient with valid mobile
        PATIENT__c patient = new PATIENT__c(
            Name = 'Test Patient',
            Email__c = 'test@example.com',
            Mobile__c = '+91-9876543210' // ✅ Valid format for your validation rule
        );
        insert patient;

        // Step 2: Create a ContentVersion (the file)
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Health Report', // Contains 'report'
            PathOnClient = 'HealthReport.pdf',
            VersionData = Blob.valueOf('Test PDF content')
        );
        insert contentVersion;

        // Step 3: Get ContentDocumentId from the inserted ContentVersion
        contentVersion = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id];

        // Step 4: Link the file to the Patient using ContentDocumentLink
        ContentDocumentLink link = new ContentDocumentLink(
            ContentDocumentId = contentVersion.ContentDocumentId,
            LinkedEntityId = patient.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert link;

        // Step 5: Assert that Report_Uploaded__c is true and date is populated
        PATIENT__c updatedPatient = [SELECT Report_Uploaded__c, Report_Uploaded_Date__c FROM PATIENT__c WHERE Id = :patient.Id];
        System.assertEquals(true, updatedPatient.Report_Uploaded__c);
        System.assertNotEquals(null, updatedPatient.Report_Uploaded_Date__c);

        // Optionally check if email was invoked
        System.assertEquals(1, Limits.getEmailInvocations());
    }
}