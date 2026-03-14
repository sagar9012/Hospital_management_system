trigger SendReportEmail on ContentDocumentLink (after insert) {
    // Step 1: Map ContentDocumentId → PatientId
    Map<Id, Id> documentToPatient = new Map<Id, Id>();

    for (ContentDocumentLink link : Trigger.New) {
        if (String.valueOf(link.LinkedEntityId).startsWith('a01')) {
            documentToPatient.put(link.ContentDocumentId, link.LinkedEntityId);
        }
    }

    if (documentToPatient.isEmpty()) return;

    // Step 2: Fetch document info
    List<ContentDocument> docs = [
        SELECT Id, Title, LatestPublishedVersionId 
        FROM ContentDocument 
        WHERE Id IN :documentToPatient.keySet()
    ];

    // Step 3: Filter for docs with "Report" in title
    Map<Id, Id> versionToPatient = new Map<Id, Id>();
    for (ContentDocument doc : docs) {
        if (doc.Title != null && doc.Title.toLowerCase().contains('report')) {
            versionToPatient.put(doc.LatestPublishedVersionId, documentToPatient.get(doc.Id));
        }
    }

    if (versionToPatient.isEmpty()) return;

    // Step 4: Get ContentVersion records
    List<ContentVersion> versions = [
        SELECT Id, Title, VersionData, ContentDocumentId, FileExtension 
        FROM ContentVersion 
        WHERE Id IN :versionToPatient.keySet()
    ];

    // Step 5: Get Patient records
    Map<Id, PATIENT__c> patients = new Map<Id, PATIENT__c>(
        [SELECT Id, Name, Email__c FROM PATIENT__c WHERE Id IN :versionToPatient.values()]
    );

    // Step 6: Group attachments by patient
    Map<Id, List<Messaging.EmailFileAttachment>> attachmentsByPatient = new Map<Id, List<Messaging.EmailFileAttachment>>();

    for (ContentVersion version : versions) {
        Id patientId = versionToPatient.get(version.Id);
        if (patientId == null) continue;

        // Determine MIME type
        String ext = version.FileExtension != null ? version.FileExtension.toLowerCase() : '';
        String contentType;

        if (ext == 'pdf') contentType = 'application/pdf';
        else if (ext == 'docx') contentType = 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
        else if (ext == 'csv') contentType = 'text/csv';
        else if (ext == 'jpg' || ext == 'jpeg') contentType = 'image/jpeg';
        else if (ext == 'png') contentType = 'image/png';
        else contentType = 'application/octet-stream';

        Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
        attachment.setFileName(version.Title + '.' + ext);
        attachment.setBody(version.VersionData);
        attachment.setContentType(contentType);

        if (!attachmentsByPatient.containsKey(patientId)) {
            attachmentsByPatient.put(patientId, new List<Messaging.EmailFileAttachment>());
        }
        attachmentsByPatient.get(patientId).add(attachment);
    }

    // Step 7: Send emails
    List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();

    for (Id patientId : attachmentsByPatient.keySet()) {
        PATIENT__c patient = patients.get(patientId);
        if (patient == null || String.isBlank(patient.Email__c)) continue;

        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        email.setToAddresses(new String[] { patient.Email__c });
        email.setSubject('Your Test Reports Are Ready');
        email.setPlainTextBody('Hi ' + patient.Name + ',\n\nYour test reports have been uploaded. Please find the attached files.');

        email.setFileAttachments(attachmentsByPatient.get(patientId));
        emails.add(email);
    }

    if (!emails.isEmpty()) {
        Messaging.sendEmail(emails);
    }
}