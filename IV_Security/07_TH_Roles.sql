USE TeaHouseDB;
GO

CREATE ROLE TeaManager;
CREATE ROLE TeaClient;



GRANT EXECUTE ON AddOrUpdateEvent TO TeaManager;
GRANT EXECUTE ON ChangeBookingStatus TO TeaManager;
GRANT EXECUTE ON AddCustomerGroup TO TeaManager;
GRANT EXECUTE ON SetMasterSchedule TO TeaManager;
GRANT EXECUTE ON AddMemberToGroup TO TeaManager;
GRANT EXECUTE ON BookGroupForEvent TO TeaManager; 
GRANT EXECUTE ON GetTicketForBooking TO TeaManager;

GRANT EXECUTE ON RegisterNewClient TO TeaClient;
GRANT EXECUTE ON GetAvailableEvents TO TeaClient;
GRANT EXECUTE ON CreateNewBooking TO TeaClient;

DENY SELECT ON Users TO TeaClient;
DENY SELECT ON Booking TO TeaClient;
DENY SELECT ON Schedule TO TeaClient;
GO

----------------------------------------------------------------------------------------------------------------------------------------------------------------

CREATE LOGIN TestLogin WITH PASSWORD = '123';
CREATE USER TestUser FOR LOGIN TestLogin;


ALTER ROLE TeaClient ADD MEMBER TestUser;
GO