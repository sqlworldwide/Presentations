# Plan, Review, Apply: Designing a Database with Copilot

```
01_Start_Here.md
Demo files - GitHub Copilot in VS Code takes an empty database to a working schema
Derived from AI in the SQL World, PASS Summit West 2026
Written by Taiob Ali with assistance from Claude
taiob@sqlworldwide.com
https://bsky.app/profile/sqlworldwide.bsky.social
https://sqlworldwide.com/
https://www.linkedin.com/in/sqlworldwide/

Last Modified
December 16, 2026
```

You will plan a small library database with Copilot, review the proposed changes, apply them, then change the design.

## Source code
https://github.com/sqlworldwide/Presentations/tree/master/Plan%20Review%20Apply%20-%20Designing%20a%20Database%20with%20Copilot

## You need
- VS Code with the **MSSQL** extension and **GitHub Copilot Chat**
- A SQL Server instance where you can create a database

## Follow the files in order
| # | File | What you do |
|---|---|---|
| 1 | `01_Start_Here.md` | Read this page. |
| 2 | `02_Setup_Database.sql` | Run it to create an empty `LibraryDemo` database. |
| 3 | `03_Demo_PlanMode_SchemaDesigner.md` | Follow the steps. |
| 4 | `04_Verify_Schema.sql` | Run the steps that file 3 points to. |

`VSCodeWorkspace\` holds the Copilot rules file. File 3 tells you when to open it.

## Start over
Run `02_Setup_Database.sql` again and delete `VSCodeWorkspace\plan.md`.
