@isTest
private class ProductZoningServiceTest {
    @testSetup
    static void setup() {
        Product2 testProduct = new Product2(Name = 'Test Product', ProductCode = 'TEST123', Family='Fixed-Wing', IsActive = true);
        insert testProduct;
    }

    @isTest
    static void testDoGet_ValidProductCode() {
        Test.startTest();
        // Create a mock request
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/ProductZoning/';
        req.httpMethod = 'GET';
        req.params.put('ProductCode', 'TEST123');
        RestContext.request = req;
        RestContext.request.headers.put('CountryCode', 'AU');

        // Call the method
        String response = ProductZoningService.doGet();
        Test.stopTest();

        // Verify the response
        Assert.areEqual('Authorized', response, 'Authorized');
    }

    @isTest
    static void testDoGet_MissingProductCode() {
        Test.startTest();
        // Create a mock request
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/ProductZoning/';
        req.httpMethod = 'GET';
        req.params.put('ProductCode', '');
        RestContext.request = req;

        // Call the method
        String response = ProductZoningService.doGet();
        Test.stopTest();

        // Verify the response
        Assert.areEqual(ProductZoningService.INVALID_MISSING_PRODUCT_CODE, response, 'Expected missing product code message');
    }

    @isTest
    static void testDoGet_InvalidProductCode() {
        Test.startTest();
        // Create a mock request
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/ProductZoning/';
        req.httpMethod = 'GET';
        req.params.put('ProductCode', 'does not exist');
        RestContext.request = req;

        // Call the method
        String response = ProductZoningService.doGet();
        Test.stopTest();

        // Verify the response
        Assert.areEqual(ProductZoningService.INVALID_MISSING_PRODUCT_CODE, response, 'Expected invalid product code message');
    }

    @isTest
    static void testDoGet_MissingCountryCode() {
        Test.startTest();
        // Create a mock request
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/ProductZoning/';
        req.httpMethod = 'GET';
        req.params.put('ProductCode', 'TEST123');
        RestContext.request = req;

        // Simulate missing CountryCode in headers
        RestContext.request.headers.put('CountryCode', null);

        // Call the method
        String response = ProductZoningService.doGet();
        Test.stopTest();

        // Verify the response
        Assert.areEqual('Regulated', response, 'Expected response to be Regulated for valid product code _ missing country code');
    }

    @isTest
    static void testDoGet_LocalConfirmation() {
        Product2 testProduct = new Product2(Name = 'Test Product2', ProductCode = 'TEST456', Family='Fixed-Wing', IsActive = true);
        insert testProduct;

        Test.startTest();
        // Create a mock request
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/ProductZoning/';
        req.httpMethod = 'GET';
        req.params.put('ProductCode', 'TEST456');
        RestContext.request = req;

        RestContext.request.headers.put('CountryCode', 'CN');

        // Call the method
        String response = ProductZoningService.doGet();
        Test.stopTest();

        // Verify the response
        Assert.areEqual(ProductZoningService.LOCAL_AUTH_CONFIRM, response, 'Expected local authority confirmation message');
    }

}
