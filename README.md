# CaseZero - Forensic Science Learning System

An ASP.NET Web Forms (.NET Framework 4.8) forensic science training and case simulation web app backed by SQL Server LocalDB.

## What It Does
- Role-based login & registration with SHA-256 password hashing (Guest, Trainee, Admin)
- 4 forensic study units (Dactyloscopy, Serology/BPA, Trace Evidence, Ballistics) with a gateway quiz
- Interactive crime scene with clickable evidence hotspots and a 911 audio dispatch player
- Evidence lab for classifying collected clues, suspect dossiers, and automated verdict grading
- Admin console for managing lessons, user accounts, and case scores

## How to Run
1. Open `ProjectLocard.sln` in Visual Studio and press `Ctrl + F5`, or run `RUN_APP.bat` (requires IIS Express and SQL Server LocalDB).
2. Open `http://localhost:51829/Default.aspx`.

Demo logins:
- Cadet: `trainee1` / `pass123`
- Admin: `admin1` / `admin123`

## Screenshots
<img width="1920" height="1080" alt="image" src="https://github.com/user-attachments/assets/50c36442-6ccc-41cb-8736-d595637cbf78" />
<img width="1920" height="1080" alt="image" src="https://github.com/user-attachments/assets/8f0fdd9b-7355-4a01-acc3-f9dd7eed7be8" />
<img width="1904" height="1078" alt="image" src="https://github.com/user-attachments/assets/bd223854-bb19-4a41-8cb1-a6fe2efda2d8" />
