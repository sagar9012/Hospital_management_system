public with sharing class HospitalController {
    
    // Fetch Patients with their allocated Doctors using Appointment records
    @AuraEnabled(cacheable=true)
    public static List<APPOINTMENT__c> getPatientsWithDoctors() {
        return [
            SELECT Id, Patient_Name__r.Id, Patient_Name__r.Name, 
                   Doctor_Name__r.Id, Doctor_Name__r.Name 
            FROM APPOINTMENT__c
        ];
    }

    // Fetch All Patients
    @AuraEnabled(cacheable=true)
    public static List<PATIENT__c> getPatients() {
        return [SELECT Id, Name FROM PATIENT__c];
    }

    // Fetch All Doctors
    @AuraEnabled(cacheable=true)
    public static List<DOCTOR__c> getDoctors() {
        return [SELECT Id, Name FROM DOCTOR__c];
    }

    // Fetch Appointments for a Specific Patient
    @AuraEnabled(cacheable=true)
    public static List<APPOINTMENT__c> getAppointmentsByPatient(String patientId) {
        return [
            SELECT Id, Patient_Name__r.Name, Doctor_Name__r.Name, Appointment_Date__c
            FROM APPOINTMENT__c
            WHERE Patient_Name__c = :patientId
        ];
    }

    // Create New Appointment
    @AuraEnabled
    public static String bookAppointment(String patientId, String doctorId, Date appointmentDate) {
        try {
            APPOINTMENT__c newAppointment = new APPOINTMENT__c(
                Patient_Name__c = patientId,
                Doctor_Name__c = doctorId,
                Appointment_Date__c = appointmentDate
            );
            insert newAppointment;
            return 'Appointment booked successfully';
        } catch (Exception e) {
            throw new AuraHandledException('Error: ' + e.getMessage());
        }
    }
}