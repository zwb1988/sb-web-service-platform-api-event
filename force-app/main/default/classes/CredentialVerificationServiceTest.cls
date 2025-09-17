@isTest
private class CredentialVerificationServiceTest {
    @isTest
    static void testVerifyCredential() {
        // Setup test data
        Contact testContact = new Contact(LastName = 'Doe');
        insert testContact;

        Certification__c certA = new Certification__c(
            Name = 'Certification A'
        );
        insert certA;

        Certification__c certB = new Certification__c(
            Name = 'Certification B'
        );
        insert certB;

        Contact_Certification__c activeCertification = new Contact_Certification__c(
            Contact__c = testContact.Id,
            Certification__c = certA.Id,
            isActive__c = true,
            Issue_Date__c = System.today().addYears(-1)
        );
        insert activeCertification;

        Contact_Certification__c inactiveCertification = new Contact_Certification__c(
            Contact__c = testContact.Id,
            Certification__c = certB.Id,
            isActive__c = false,
            Issue_Date__c = System.today().addYears(-1)
        );
        insert inactiveCertification;

        activeCertification = [
            SELECT Id, Name
            FROM Contact_Certification__c
            WHERE Id = :activeCertification.Id
        ];
        inactiveCertification = [
            SELECT Id, Name
            FROM Contact_Certification__c
            WHERE Id = :inactiveCertification.Id
        ];
        
        Test.startTest();
        // Test valid certification
        String result = CredentialVerificationService.verifyCredential('Doe', activeCertification.Name);
        Test.stopTest();
        
        Assert.areEqual(CredentialVerificationService.VALID, result);

        // Test certification needs renewal
        result = CredentialVerificationService.verifyCredential('Doe', inactiveCertification.Name);
        Assert.areEqual(CredentialVerificationService.NEEDS_RENEWAL, result);

        // Test no record found for contact
        result = CredentialVerificationService.verifyCredential('Smith', activeCertification.Name);
        Assert.areEqual(CredentialVerificationService.NO_RECORD_FOUND, result);

        // Test no record found for certification
        result = CredentialVerificationService.verifyCredential('Doe', 'Nonexistent Certification');
        Assert.areEqual(CredentialVerificationService.NO_RECORD_FOUND, result);
    }
}
