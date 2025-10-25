/* ======================================================
   ⚽ FOOTBALL LEAGUE MANAGEMENT SYSTEM 
   ====================================================== */

DROP DATABASE IF EXISTS FootballLeague;
GO
CREATE DATABASE FootballLeague;
GO
USE FootballLeague;
GO

/* ===================== LEAGUE ===================== */
CREATE TABLE League (
    LeagueID INT IDENTITY PRIMARY KEY,
    LeagueName NVARCHAR(100) NOT NULL UNIQUE,
    Country NVARCHAR(100) NOT NULL,
    Season NVARCHAR(20) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    CONSTRAINT CHK_LeagueDates CHECK (StartDate < EndDate)
);

/* ===================== TEAM ===================== */
CREATE TABLE Team (
    TeamID INT IDENTITY PRIMARY KEY,
    LeagueID INT NOT NULL,
    TeamName NVARCHAR(100) NOT NULL,
    City NVARCHAR(100),
    Coach NVARCHAR(100),
    FoundedYear INT CHECK (FoundedYear BETWEEN 1800 AND YEAR(GETDATE())),
    CONSTRAINT FK_Team_League FOREIGN KEY (LeagueID) REFERENCES League(LeagueID)
);

/* ===================== PLAYER ===================== */
CREATE TABLE Player (
    PlayerID INT IDENTITY PRIMARY KEY,
    TeamID INT NOT NULL,
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    Position NVARCHAR(10) CHECK (Position IN ('GK','DF','MF','FW')),
    ShirtNumber INT NOT NULL CHECK (ShirtNumber BETWEEN 1 AND 99),
    BirthDate DATE,
    Nationality NVARCHAR(50),
    CONSTRAINT FK_Player_Team FOREIGN KEY (TeamID) REFERENCES Team(TeamID),
    CONSTRAINT UQ_Player_Shirt UNIQUE (TeamID, ShirtNumber)
);

/* ===================== REFEREE ===================== */
CREATE TABLE Referee (
    RefereeID INT IDENTITY PRIMARY KEY,
    RefereeName NVARCHAR(100) NOT NULL,
    Nationality NVARCHAR(50),
    ExperienceYears INT CHECK (ExperienceYears BETWEEN 0 AND 40)
);

/* ===================== MATCH ===================== */
CREATE TABLE Match (
    MatchID INT IDENTITY PRIMARY KEY,
    LeagueID INT NOT NULL,
    MatchDate DATE NOT NULL,
    MatchTime TIME(0) NOT NULL,
    Stadium NVARCHAR(100),
    Attendance INT CHECK (Attendance >= 0),
    CONSTRAINT FK_Match_League FOREIGN KEY (LeagueID) REFERENCES League(LeagueID)
);

/* ===================== SUBSCRIBE ===================== */
CREATE TABLE Subscribe (
    MatchID INT NOT NULL,
    TeamID INT NOT NULL,
    TeamSide NVARCHAR(10) CHECK (TeamSide IN ('HOME','AWAY')),
    PRIMARY KEY (MatchID, TeamID),
    CONSTRAINT FK_Subscribe_Match FOREIGN KEY (MatchID) REFERENCES Match(MatchID),
    CONSTRAINT FK_Subscribe_Team FOREIGN KEY (TeamID) REFERENCES Team(TeamID),
    CONSTRAINT UQ_Subscribe_Side UNIQUE (MatchID, TeamSide)
);

/* ===================== ARBITRATION ===================== */
CREATE TABLE Arbitration (
    MatchID INT NOT NULL,
    RefereeID INT NOT NULL,
    Role NVARCHAR(50) CHECK (Role IN ('MAIN','ASSISTANT','VAR','FOURTH')),
    PRIMARY KEY (MatchID, RefereeID),
    CONSTRAINT FK_Arb_Match FOREIGN KEY (MatchID) REFERENCES Match(MatchID),
    CONSTRAINT FK_Arb_Ref FOREIGN KEY (RefereeID) REFERENCES Referee(RefereeID)
);

/* ===================== TEAM MATCH STATS ===================== */
CREATE TABLE TeamMatchStats (
    MatchID INT NOT NULL,
    TeamID INT NOT NULL,
    Possession DECIMAL(5,2) CHECK (Possession BETWEEN 0 AND 100),
    Shots INT CHECK (Shots >= 0),
    ShotsOnTarget INT CHECK (ShotsOnTarget >= 0),
    Fouls INT CHECK (Fouls >= 0),
    Corners INT CHECK (Corners >= 0),
    PRIMARY KEY (MatchID, TeamID),
    CONSTRAINT FK_TMS_Sub FOREIGN KEY (MatchID, TeamID) REFERENCES Subscribe(MatchID, TeamID)
);
GO


/* ===================== GOAL ===================== */
CREATE TABLE Goal (
    GoalID INT IDENTITY PRIMARY KEY,
    MatchID INT NOT NULL,
    TeamID INT NOT NULL,
    PlayerID INT NOT NULL,
    GoalMinute INT CHECK (GoalMinute BETWEEN 1 AND 120),
    GoalType NVARCHAR(20) CHECK (GoalType IN ('NORMAL','PENALTY','OWN GOAL','FREEKICK')),
    CONSTRAINT FK_Goal_Match FOREIGN KEY (MatchID) REFERENCES Match(MatchID),
    CONSTRAINT FK_Goal_Team FOREIGN KEY (TeamID) REFERENCES Team(TeamID),
    CONSTRAINT FK_Goal_Player FOREIGN KEY (PlayerID) REFERENCES Player(PlayerID)
);

/* ===================== MATCH RESULT ===================== */
CREATE TABLE MatchResult (
    MatchID INT NOT NULL,
    TeamID INT NOT NULL,
    GoalsScored INT DEFAULT 0,
    Points INT DEFAULT 0 CHECK (Points BETWEEN 0 AND 3),
    PRIMARY KEY (MatchID, TeamID),
    CONSTRAINT FK_Result_Sub FOREIGN KEY (MatchID, TeamID) REFERENCES Subscribe(MatchID, TeamID)
);
GO

/* =============================================================
   INSERT DATA (2 Leagues + 10 Teams + 20 Players + 5 Matches)
   ============================================================= */

/* LEAGUES */
INSERT INTO League (LeagueName, Country, Season, StartDate, EndDate)
VALUES
('Premier League', 'England', '2025/26', '2025-08-01', '2026-05-25'),
('La Liga', 'Spain', '2025/26', '2025-08-10', '2026-05-30');

/* TEAMS */
INSERT INTO Team (LeagueID, TeamName, City, Coach, FoundedYear)
VALUES
(1,'Manchester United','Manchester','Erik ten Hag',1878),
(1,'Liverpool','Liverpool','Jurgen Klopp',1892),
(1,'Arsenal','London','Mikel Arteta',1886),
(1,'Chelsea','London','Mauricio Pochettino',1905),
(1,'Manchester City','Manchester','Pep Guardiola',1880),
(1,'Tottenham Hotspur','London','Ange Postecoglou',1882),
(1,'Newcastle United','Newcastle','Eddie Howe',1892),
(1,'Aston Villa','Birmingham','Unai Emery',1874),
(1,'Brighton','Brighton','Roberto De Zerbi',1901),
(1,'West Ham United','London','David Moyes',1895);

/* PLAYERS */
INSERT INTO Player (TeamID, FirstName, LastName, Position, ShirtNumber, BirthDate, Nationality)
VALUES
(1,'Marcus','Rashford','FW',10,'1997-10-31','England'),
(1,'Bruno','Fernandes','MF',8,'1994-09-08','Portugal'),
(2,'Mohamed','Salah','FW',11,'1992-06-15','Egypt'),
(2,'Virgil','van Dijk','DF',4,'1991-07-08','Netherlands'),
(3,'Bukayo','Saka','FW',7,'2001-09-05','England'),
(3,'Declan','Rice','MF',41,'1999-01-14','England'),
(4,'Raheem','Sterling','FW',17,'1994-12-08','England'),
(4,'Enzo','Fernandez','MF',8,'2001-01-17','Argentina'),
(5,'Erling','Haaland','FW',9,'2000-07-21','Norway'),
(5,'Kevin','De Bruyne','MF',17,'1991-06-28','Belgium'),
(6,'Son','Heung-min','FW',7,'1992-07-08','South Korea'),
(6,'James','Maddison','MF',10,'1996-11-23','England'),
(7,'Alexander','Isak','FW',14,'1999-09-21','Sweden'),
(7,'Bruno','Guimaraes','MF',39,'1997-11-16','Brazil'),
(8,'Ollie','Watkins','FW',11,'1995-12-30','England'),
(8,'Douglas','Luiz','MF',6,'1998-05-09','Brazil'),
(9,'Kaoru','Mitoma','FW',22,'1997-05-20','Japan'),
(9,'Pascal','Gross','MF',13,'1991-06-15','Germany'),
(10,'Jarrod','Bowen','FW',20,'1996-12-20','England'),
(10,'James','Ward-Prowse','MF',7,'1994-11-01','England');

/* REFEREES */
INSERT INTO Referee (RefereeName, Nationality, ExperienceYears)
VALUES
('Michael Oliver','England',10),
('Anthony Taylor','England',12),
('Craig Pawson','England',8),
('Chris Kavanagh','England',9),
('Paul Tierney','England',11);

/* MATCHES */
INSERT INTO Match (LeagueID, MatchDate, MatchTime, Stadium, Attendance)
VALUES
(1,'2025-08-01','15:30:00','Old Trafford',76000),
(1,'2025-08-02','16:00:00','Anfield',54000),
(1,'2025-08-03','18:30:00','Emirates Stadium',60000),
(1,'2025-08-04','19:00:00','Etihad Stadium',55000),
(1,'2025-08-05','21:00:00','Tottenham Stadium',62000);

/* SUBSCRIBE */
INSERT INTO Subscribe (MatchID, TeamID, TeamSide)
VALUES
(1,1,'HOME'),(1,2,'AWAY'),
(2,3,'HOME'),(2,4,'AWAY'),
(3,5,'HOME'),(3,6,'AWAY'),
(4,7,'HOME'),(4,8,'AWAY'),
(5,9,'HOME'),(5,10,'AWAY');

/* ARBITRATION */
INSERT INTO Arbitration (MatchID, RefereeID, Role)
VALUES
(1,1,'MAIN'),
(2,2,'MAIN'),
(3,3,'MAIN'),
(4,4,'MAIN'),
(5,5,'MAIN');

/* TEAM MATCH STATS */
INSERT INTO TeamMatchStats (MatchID, TeamID, Possession, Shots, ShotsOnTarget, Fouls, Corners)
VALUES
(1,1,60.5,14,7,8,5),(1,2,39.5,9,3,11,4),
(2,3,55.0,12,6,10,6),(2,4,45.0,9,4,12,3),
(3,5,52.0,11,5,8,4),(3,6,48.0,10,4,9,5),
(4,7,50.0,13,6,11,6),(4,8,50.0,13,6,11,6),
(5,9,57.0,14,7,10,5),(5,10,43.0,8,2,12,3);

/* GOALS */
INSERT INTO Goal (MatchID, TeamID, PlayerID, GoalMinute, GoalType)
VALUES
(1,1,1,25,'NORMAL'),
(1,2,3,68,'PENALTY'),
(2,3,5,30,'NORMAL'),
(2,4,7,75,'NORMAL'),
(3,5,9,12,'NORMAL'),
(3,6,11,60,'NORMAL'),
(4,8,15,80,'FREEKICK'),
(5,9,17,90,'NORMAL');

/* RESULTS */
INSERT INTO MatchResult (MatchID, TeamID, GoalsScored, Points)
VALUES
(1,1,1,1),(1,2,1,1),
(2,3,1,1),(2,4,1,1),
(3,5,1,1),(3,6,1,1),
(4,7,0,0),(4,8,1,3),
(5,9,1,3),(5,10,0,0);
GO

/* ===================== VIEW (League Standings) ===================== */
CREATE VIEW LeagueStandings AS
SELECT
    l.LeagueName,
    t.TeamName,
    SUM(mr.GoalsScored) AS Goals,
    SUM(mr.Points) AS Points,
    COUNT(mr.MatchID) AS Played
FROM MatchResult mr
JOIN Team t ON t.TeamID = mr.TeamID
JOIN League l ON l.LeagueID = t.LeagueID
GROUP BY l.LeagueName, t.TeamName;
GO

-- 🎯 عرض الترتيب النهائي
SELECT * FROM LeagueStandings ORDER BY Points DESC, Goals DESC;
