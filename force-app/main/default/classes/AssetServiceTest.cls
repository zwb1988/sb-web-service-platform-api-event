@isTest
private class AssetServiceTest {
    @TestSetup
    static void setupData() {
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        Asset testAsset = new Asset(
            Name = 'Test Asset',
            AccountId = testAccount.Id,
            Asset_Identifier__c = 'Test123',
            Status = 'Active'
        );
        insert testAsset;

        Asset testAsset2 = new Asset(
            Name = 'Test Asset with Insurance',
            AccountId = testAccount.Id,
            Asset_Identifier__c = 'Test456',
            Status = 'Active'
        );
        insert testAsset2;

        Insurance__c insurance = new Insurance__c(
            Asset__c = testAsset2.Id,
            Coverage__c = 'Comprehensive',
            Active__c = true
        );
        insert insurance;
    }

    @isTest
    static void testReportLostDevice_Missing() {
        Test.startTest();

        // Set the mock request
        RestRequest req = new RestRequest();
        RestContext.request = req;

        // Call the method
        String result = AssetService.reportLostDevice('');
        Test.stopTest();
        // Validate the result
        Assert.areEqual(
            AssetService.NO_DEV_FOUND,
            result,
            'Expect no device found message for empty assetIdentifier.'
        );
    }

    @isTest
    static void testReportLostDevice_NoAssetFound() {
        // Prepare the request body with non-existent asset ID
        Test.startTest();

        // Set the mock request
        RestRequest req = new RestRequest();
        RestContext.request = req;

        // Call the method
        String result = AssetService.reportLostDevice('nonexistentId');
        Test.stopTest();
        // Validate the result
        Assert.areEqual(
            AssetService.NO_DEV_FOUND,
            result,
            'Expected no device found message.'
        );
    }

    @isTest
    static void testReportLostDevice_NoCoverage() {
        Test.startTest();
        // Set the mock request
        RestRequest req = new RestRequest();
        RestContext.request = req;

        // Call the method
        String result = AssetService.reportLostDevice('Test123');

        Test.stopTest();
        // Validate the result
        Assert.areEqual(
            AssetService.NO_COVERAGE,
            result,
            'Expected no coverage message.'
        );
        Asset lostAsset = AssetService.getAssetByIdentifier('Test123');
        Assert.areEqual(
            'Lost',
            lostAsset.Status,
            'Status should be set to "Lost"'
        );
    }

    @isTest
    static void testReportLostDevice_ClaimFiled() {
        // Create a claim record for the asset
        Asset currentAsset = AssetService.getAssetByIdentifier('Test456');
        Insurance__c insurance = [
            SELECT Id
            FROM Insurance__c
            WHERE Asset__c = :currentAsset.Id
        ];
        Claim__c claim = new Claim__c(
            Asset__c = currentAsset.Id,
            Insurance__c = insurance.Id,
            Type__c = 'Loss'
        );
        insert claim;

        Test.startTest();
        // Set the mock request
        RestRequest req = new RestRequest();
        RestContext.request = req;

        String result = AssetService.reportLostDevice('Test456');
        Test.stopTest();

        claim = [
            SELECT Id, Name
            FROM Claim__c
            WHERE Id = :claim.Id
        ];

        String response = String.format(
            AssetService.CLAIM_FILED,
            new List<String>{ claim.Name }
        );
        Assert.areEqual(response, result, 'Claim should be filed');
    }

    @isTest
    static void testReportLostDevice_NewClaim() {
        Test.startTest();
        // Set the mock request
        RestRequest req = new RestRequest();
        RestContext.request = req;

        String result = AssetService.reportLostDevice('Test456');
        Test.stopTest();

        Claim__c claim = [
            SELECT Id, Name
            FROM Claim__c
            LIMIT 1
        ];
        Assert.areNotEqual(null, claim, 'New Claim is created');

        Asset currentAsset = AssetService.getAssetByIdentifier('Test456');
        Assert.areEqual('Lost', currentAsset.Status, 'Status should be Lost');
    }
}
