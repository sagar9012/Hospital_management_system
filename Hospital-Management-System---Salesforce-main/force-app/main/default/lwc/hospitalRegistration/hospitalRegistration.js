import { NavigationMixin } from 'lightning/navigation';
import { LightningElement, wire, track } from 'lwc';
import getPatients from '@salesforce/apex/HospitalController.getPatients';
import getDoctors from '@salesforce/apex/HospitalController.getDoctors';
import bookAppointment from '@salesforce/apex/HospitalController.bookAppointment';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class HospitalRegistration extends NavigationMixin(LightningElement) {
    @track patientOptions = [];
    @track doctorOptions = [];
    selectedPatient;
    selectedDoctor;
    appointmentDate;


    // Fetch All Patients
    @wire(getPatients)
    wiredPatients({ data, error }) {
        if (data) {
            const patientsList = [...data]; // Clone the wire data into a normal array
            this.patientOptions = patientsList
                .sort((a, b) => a.Name.toLowerCase().localeCompare(b.Name.toLowerCase()))
                .map(patient => ({
                    label: patient.Name,
                    value: patient.Id
                }));
        } else if (error) {
            console.error('Error fetching Patients:', error);
        }
    }
    

    // Fetch All Doctors
    @wire(getDoctors)
    wiredDoctors({ data, error }) {
        if (data) {
            const doctorsList = [...data];
            this.doctorOptions = doctorsList
                .sort((a, b) => {
                    const nameA = a.Name.replace(/^Dr\.\s*/, '').toLowerCase();
                    const nameB = b.Name.replace(/^Dr\.\s*/, '').toLowerCase();
                    return nameA.localeCompare(nameB);
                })
                .map(doctor => ({
                    label: doctor.Name,
                    value: doctor.Id
                }));
        } else if (error) {
            console.error('Error fetching Doctors:', error);
        }
    }
    
    

    handlePatientChange(event) {
        this.selectedPatient = event.detail.value;
    }

    handleDoctorChange(event) {
        this.selectedDoctor = event.detail.value;
    }

    handleDateChange(event) {
        this.appointmentDate = event.detail.value;
    }

    handleNewPatient() {
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'PATIENT__c',
                actionName: 'new'
            }
        });
    }

    handleNewDoctor() {
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'DOCTOR__c',
                actionName: 'new'
            }
        });
    }

    handleNewAppointment() {
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'APPOINTMENT__c',
                actionName: 'new'
            }
        });
    }

    // Book Appointment
    bookAppointment() {
        if (!this.selectedPatient || !this.selectedDoctor || !this.appointmentDate) {
            this.showToast('Error', 'Please select all fields', 'error');
            return;
        }

        bookAppointment({ 
            patientId: this.selectedPatient, 
            doctorId: this.selectedDoctor, 
            appointmentDate: this.appointmentDate 
        })
        .then(result => {
            this.showToast('Success', result, 'success');
        })
        .catch(error => {
            this.showToast('Error', error.body.message, 'error');
        });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({
            title,
            message,
            variant
        }));
    }
}
