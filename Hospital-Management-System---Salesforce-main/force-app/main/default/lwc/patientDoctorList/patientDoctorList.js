import { LightningElement, wire, track } from 'lwc';
import getPatientsWithDoctors from '@salesforce/apex/HospitalController.getPatientsWithDoctors';

export default class PatientDoctorList extends LightningElement {
    @track appointments;
    @track error;

    columns = [
        {
            label: 'Patient Name',
            fieldName: 'patientUrl',
            type: 'url',
            typeAttributes: {
                label: { fieldName: 'patientName' },
                target: '_blank'
            }
        },
        {
            label: 'Doctor Name',
            fieldName: 'doctorUrl',
            type: 'url',
            typeAttributes: {
                label: { fieldName: 'doctorName' },
                target: '_blank'
            }
        }
    ];

  @wire(getPatientsWithDoctors)
  wiredAppointments({ error, data }) {
    if (data) {
        const mappedAppointments = data.map(record => ({
            Id: record.Id,
            patientName: record.Patient_Name__r ? record.Patient_Name__r.Name : 'N/A',
            patientUrl: record.Patient_Name__r ? '/' + record.Patient_Name__r.Id : '#',
            doctorName: record.Doctor_Name__r ? record.Doctor_Name__r.Name : 'N/A',
            doctorUrl: record.Doctor_Name__r ? '/' + record.Doctor_Name__r.Id : '#'
        }));

        // Now sort the mapped data by patientName
        mappedAppointments.sort((a, b) => {
            return a.patientName.toLowerCase().localeCompare(b.patientName.toLowerCase());
        });

        this.appointments = mappedAppointments;
        this.error = undefined;
    } else if (error) {
        this.error = 'Error fetching data';
        this.appointments = undefined;
    }
  }

}
