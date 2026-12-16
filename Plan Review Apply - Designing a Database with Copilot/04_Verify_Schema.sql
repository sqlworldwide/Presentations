/************************************************************
04_Verify_Schema.sql
Check what is really in LibraryDemo (read-only, except step 5, which rolls back)
Extended demo - derived from AI in the SQL World, PASS Summit West 2026
Written by Taiob Ali with assistance from Claude
taiob@sqlworldwide.com
https://bsky.app/profile/sqlworldwide.bsky.social
https://sqlworldwide.com/
https://www.linkedin.com/in/sqlworldwide/

Last Modified
December 16, 2026

Open this file in a second VS Code window (File > New Window) and connect to your SQL Server instance.
To run a step: select its code, then press Ctrl+Shift+E.
03_Demo tells you which step to run, and when.
Tables checked: Book, Author, BookAuthor, Member, BookLoan.
If Copilot used different table or column names, change them in step 5.
************************************************************/

USE [LibraryDemo];
GO

/*
1. Which tables exist?
   Before Apply Changes: no rows. The diff was only a proposal.
   After Apply Changes: five tables.
*/
SELECT
  s.name AS SchemaName,
  t.name AS TableName,
  t.create_date AS CreatedOn
FROM sys.tables AS t
INNER JOIN sys.schemas AS s
  ON s.schema_id = t.schema_id
ORDER BY
  s.name,
  t.name;
GO

/*
2. Columns. Check them against the conventions file:
   int identity key, CreatedAt, ModifiedAt, nvarchar for text.
*/
SELECT
  t.name AS TableName,
  c.column_id AS Position,
  c.name AS ColumnName,
  TYPE_NAME(c.user_type_id) AS DataType,
  CASE
    WHEN c.max_length = -1 THEN -1
    WHEN TYPE_NAME(c.user_type_id) IN (N'nvarchar', N'nchar') THEN c.max_length / 2
    ELSE c.max_length
  END AS MaxLength,
  c.is_nullable AS IsNullable,
  c.is_identity AS IsIdentity,
  dc.definition AS DefaultDefinition
FROM sys.tables AS t
INNER JOIN sys.columns AS c
  ON c.object_id = t.object_id
LEFT JOIN sys.default_constraints AS dc
  ON dc.parent_object_id = c.object_id
  AND dc.parent_column_id = c.column_id
ORDER BY
  t.name,
  c.column_id;
GO

/*
3. Primary keys, unique constraints and foreign keys.
*/
SELECT
  OBJECT_NAME(kc.parent_object_id) AS TableName,
  kc.type_desc AS ConstraintType,
  kc.name AS ConstraintName,
  STRING_AGG(c.name, N', ') WITHIN GROUP (ORDER BY ic.key_ordinal) AS KeyColumns
FROM sys.key_constraints AS kc
INNER JOIN sys.index_columns AS ic
  ON ic.object_id = kc.parent_object_id
  AND ic.index_id = kc.unique_index_id
  AND ic.is_included_column = 0
INNER JOIN sys.columns AS c
  ON c.object_id = ic.object_id
  AND c.column_id = ic.column_id
GROUP BY
  kc.parent_object_id,
  kc.type_desc,
  kc.name
ORDER BY
  TableName,
  ConstraintType;
GO

SELECT
  OBJECT_NAME(fk.parent_object_id) AS ChildTable,
  pc.name AS ChildColumn,
  OBJECT_NAME(fk.referenced_object_id) AS ParentTable,
  rc.name AS ParentColumn,
  fk.name AS ForeignKeyName,
  fk.delete_referential_action_desc AS OnDelete
FROM sys.foreign_keys AS fk
INNER JOIN sys.foreign_key_columns AS fkc
  ON fkc.constraint_object_id = fk.object_id
INNER JOIN sys.columns AS pc
  ON pc.object_id = fkc.parent_object_id
  AND pc.column_id = fkc.parent_column_id
INNER JOIN sys.columns AS rc
  ON rc.object_id = fkc.referenced_object_id
  AND rc.column_id = fkc.referenced_column_id
ORDER BY
  ChildTable,
  ForeignKeyName;
GO

/*
4. After the evolve round: what changed?
   Expect Book.ISBN (nvarchar 20, nullable) and Book.Title widened to nvarchar 500.
*/
SELECT
  t.name AS TableName,
  c.name AS ColumnName,
  TYPE_NAME(c.user_type_id) AS DataType,
  CASE
    WHEN c.max_length = -1 THEN -1
    WHEN TYPE_NAME(c.user_type_id) IN (N'nvarchar', N'nchar') THEN c.max_length / 2
    ELSE c.max_length
  END AS MaxLength,
  c.is_nullable AS IsNullable
FROM sys.tables AS t
INNER JOIN sys.columns AS c
  ON c.object_id = t.object_id
WHERE t.name = N'Book'
  AND c.name IN (N'Title', N'ISBN')
ORDER BY
  c.column_id;
GO

/*
5. Do the foreign keys work?
   Runs inside a transaction and rolls back: the database ends up exactly as it was.
   A table variable keeps its rows after a rollback, so the results survive.
   Expected: the two valid rows are ACCEPTED, the three orphan rows are REJECTED.
*/
SET XACT_ABORT OFF;

DECLARE @Results TABLE
(
  TestName nvarchar(100) NOT NULL,
  Expected nvarchar(20) NOT NULL,
  Outcome nvarchar(20) NOT NULL,
  Detail nvarchar(2048) NULL
);

DECLARE
  @BookID int,
  @AuthorID int,
  @MemberID int;

IF OBJECT_ID(N'dbo.Book', N'U') IS NULL
  OR OBJECT_ID(N'dbo.Author', N'U') IS NULL
  OR OBJECT_ID(N'dbo.BookAuthor', N'U') IS NULL
  OR OBJECT_ID(N'dbo.Member', N'U') IS NULL
  OR OBJECT_ID(N'dbo.BookLoan', N'U') IS NULL
BEGIN
  INSERT INTO @Results (TestName, Expected, Outcome, Detail)
  VALUES (N'The five tables exist', N'EXIST', N'MISSING', N'Run this step after Apply Changes.');
END
ELSE
BEGIN
  BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Book (Title)
    VALUES (N'Demo Book');
    SET @BookID = SCOPE_IDENTITY();

    INSERT INTO dbo.Author (AuthorName)
    VALUES (N'Demo Author');
    SET @AuthorID = SCOPE_IDENTITY();

    INSERT INTO dbo.Member (MemberName)
    VALUES (N'Demo Member');
    SET @MemberID = SCOPE_IDENTITY();

    BEGIN TRY
      INSERT INTO dbo.BookAuthor (BookID, AuthorID)
      VALUES (@BookID, @AuthorID);
      INSERT INTO @Results (TestName, Expected, Outcome, Detail)
      VALUES (N'Link a book to an author', N'ACCEPTED', N'ACCEPTED', NULL);
    END TRY
    BEGIN CATCH
      INSERT INTO @Results (TestName, Expected, Outcome, Detail)
      VALUES (N'Link a book to an author', N'ACCEPTED', N'REJECTED', ERROR_MESSAGE());
    END CATCH;

    BEGIN TRY
      INSERT INTO dbo.BookLoan (BookID, MemberID, LoanDate, DueDate)
      VALUES (@BookID, @MemberID, '20261112', '20261126');
      INSERT INTO @Results (TestName, Expected, Outcome, Detail)
      VALUES (N'Valid loan', N'ACCEPTED', N'ACCEPTED', NULL);
    END TRY
    BEGIN CATCH
      INSERT INTO @Results (TestName, Expected, Outcome, Detail)
      VALUES (N'Valid loan', N'ACCEPTED', N'REJECTED', ERROR_MESSAGE());
    END CATCH;

    BEGIN TRY
      INSERT INTO dbo.BookLoan (BookID, MemberID, LoanDate, DueDate)
      VALUES (-1, @MemberID, '20261112', '20261126');
      INSERT INTO @Results (TestName, Expected, Outcome, Detail)
      VALUES (N'Loan for a book that does not exist', N'REJECTED', N'ACCEPTED', N'No foreign key from BookLoan to Book.');
    END TRY
    BEGIN CATCH
      INSERT INTO @Results (TestName, Expected, Outcome, Detail)
      VALUES (N'Loan for a book that does not exist', N'REJECTED', N'REJECTED', ERROR_MESSAGE());
    END CATCH;

    BEGIN TRY
      INSERT INTO dbo.BookLoan (BookID, MemberID, LoanDate, DueDate)
      VALUES (@BookID, -1, '20261112', '20261126');
      INSERT INTO @Results (TestName, Expected, Outcome, Detail)
      VALUES (N'Loan for a member that does not exist', N'REJECTED', N'ACCEPTED', N'No foreign key from BookLoan to Member.');
    END TRY
    BEGIN CATCH
      INSERT INTO @Results (TestName, Expected, Outcome, Detail)
      VALUES (N'Loan for a member that does not exist', N'REJECTED', N'REJECTED', ERROR_MESSAGE());
    END CATCH;

    BEGIN TRY
      INSERT INTO dbo.BookAuthor (BookID, AuthorID)
      VALUES (@BookID, -1);
      INSERT INTO @Results (TestName, Expected, Outcome, Detail)
      VALUES (N'Link to an author that does not exist', N'REJECTED', N'ACCEPTED', N'No foreign key from BookAuthor to Author.');
    END TRY
    BEGIN CATCH
      INSERT INTO @Results (TestName, Expected, Outcome, Detail)
      VALUES (N'Link to an author that does not exist', N'REJECTED', N'REJECTED', ERROR_MESSAGE());
    END CATCH;

    ROLLBACK TRANSACTION;

    INSERT INTO @Results (TestName, Expected, Outcome, Detail)
    SELECT
      N'Rows left in dbo.Book after the rollback',
      N'0 rows',
      CONCAT(COUNT(*), N' rows'),
      NULL
    FROM dbo.Book;
  END TRY
  BEGIN CATCH
    IF @@TRANCOUNT > 0
      ROLLBACK TRANSACTION;
    INSERT INTO @Results (TestName, Expected, Outcome, Detail)
    VALUES (N'Setup rows', N'ACCEPTED', N'ERROR', ERROR_MESSAGE());
  END CATCH;
END;

SELECT
  TestName,
  Expected,
  Outcome,
  CASE
    WHEN Expected = Outcome THEN N'OK'
    ELSE N'CHECK'
  END AS Status,
  Detail
FROM @Results;
GO
