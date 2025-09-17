/**
 * AssetService is a RESTful service that handles operations related to lost devices.
 * It provides functionality to report a device as lost and manage associated claims and insurance.
 */
@RestResource(urlMapping='/lost/*')
global with sharing class AssetService {
    // Constant messages for various responses
    public static final String NO_DEV_FOUND = 'No device found.';
    public static final String CLAIM_FILED = '{0} already filed.';
    public static final String NO_COVERAGE = 'No coverage. Asset status adjusted to Lost.';

    /**
     * Reports a lost device based on the provided asset identifier.
     *
     * @param assetIdentifier The unique identifier of the asset being reported as lost.
     * @return A string message indicating the result of the operation.
     *         - If the asset identifier is blank, returns NO_DEV_FOUND.
     *         - If the asset is not found, returns NO_DEV_FOUND.
     *         - If no insurance coverage is found, updates the asset status to 'Lost' and returns NO_COVERAGE.
     *         - If an existing claim is found, returns a message indicating the claim has already been filed.
     *         - If no existing claims are found, creates a new claim, updates the asset status to 'Lost', and returns the new claim's name.
     */
    @HttpPost
    global static String reportLostDevice(String assetIdentifier){

        // Check if the asset identifier is blank
        if (String.isBlank(assetIdentifier)) {
            return NO_DEV_FOUND;
        }

        // Retrieve the asset using the provided identifier
        Asset currentAsset = getAssetByIdentifier(assetIdentifier);
        // Check if the asset was found
        if (currentAsset == null) {
            return NO_DEV_FOUND;
        }

        // Get associated insurance policies for the asset
        List<Insurance__c> insurances = getCompInsuranceByAssetId(currentAsset.Id);
        // If no insurance is found, update the asset status to 'Lost'
        if (insurances.isEmpty()){
            currentAsset.Status = 'Lost';
            update currentAsset;
            return NO_COVERAGE;
        }

        // Retrieve the first insurance policy
        Id currentInsuranceId = insurances[0].Id;
        // Get any existing claims for the insurance policy
        List<Claim__c> claims = getExistingClaims(currentInsuranceId);
        // If claims exist, return a notification that a claim has already been filed
        if (!claims.isEmpty()){
            String response = String.format(CLAIM_FILED, new List<String> {
                claims[0].Name
            });
            return response;
        } 

        // Create a new claim for the lost asset
        Claim__c newClaim = new Claim__c();
        newClaim.Asset__c = currentAsset.Id;
        newClaim.Insurance__c = currentInsuranceId;
        newClaim.Type__c = 'Loss';
        insert newClaim;

        // Update the asset status to 'Lost'
        currentAsset.Status = 'Lost';
        update currentAsset;

        // Retrieve the newly created claim to return its name
        newClaim = [
            SELECT Id, Name 
            FROM Claim__c 
            WHERE Id = :newClaim.Id
        ];
        return newClaim.Name;
    }

    /**
     * Retrieves an Asset record based on the provided asset identifier.
     *
     * @param assetIdentifier The unique identifier of the asset to be retrieved.
     * @return The Asset record if found; otherwise, returns null.
     */
    @TestVisible
    private static Asset getAssetByIdentifier(String assetIdentifier) {
        List<Asset> assets = [
            SELECT Id, Status
            FROM Asset
            WHERE Asset_Identifier__c = :assetIdentifier
        ];
        if (assets.isEmpty()) {
            return null;
        }
        return assets[0];
    }

    /**
     * Retrieves a list of active comprehensive insurance records associated with the specified asset.
     *
     * @param assetId The unique identifier of the asset for which comprehensive insurance records are to be retrieved.
     * @return A list of active comprehensive Insurance__c records associated with the provided asset ID.
     */
    private static List<Insurance__c> getCompInsuranceByAssetId(Id assetId) {
        List<Insurance__c> insurances = [
            SELECT Id
            FROM Insurance__c
            WHERE Asset__c = :assetId
            AND Coverage__c = 'Comprehensive'
            AND Active__c = TRUE
        ];
        return insurances;
    }

    /**
     * Retrieves existing claims associated with a given insurance identifier.
     *
     * @param insuranceIds The unique identifier of the insurance for which claims are to be retrieved.
     * @return A list of Claim__c records associated with the provided insurance ID.
     */
    private static List<Claim__c> getExistingClaims(Id insuranceIds) {
        return [
            SELECT Id, Name
            FROM Claim__c
            WHERE Insurance__c = :insuranceIds
        ];
    }
}