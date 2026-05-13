CREATE TABLE novus_wp17_feedback (
    ID INT IDENTITY(1,1) PRIMARY KEY,
    ClientEmail NVARCHAR(255),
    TicketID NVARCHAR(255),
    Feedback NVARCHAR(MAX),
    SubmittedAt DATETIME DEFAULT GETDATE()
);