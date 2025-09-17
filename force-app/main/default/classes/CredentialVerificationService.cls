global with sharing class CredentialVerificationService {
    /**
     * Constants representing different outcomes of credential verification.
     */
    public static final String NO_RECORD_FOUND = 'No record found';
    public static final String VALID = 'Valid';
    public static final String NEEDS_RENEWAL = 'Needs Renewal';

    /**
     * Verifies the validity of a certification for a given last name and certification name.
     *
     * @param lastName The last name of the contact to search for.
     * @param certificationName The name of the certification to verify.
     * @return A string indicating the verification result ('Valid', 'Needs Renewal', or 'No record found').
     */
    webService static String verifyCredential(
        String lastName,
        String certificationName
    ) {
        // Query for the contact based on last name
        List<Contact> contacts = [
            SELECT Id
            FROM Contact
            WHERE LastName = :lastName
            LIMIT 1
        ];

        if (contacts.isEmpty()) {
            return NO_RECORD_FOUND;
        }

        // Query for the contact certification linked to the contact
        List<Contact_Certification__c> certifications = [
            SELECT isActive__c
            FROM Contact_Certification__c
            WHERE Contact__c = :contacts[0].Id AND Name = :certificationName
            LIMIT 1
        ];

        if (certifications.isEmpty()) {
            return NO_RECORD_FOUND;
        }

        // Check the isActive__c field to determine the validity of the certification
        if (certifications[0].isActive__c) {
            return VALID;
        } else {
            return NEEDS_RENEWAL;
        }
    }
}
