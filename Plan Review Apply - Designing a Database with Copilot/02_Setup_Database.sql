/************************************************************
02_Setup_Database.sql
Creates an empty LibraryDemo database for the Schema Designer demo (03)
Extended demo - derived from AI in the SQL World, PASS Summit West 2026
Written by Taiob Ali with assistance from Claude
taiob@sqlworldwide.com
https://bsky.app/profile/sqlworldwide.bsky.social
https://sqlworldwide.com/
https://www.linkedin.com/in/sqlworldwide/

Last Modified
December 16, 2026

Run this script first. Run it again to start over.
To run: connect to your SQL Server instance in VS Code, then press Ctrl+Shift+E.
************************************************************/

USE [master];
GO

/*
1. Drop and recreate the empty database.
*/
IF DB_ID(N'LibraryDemo') IS NOT NULL
BEGIN
  ALTER DATABASE [LibraryDemo] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
  DROP DATABASE [LibraryDemo];
END;
GO

CREATE DATABASE [LibraryDemo];
GO

/*
2. Check. Expect LibraryDemo ONLINE and TableCount 0.
*/
SELECT
  name,
  state_desc,
  compatibility_level
FROM sys.databases
WHERE name = N'LibraryDemo';
GO

SELECT
  COUNT(*) AS TableCount
FROM [LibraryDemo].sys.tables;
GO
