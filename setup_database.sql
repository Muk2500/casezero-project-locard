-- ProjectLocardDB Setup Script
-- Target: Microsoft SQL Server / LocalDB ((localdb)\MSSQLLocalDB)

IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'ProjectLocardDB')
BEGIN
    CREATE DATABASE [ProjectLocardDB];
    PRINT 'Database [ProjectLocardDB] created successfully.';
END
ELSE
BEGIN
    PRINT 'Database [ProjectLocardDB] already exists.';
END
GO

USE [ProjectLocardDB];
GO

-- 1. Users Table
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Users')
BEGIN
    CREATE TABLE Users (
        UserID          INT IDENTITY(1,1) PRIMARY KEY,
        Username        VARCHAR(50)  NOT NULL UNIQUE,
        PasswordHash    VARCHAR(255) NOT NULL,   -- SHA-256 hash
        Role            VARCHAR(20)  NOT NULL DEFAULT 'Trainee',
        UserType        VARCHAR(20)  NULL,
        Email           VARCHAR(100) NULL,
        TotalScore      INT          NOT NULL DEFAULT 0,
        QuizPassed      BIT          NOT NULL DEFAULT 0
    );
    PRINT 'Table [Users] created.';
END
ELSE IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Users') AND name = 'QuizPassed')
BEGIN
    ALTER TABLE Users ADD QuizPassed BIT NOT NULL DEFAULT 0;
    PRINT 'Column [QuizPassed] added to [Users].';
END
GO

-- 2. Cases Table
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Cases')
BEGIN
    CREATE TABLE Cases (
        CaseID          INT IDENTITY(1,1) PRIMARY KEY,
        Title           VARCHAR(100) NOT NULL,
        Description     VARCHAR(MAX),
        SceneImageURL   VARCHAR(255),
        AudioClueURL    VARCHAR(255),
        CorrectCulprit  VARCHAR(100),
        Difficulty      VARCHAR(20)  DEFAULT 'Easy'
    );
    PRINT 'Table [Cases] created.';
END
GO

-- 3. MasterEvidence Table (Answer Key authored for each Case)
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'MasterEvidence')
BEGIN
    CREATE TABLE MasterEvidence (
        EvidenceID              INT IDENTITY(1,1) PRIMARY KEY,
        CaseID                  INT NOT NULL,
        EvidenceName            VARCHAR(100) NOT NULL,
        CorrectClassification   VARCHAR(100) NOT NULL,
        ImageURL                VARCHAR(255),
        CONSTRAINT FK_MasterEvidence_Cases
            FOREIGN KEY (CaseID) REFERENCES Cases(CaseID) ON DELETE CASCADE
    );
    PRINT 'Table [MasterEvidence] created.';
END
GO

-- 4. TraineeEvidenceLog Table
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'TraineeEvidenceLog')
BEGIN
    CREATE TABLE TraineeEvidenceLog (
        LogID           INT IDENTITY(1,1) PRIMARY KEY,
        UserID          INT NOT NULL,
        EvidenceID      INT NOT NULL,
        TraineeGuess    VARCHAR(100) NULL,
        Notes           VARCHAR(255) NULL,
        IsCorrect       BIT NULL,
        DateLogged      DATETIME NOT NULL DEFAULT GETDATE(),
        CONSTRAINT FK_Log_Users
            FOREIGN KEY (UserID) REFERENCES Users(UserID) ON DELETE CASCADE,
        CONSTRAINT FK_Log_Evidence
            FOREIGN KEY (EvidenceID) REFERENCES MasterEvidence(EvidenceID) ON DELETE CASCADE,
        CONSTRAINT UQ_User_Evidence UNIQUE (UserID, EvidenceID)
    );
    PRINT 'Table [TraineeEvidenceLog] created.';
END
GO

-- 5. CaseSubmissions Table (Graded Case Indictments)
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'CaseSubmissions')
BEGIN
    CREATE TABLE CaseSubmissions (
        SubmissionID    INT IDENTITY(1,1) PRIMARY KEY,
        UserID          INT NOT NULL,
        CaseID          INT NOT NULL,
        AccusedSuspect  VARCHAR(100) NULL,
        FinalVerdict    VARCHAR(100) NULL,
        Justification   VARCHAR(MAX) NULL,
        Score           INT,
        SuspectPts      INT NULL DEFAULT 0,
        CluePts         INT NULL DEFAULT 0,
        ClassPts        INT NULL DEFAULT 0,
        JustPts         INT NULL DEFAULT 0,
        DateSubmitted   DATETIME NOT NULL DEFAULT GETDATE(),
        CONSTRAINT FK_Sub_Users
            FOREIGN KEY (UserID) REFERENCES Users(UserID) ON DELETE CASCADE,
        CONSTRAINT FK_Sub_Cases
            FOREIGN KEY (CaseID) REFERENCES Cases(CaseID) ON DELETE CASCADE,
        CONSTRAINT UQ_Sub_User_Case
            UNIQUE (UserID, CaseID)
    );
    PRINT 'Table [CaseSubmissions] created.';
END
ELSE IF NOT EXISTS (SELECT * FROM sys.objects WHERE name = 'UQ_Sub_User_Case' AND type = 'UQ')
BEGIN
    ALTER TABLE CaseSubmissions ADD CONSTRAINT UQ_Sub_User_Case UNIQUE (UserID, CaseID);
    PRINT 'Constraint [UQ_Sub_User_Case] added to [CaseSubmissions].';
END
GO

IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('CaseSubmissions') AND name = 'SuspectPts')
BEGIN
    ALTER TABLE CaseSubmissions ADD 
        SuspectPts INT NULL DEFAULT 0,
        CluePts    INT NULL DEFAULT 0,
        ClassPts   INT NULL DEFAULT 0,
        JustPts    INT NULL DEFAULT 0;
    PRINT 'Score audit columns added to [CaseSubmissions].';
END
GO

-- 6. AcademyLessons Table (Curriculum Management Module)
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'AcademyLessons')
BEGIN
    CREATE TABLE AcademyLessons (
        LessonID        INT IDENTITY(1,1) PRIMARY KEY,
        UnitCode        VARCHAR(50) NOT NULL,
        Title           NVARCHAR(150) NOT NULL,
        Summary         NVARCHAR(300) NOT NULL,
        ContentText     NVARCHAR(MAX) NOT NULL,
        ImageUrl        NVARCHAR(255) NULL,
        DisplayOrder    INT DEFAULT 1,
        DateCreated     DATETIME DEFAULT GETDATE()
    );
    PRINT 'Table [AcademyLessons] created.';
END
GO

-- Seed Data

-- Seed Case 1
SET IDENTITY_INSERT Cases ON;
IF NOT EXISTS (SELECT 1 FROM Cases WHERE CaseID = 1)
BEGIN
    INSERT INTO Cases (CaseID, Title, Description, SceneImageURL, AudioClueURL, CorrectCulprit, Difficulty)
    VALUES (
        1, 
        'Case CZ-2026-0417: The Archive Breach', 
        'At 21:47 hours, perimeter sensors detected unauthorized entry into the Level 2 Archive Wing. Preliminary inspection reveals ransacked file drawers, a shattered exterior window, and passive blood droplets on the floor.', 
        '~/Images/CrimeScene_Investigation.jpg', 
        '~/Media/crime_scene_dispatch_recording.mp3',
        'M. Voss',
        'Beginner'
    );
    PRINT 'Case 1 inserted.';
END
ELSE
BEGIN
    UPDATE Cases 
    SET Title = 'Case CZ-2026-0417: The Archive Breach',
        Description = 'At 21:47 hours, perimeter sensors detected unauthorized entry into the Level 2 Archive Wing. Preliminary inspection reveals ransacked file drawers, a shattered exterior window, and passive blood droplets on the floor.',
        CorrectCulprit = 'M. Voss',
        Difficulty = 'Beginner',
        SceneImageURL = '~/Images/CrimeScene_Investigation.jpg',
        AudioClueURL = '~/Media/crime_scene_dispatch_recording.mp3'
    WHERE CaseID = 1;
    PRINT 'Case 1 updated.';
END
SET IDENTITY_INSERT Cases OFF;
GO

-- Seed Master Evidence for Case 1
SET IDENTITY_INSERT MasterEvidence ON;

IF NOT EXISTS (SELECT 1 FROM MasterEvidence WHERE EvidenceID = 1)
BEGIN
    INSERT INTO MasterEvidence (EvidenceID, CaseID, EvidenceName, CorrectClassification, ImageURL)
    VALUES (1, 1, 'Coffee Mug Latent Print', 'Loop Pattern', '~/Images/Fingerprint-Patterns-1024x576.jpg');
    PRINT 'MasterEvidence 1 inserted.';
END
ELSE
BEGIN
    UPDATE MasterEvidence 
    SET EvidenceName = 'Coffee Mug Latent Print', 
        CorrectClassification = 'Loop Pattern', 
        ImageURL = '~/Images/Fingerprint-Patterns-1024x576.jpg' 
    WHERE EvidenceID = 1;
    PRINT 'MasterEvidence 1 updated.';
END

IF NOT EXISTS (SELECT 1 FROM MasterEvidence WHERE EvidenceID = 2)
BEGIN
    INSERT INTO MasterEvidence (EvidenceID, CaseID, EvidenceName, CorrectClassification, ImageURL)
    VALUES (2, 1, 'Broken Window Glass Shards', 'Forced Glass Fracture', '~/Images/FORENSICS 3R.webp');
    PRINT 'MasterEvidence 2 inserted.';
END
ELSE
BEGIN
    UPDATE MasterEvidence 
    SET EvidenceName = 'Broken Window Glass Shards', 
        CorrectClassification = 'Forced Glass Fracture', 
        ImageURL = '~/Images/FORENSICS 3R.webp' 
    WHERE EvidenceID = 2;
    PRINT 'MasterEvidence 2 updated.';
END

IF NOT EXISTS (SELECT 1 FROM MasterEvidence WHERE EvidenceID = 3)
BEGIN
    INSERT INTO MasterEvidence (EvidenceID, CaseID, EvidenceName, CorrectClassification, ImageURL)
    VALUES (3, 1, 'Passive Floor Bloodstain', 'Passive Floor Drip', '~/Images/spatter_angles.png');
    PRINT 'MasterEvidence 3 inserted.';
END
ELSE
BEGIN
    UPDATE MasterEvidence 
    SET EvidenceName = 'Passive Floor Bloodstain', 
        CorrectClassification = 'Passive Floor Drip', 
        ImageURL = '~/Images/spatter_angles.png' 
    WHERE EvidenceID = 3;
    PRINT 'MasterEvidence 3 updated.';
END

SET IDENTITY_INSERT MasterEvidence OFF;
GO

-- Seed Test Users (SHA-256 Hashed Passwords)
-- 'pass123'     SHA-256 = 9b8769a4a742959a2d0298c36fb70623f2dfacda8436237df08d8dfd5b37374c
-- 'admin123'    SHA-256 = 240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9

IF NOT EXISTS (SELECT 1 FROM Users WHERE Username = 'trainee1')
BEGIN
    INSERT INTO Users (Username, PasswordHash, Role, UserType, Email, TotalScore)
    VALUES ('trainee1', '9b8769a4a742959a2d0298c36fb70623f2dfacda8436237df08d8dfd5b37374c', 'Trainee', 'Trainee', 'trainee@locard.apu.edu', 0); -- pass123
    PRINT 'User trainee1 inserted.';
END
ELSE
BEGIN
    UPDATE Users 
    SET PasswordHash = '9b8769a4a742959a2d0298c36fb70623f2dfacda8436237df08d8dfd5b37374c', -- pass123
        Role = 'Trainee',
        UserType = 'Trainee', 
        Email = 'trainee@locard.apu.edu' 
    WHERE Username = 'trainee1';
    PRINT 'User trainee1 updated.';
END

IF NOT EXISTS (SELECT 1 FROM Users WHERE Username = 'admin1')
BEGIN
    INSERT INTO Users (Username, PasswordHash, Role, UserType, Email, TotalScore)
    VALUES ('admin1', '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', 'Admin', 'Admin', 'chief@locard.apu.edu', 0);
    PRINT 'User admin1 inserted.';
END
ELSE
BEGIN
    UPDATE Users 
    SET PasswordHash = '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9',
        Role = 'Admin',
        UserType = 'Admin', 
        Email = 'chief@locard.apu.edu' 
    WHERE Username = 'admin1';
    PRINT 'User admin1 updated.';
END
GO

-- Seed AcademyLessons
-- Unit 01: Dactyloscopy
IF NOT EXISTS (SELECT 1 FROM AcademyLessons WHERE UnitCode = 'DACTYLOSCOPY')
BEGIN
    INSERT INTO AcademyLessons (UnitCode, Title, Summary, ContentText, ImageUrl, DisplayOrder, DateCreated)
    VALUES (
        'DACTYLOSCOPY',
        'Unit 01: Dactyloscopy & Friction Ridge Taxonomy',
        'Friction ridge anatomy, Galton minutiae characteristics, Henry classification taxonomy, and chemical latent print enhancement protocols.',
        N'Syllabus Focus: Verify ridge permanence (10th-24th week gestation), differentiate Arch (0 deltas), Loop (1 delta), and Whorl (2 deltas) patterns, and select appropriate chemical reagents (Cyanoacrylate for non-porous, Ninhydrin for porous substrates).',
        '~/Images/Fingerprint-Patterns-1024x576.jpg',
        1,
        GETDATE()
    );
    PRINT 'Lesson DACTYLOSCOPY inserted.';
END
ELSE
BEGIN
    UPDATE AcademyLessons
    SET Title = 'Unit 01: Dactyloscopy & Friction Ridge Taxonomy',
        Summary = 'Friction ridge anatomy, Galton minutiae characteristics, Henry classification taxonomy, and chemical latent print enhancement protocols.',
        ContentText = N'Syllabus Focus: Verify ridge permanence (10th-24th week gestation), differentiate Arch (0 deltas), Loop (1 delta), and Whorl (2 deltas) patterns, and select appropriate chemical reagents (Cyanoacrylate for non-porous, Ninhydrin for porous substrates).',
        ImageUrl = '~/Images/Fingerprint-Patterns-1024x576.jpg',
        DisplayOrder = 1
    WHERE UnitCode = 'DACTYLOSCOPY';
    PRINT 'Lesson DACTYLOSCOPY updated.';
END

-- Unit 02: Serology
IF NOT EXISTS (SELECT 1 FROM AcademyLessons WHERE UnitCode = 'SEROLOGY')
BEGIN
    INSERT INTO AcademyLessons (UnitCode, Title, Summary, ContentText, ImageUrl, DisplayOrder, DateCreated)
    VALUES (
        'SEROLOGY',
        'Unit 02: Forensic Serology & Bloodstain Dynamics',
        'Fluid mechanics, impact velocity dynamics, droplet geometry, and trigonometric point-of-origin calculation in bloodstain pattern analysis.',
        N'Syllabus Focus: Apply the Balthazard trigonometric formula sin(theta) = Width / Length. Note that a circular droplet (W/L = 1.0) confirms a 90-degree perpendicular passive drip at low gravitational velocity (< 1.5 m/s).',
        '~/Images/spatter_angles.png',
        2,
        GETDATE()
    );
    PRINT 'Lesson SEROLOGY inserted.';
END
ELSE
BEGIN
    UPDATE AcademyLessons
    SET Title = 'Unit 02: Forensic Serology & Bloodstain Dynamics',
        Summary = 'Fluid mechanics, impact velocity dynamics, droplet geometry, and trigonometric point-of-origin calculation in bloodstain pattern analysis.',
        ContentText = N'Syllabus Focus: Apply the Balthazard trigonometric formula sin(theta) = Width / Length. Note that a circular droplet (W/L = 1.0) confirms a 90-degree perpendicular passive drip at low gravitational velocity (< 1.5 m/s).',
        ImageUrl = '~/Images/spatter_angles.png',
        DisplayOrder = 2
    WHERE UnitCode = 'SEROLOGY';
    PRINT 'Lesson SEROLOGY updated.';
END

-- Unit 03: Trace Evidence
IF NOT EXISTS (SELECT 1 FROM AcademyLessons WHERE UnitCode = 'TRACE')
BEGIN
    INSERT INTO AcademyLessons (UnitCode, Title, Summary, ContentText, ImageUrl, DisplayOrder, DateCreated)
    VALUES (
        'TRACE',
        'Unit 03: Forensic Glass Fracture Mechanics',
        'Silicate rupture physics, conchoidal Wallner stress marks, the forensic 3R Principle, and fracture boundary termination sequencing.',
        N'Syllabus Focus: Apply the Forensic 3R Principle to fractured silicate glass: Radial cracks form Right angles on the Reverse side of the applied force. Use fracture termination intersections to sequence multiple impacts.',
        '~/Images/FORENSICS 3R.webp',
        3,
        GETDATE()
    );
    PRINT 'Lesson TRACE inserted.';
END
ELSE
BEGIN
    UPDATE AcademyLessons
    SET Title = 'Unit 03: Forensic Glass Fracture Mechanics',
        Summary = 'Silicate rupture physics, conchoidal Wallner stress marks, the forensic 3R Principle, and fracture boundary termination sequencing.',
        ContentText = N'Syllabus Focus: Apply the Forensic 3R Principle to fractured silicate glass: Radial cracks form Right angles on the Reverse side of the applied force. Use fracture termination intersections to sequence multiple impacts.',
        ImageUrl = '~/Images/FORENSICS 3R.webp',
        DisplayOrder = 3
    WHERE UnitCode = 'TRACE';
    PRINT 'Lesson TRACE updated.';
END

-- Unit 04: Ballistics
IF NOT EXISTS (SELECT 1 FROM AcademyLessons WHERE UnitCode = 'BALLISTICS')
BEGIN
    INSERT INTO AcademyLessons (UnitCode, Title, Summary, ContentText, ImageUrl, DisplayOrder, DateCreated)
    VALUES (
        'BALLISTICS',
        'Unit 04: Forensic Ballistics & Striation Matching',
        'Firearm mechanics, internal/external ballistics, striation rifling impressions, and comparative microscopic identification.',
        N'Syllabus Focus: Distinguish manufacturing Class Characteristics (caliber, land/groove count, twist direction) from microscopic Individual Characteristics (random barrel striation toolmarks matched via split-field Comparison Microscopy).',
        NULL,
        4,
        GETDATE()
    );
    PRINT 'Lesson BALLISTICS inserted.';
END
ELSE
BEGIN
    UPDATE AcademyLessons
    SET Title = 'Unit 04: Forensic Ballistics & Striation Matching',
        Summary = 'Firearm mechanics, internal/external ballistics, striation rifling impressions, and comparative microscopic identification.',
        ContentText = N'Syllabus Focus: Distinguish manufacturing Class Characteristics (caliber, land/groove count, twist direction) from microscopic Individual Characteristics (random barrel striation toolmarks matched via split-field Comparison Microscopy).',
        ImageUrl = NULL,
        DisplayOrder = 4
    WHERE UnitCode = 'BALLISTICS';
    PRINT 'Lesson BALLISTICS updated.';
END
GO

PRINT 'ProjectLocardDB setup and seeding completed.';
