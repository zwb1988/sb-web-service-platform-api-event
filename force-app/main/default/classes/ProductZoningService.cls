/**
 * ProductZoningService is a RESTful service that handles requests related to product zoning.
 * It maps to the URL '/ProductZoning/*' and provides functionality to retrieve permissible fly zones
 * based on the product code and country code provided in the request.
 */
@RestResource(urlMapping='/ProductZoning/*')
global with sharing class ProductZoningService {
    
    /**
     * Constants to provide error messages.
     */
    public static final String INVALID_MISSING_PRODUCT_CODE = 'ProductCode is missing or doesn\'t exist';
    public static final String LOCAL_AUTH_CONFIRM = 'Confirm with the local authorities';

    /**
     * Handles GET requests to retrieve permissible fly zone for a given product code and country code.
     *
     * @return String - The permissible fly zone or an error message if the product code is missing
     *         or doesn't exist, or if there are no permissible zones for the specified country code.
     */
    @HttpGet
    global static string doGet() {
        // Retrieve the current request context
        RestRequest request = RestContext.request;
        
        // Retrieve the country code from the request headers or default to 'US' if not provided.
        String countryCode = request.headers.get('CountryCode');
        System.debug('*** Country code: ' + countryCode);
        if (String.isBlank(countryCode)) {
            countryCode = 'US';
        }

        // Retrieve the product code from the request parameters.
        Map<String, String> params = request.params;
        String productCode = params.get('ProductCode');
        System.debug('*** Product code:' + productCode);
        
        // Validate if the product code is provided and exists in the database.
        if (String.isBlank(productCode)){
            return INVALID_MISSING_PRODUCT_CODE;
        }

        List<Product2> products = [
            SELECT Id, Family
            FROM Product2
            WHERE ProductCode = :productCode
        ];

        if (products.isEmpty()) {
            return INVALID_MISSING_PRODUCT_CODE;
        }

        Product2 currentProduct = products[0];

        // Retrieve permissible fly zones based on the country code and product family.
        List<Product_Geo_Mapping__mdt> permissibleZones = [
            SELECT Permissible_Fly_Zone__c
            FROM Product_Geo_Mapping__mdt
            WHERE Country_Code__c = :countryCode
            AND Product_Family__c = :currentProduct.Family
        ];

        if (permissibleZones.isEmpty()) {
            return LOCAL_AUTH_CONFIRM;
        }

        // Return the permissible fly zone.
        return permissibleZones[0].Permissible_Fly_Zone__c;
    }
} 
