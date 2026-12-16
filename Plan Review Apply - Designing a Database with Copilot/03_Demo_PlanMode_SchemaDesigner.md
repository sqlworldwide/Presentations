# 03 - Plan, build, review, apply, evolve

```
03_Demo_PlanMode_SchemaDesigner.md
VS Code: Plan mode, then Schema Designer with Copilot - build, diff, review, apply, evolve (about 10 minutes)
Derived from AI in the SQL World, PASS Summit West 2026
Written by Taiob Ali with assistance from Claude
taiob@sqlworldwide.com
https://bsky.app/profile/sqlworldwide.bsky.social
https://sqlworldwide.com/
https://www.linkedin.com/in/sqlworldwide/

Last Modified
December 16, 2026
```

## Before you start
- Run `02_Setup_Database.sql`. You should have an empty `LibraryDemo`.
- In VS Code window 1, open the `VSCodeWorkspace` folder (File > Open Folder).
- In window 2 (File > New Window), open `04_Verify_Schema.sql` and connect to your instance.

## Steps
1. **Connect.**
    - In the MSSQL Connections view, connect to your instance and expand it to `LibraryDemo`.

2. **Read the rules.**
    - In the Explorer, open `.github/instructions/tsql-conventions.instructions.md`.
    - These rules are written once, in the repo. Copilot follows them and you check its work against them.

3. **Plan.**
    - In Copilot Chat, stay in Agent mode and paste:
      ```
      /plan Plan the database schema for a small library with exactly these five tables and columns. dbo.Book: Title nvarchar(300). dbo.Author: AuthorName nvarchar(200). dbo.BookAuthor: BookID and AuthorID, so a book can have several authors. dbo.Member: MemberName nvarchar(200). dbo.BookLoan: BookID, MemberID, LoanDate date, DueDate date, ReturnDate date NULL; a NULL ReturnDate means the loan is active. Follow the repo's T-SQL conventions: identity key named <TableName>ID, CreatedAt with its default, and ModifiedAt on every table. Make every business column NOT NULL except ReturnDate. Include primary keys and foreign keys, and no other constraints besides the CreatedAt default. Keep the plan to one page. Save it as plan.md in the root of the VSCodeWorkspace folder.
      ```
    - If it asks a question, answer in favour of the conventions file.
    - Open the full plan and read it.
    - Select the arrow next to **Implement Plan**, then **Approve Plan Only**. Do not choose Autopilot.
    - Copilot waits for a prompt before saving. Send:
      ```
      Save the approved plan as plan.md in the root of the VSCodeWorkspace folder. Do not run any SQL.
      ```
    - Confirm `plan.md` appears in `VSCodeWorkspace`. If Copilot asks to run SQL, decline.
    - Planning does not touch the database.

4. **Build.**
    - Right-click `LibraryDemo` > **Visualize and Design Schema**, then select **Chat** in the toolbar.
    - Copilot asks "What would you like to explore or change?". Paste this in that box and select **Submit**:
      ```
      Based on #file:plan.md, add all the tables, primary keys and foreign keys to this schema design. Schema only: skip any application layer items from the plan.
      ```
    - When it asks "Apply these schema designer edits?", choose **Yes**. This updates the canvas only, not the database.

5. **See the diff.**
    - Select **Show Changes**, then the **Changes** tab.
    - **Schema Changes** lists each change.
    - **Schema Diff** shows the T-SQL: green lines are added, red lines are removed.

6. **Review.**
    - Open the **Copilot Changes** tab.
    - Step through the cards with the arrows.
    - Check each card against the rules file: `<TableName>ID` identity key, `CreatedAt` and `ModifiedAt` on every table, `nvarchar` for text.

7. **Accept.**
    - Select **Accept** on each change, or **Accept All**.

8. **Show Definition.**
    - Select **Show Definition** (the `</>` button after **Apply Changes**), or open the **Definition** tab.
    - It shows the read-only T-SQL for the design.

9. **Check that nothing is applied.**
    - In window 2, run `04_Verify_Schema.sql` step 1.
    - Expect no rows. Nothing has reached the database.

10. **Apply.**
    - Select **Apply Changes**.
    - Read the report (Highlights, User actions, Supporting actions).
    - Tick **I have read the summary and understand the potential risks.**
    - Select **Open Publish Script** and read it.
    - Select **Publish**.
    - When "Changes published successfully" appears, select **Continue Editing**.

11. **Check the database.**
    - In window 2, run `04_Verify_Schema.sql` steps 1 to 3.
    - Expect five tables, identity keys, and four foreign keys.

12. **Change the design.**
    - In the Schema Designer chat, send:
      ```
      Add a nullable ISBN column of type NVARCHAR(20) to the Book table.
      ```
    - Choose **Yes** to apply the edit to the design (canvas only).
    - In the **Copilot Changes** tab, review and **Accept** the change.
    - Select the pencil icon on `dbo.Book`.
    - On the `Title` row, select **...** to open Advanced options.
    - Set **Max Length** to `500`, press **Tab**, and select **Save**.
    - Select **Show Changes**.
    - **Schema Changes** lists "Modified column 'Title'".
    - **Schema Diff** shows the red `nvarchar(300)` line and the green `nvarchar(500)` line.

13. **Apply again.**
    - Select **Apply Changes**, then **Open Publish Script**.
    - It contains `ALTER TABLE [dbo].[Book] ALTER COLUMN [Title] NVARCHAR (500) NOT NULL;`
    - Select **Publish**, then **Continue Editing**.

14. **Check the change.**
    - In window 2, run `04_Verify_Schema.sql` steps 4 and 5.
    - `Title` is 500 wide. `ISBN` is `nvarchar(20)` and nullable.
    - Orphan rows are rejected, then rolled back.

15. **Remember.**
    - The plan is the spec. Copilot proposes. You read the diff and the script. Only **Apply Changes** changes the database.

## Start over
- Run `02_Setup_Database.sql`.
- Delete `VSCodeWorkspace\plan.md` (keep `.github`).
- Close the Schema Designer tab.

## Learn more
- Schema Designer: https://learn.microsoft.com/en-us/sql/tools/visual-studio-code-extensions/mssql/mssql-schema-designer
- GitHub Copilot in Schema Designer: https://learn.microsoft.com/en-us/sql/tools/visual-studio-code-extensions/mssql/mssql-schema-designer-copilot
- Microsoft's advice: "Always review generated SQL and schema changes before publishing to your database."
