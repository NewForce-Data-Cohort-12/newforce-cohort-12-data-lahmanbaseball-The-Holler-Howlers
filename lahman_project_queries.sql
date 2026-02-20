--LAHMAN BASEBALL DATABASE EX.1-10

--1.What range of years for baseball games played does the provided database cover?
SELECT
	MIN(YEAR) AS FIRST_YEAR,
	MAX(YEAR) AS LAST_YEAR
FROM HOMEGAMES;
--EARLIEST YEAR (1871), LATEST YEAR (2016)

--2.Find the name and height of the shortest player in the database.
SELECT NAMEFIRST, NAMELAST, HEIGHT, PLAYERID, G_ALL AS TOTAL_APPEARANCES
	FROM PEOPLE
	INNER JOIN APPEARANCES
	USING PLAYERID
INNER JOIN TEAMS
USING (TEAMID, YEARID)
WHERE HEIGHT= (SELECT MIN(HEIGHT) FROM (PEOPLE);
--EDDIE GAEDEL(gaedeed01) IS THE SHORTEST PLAYER WITH A HEIGHT OF 43 INCHES.

--How many games did he play in?
SELECT G_ALL
FROM APPEARANCES
WHERE PLAYERID='gaedeed01';
--EDDIE GAEDEL PLAYED IN 1 GAME.

--What is the name of the team for which he played?
SELECT TEAMID, YEARID
FROM APPEARANCES
WHERE PLAYERID= 'gaedeed01';
--*NOTED*TEAMID=SLA,YEARID=1951
SELECT NAME
FROM TEAMS
WHERE TEAMID='SLA' AND YEARID=1951;
--EDDIE GAEDEL PLAYED FOR THE ST.LOUIS BROWNS.
SELECT
	P.NAMEFIRST, P.NAMELAST, P.HEIGHT,
	A.G_ALL AS GAMES_PLAYED,
	T.NAME AS TEAM_NAME
FROM PEOPLE AS P
JOIN APPEARANCES AS A ON P.PLAYERID= A.PLAYERID
JOIN TEAMS AS T ON A.TEAMID=T.TEAMID AND A.YEARID=T.YEARID
WHERE P.HEIGHT=43;
--COMPLETED WITH JOIN

--3.Find all players in the database who played at Vanderbilt University.
SELECT SCHOOLID, SCHOOLNAME
FROM SCHOOLS
WHERE SCHOOLNAME='Vanderbilt University';
--'Vanderbilt University' SCHOOLID = vandy
--Create a list showing each player’s first and last names as well as the total salary they earned in the major leagues
SELECT DISTINCT
	P.NAMEFIRST,
	P.NAMELAST
FROM PEOPLE AS P
JOIN COLLEGEPLAYING AS CP ON P.PLAYERID=CP.PLAYERID
WHERE CP.SCHOOLID='vandy';
--Sort this list in descending order by the total salary earned.
--Which Vanderbilt player earned the most money in the majors?
SELECT
	P.NAMEFIRST,
	P.NAMELAST,
	SUM(S.SALARY) AS TOTAL_SALARY
FROM PEOPLE AS P
JOIN SALARIES AS S ON P.PLAYERID=S.PLAYERID
WHERE P.PLAYERID IN (SELECT PLAYERID 
	FROM COLLEGEPLAYING WHERE SCHOOLID ='vandy'
)	
GROUP BY P.NAMEFIRST, P.NAMELAST
ORDER BY TOTAL_SALARY DESC;
--THE TOP EARNER WAS DAVID PRICE WITH A TOTAL SALARY OF $81,851,296.

--4.Using the fielding table, group players into three groups based on their position:
--label players with position OF as "Outfield", 
--those with position "SS", "1B", "2B", and "3B" as "Infield", 
--and those with position "P" or "C" as "Battery". 
--Determine the number of putouts made by each of these three groups in 2016.
SELECT POS, PO, YEARID
FROM FIELDING
WHERE YEARID=2016
LIMIT 10;
--THIS SHOWS THE FIELDING TABLE
SELECT
	POS,
	CASE WHEN POS= 'OF' THEN 'Outfield'
		 WHEN POS IN ('SS', '1B','2B','3B') THEN 'Infield'
		 WHEN POS IN ('P', 'C') THEN 'Battery'
		 END AS POSITION_GROUP,
	PO
FROM FIELDING
WHERE YEARID=2016;
--CASE STATEMENT TO PUT TOGETHER EACH GROUP IN THREE CATEGORIES
SELECT
CASE WHEN POS= 'OF' THEN 'Outfield'
		 WHEN POS IN ('SS', '1B','2B','3B') THEN 'Infield'
		 WHEN POS IN ('P', 'C') THEN 'Battery'
		 END AS POSITION_GROUP,
	SUM(PO) AS TOTAL_PUTOUTS
FROM FIELDING
WHERE YEARID=2016
GROUP BY POSITION_GROUP
ORDER BY TOTAL_PUTOUTS DESC;
--THE TOTAL PUTOUTS FOR INFIELD= 58,934, BATTERY= 41,424, AND OUTFIELD= 29,560.
		
--5.Find the average number of strikeouts per game by decade since 1920.
--Round the numbers you report to 2 decimal places. 
--Do the same for home runs per game. Do you see any trends?
SELECT YEARID, G, SO, HR
FROM TEAMS
WHERE YEARID>=1920
LIMIT 10;

SELECT
	(YEARID/10) * 10 AS DECADE,
	ROUND((SUM(SO)::NUMERIC/ SUM(G)), 2) AS AVG_SO_PER_GAME,
	ROUND((SUM(HR)::NUMERIC/ SUM(G)), 2) AS AVG_HR_PER_GAME
FROM TEAMS
WHERE YEARID>= 1920
GROUP BY DECADE
ORDER BY DECADE;

--6.Find the player who had the most success stealing bases in 2016, where success is measured as the percentage of stolen base attempts which are successful. 
--(A stolen base attempt results either in a stolen base or being caught stealing.) 
--Consider only players who attempted at least 20 stolen bases.
SELECT
	P.NAMEFIRST,
	P.NAMELAST,
	B.SB AS STOLEN_BASES,
	B.CS AS CAUGHT_STEALING,
--ADD SB+CS TO GET THE TOTAL ATTEMPTS ANSWER
	(B.SB+B.CS) AS TOTAL_ATTEMPTS,
--
	ROUND((B.SB::NUMERIC/(B.SB+B.CS)::NUMERIC) *100, 2) AS SUCCESS_PCT
FROM BATTING AS B
INNER JOIN PEOPLE AS P ON B.PLAYERID= P.PLAYERID
WHERE B.YEARID= 2016
AND (B.SB+B.CS)>=20
ORDER BY SUCCESS_PCT DESC
LIMIT 1;
--CHRIS OWINGS STOLEN_BASES(21), CAUGHT_STEALING(2), TOTAL_ATTEMPTS(23), SUCCESS_PCT(91.30)

--7.From 1970 – 2016, what is the largest number of wins for a team that did not win the world series? 
--What is the smallest number of wins for a team that did win the world series? 
--Doing this will probably result in an unusually small number of wins for a world series champion – determine why this is the case. 
--Then redo your query, excluding the problem year. 
--How often from 1970 – 2016 was it the case that a team with the most wins also won the world series? 
--What percentage of the time?

--MAX WINS(NON WORLD SERIES) AND MIN WINS
SELECT YEARID, TEAMID, W AS WINS
FROM TEAMS
WHERE YEARID BETWEEN 1970 AND 2016
AND WSWIN='N'
ORDER BY W DESC
LIMIT 1;
--2001, SEA, WITH 116 WINS
SELECT YEARID, TEAMID, W AS WINS
FROM TEAMS
WHERE YEARID BETWEEN 1970 AND 2016
AND WSWIN='Y'
ORDER BY W ASC
LIMIT 1;
--1981, LAN, WITH 63 WINS
--EXCLUDING THE PROBLEM YEAR
SELECT YEARID , TEAMID, W AS WINS
FROM TEAMS 
WHERE YEARID BETWEEN 1970 AND 2016
AND WSWIN='Y'
AND YEARID <> 1981
ORDER BY W ASC
LIMIT 1;
--PERCENTAGE OF MOST WINS TEAMS & WINNING THE WS
WITH MAX_WINS_PER_YEAR AS (
	SELECT YEARID, MAX(W) AS TOP_WINS
	FROM TEAMS
	WHERE YEARID BETWEEN 1970 AND 2016
	GROUP BY YEARID
),
BEST_TEAMS AS (
	SELECT T.YEARID, T.TEAMID, T.WSWIN
	FROM TEAMS T
	INNER JOIN MAX_WINS_PER_YEAR M ON T.YEARID= M.YEARID AND T.W=M.TOP_WINS
	WHERE T.YEARID BETWEEN 1970 AND 2016
)
SELECT
	SUM(CASE WHEN WSWIN='Y' THEN 1 ELSE 0 END) AS TOP_TEAM_TITLES,
	COUNT(DISTINCT YEARID) AS TOTAL_YEARS,
	ROUND(SUM(CASE WHEN WSWIN='Y' THEN 1 ELSE 0 END)::NUMERIC/ COUNT(DISTINCT YEARID) *100, 2) AS SUCCESS_PERCENTAGE
FROM BEST_TEAMS;
--25%

--8.Using the attendance figures from the homegames table, find the teams and parks which had the top 5 average attendance per game in 2016 (where average attendance is defined as total attendance divided by number of games). 
--Only consider parks where there were at least 10 games played. 
--Report the park name, team name, and average attendance. 
--Repeat for the lowest 5 average attendance.
SELECT
	P.PARK_NAME,
	T.NAME AS TEAM_NAME,
	(H.ATTENDANCE/H.GAMES) AS AVG_ATTENDANCE
FROM HOMEGAMES AS H
JOIN PARKS AS P ON H.PARK=P.PARK
JOIN TEAMS AS T ON H.TEAM=T.TEAMID AND H.YEAR=T.YEARID
WHERE H.YEAR=2016
AND H.GAMES>= 10
ORDER BY AVG_ATTENDANCE DESC
LIMIT 5;
--TOP 5 AVERAGE ATTENDANCE
SELECT
	P.PARK_NAME,
	T.NAME AS TEAM_NAME,
	(H.ATTENDANCE/H.GAMES) AS AVG_ATTENDANCE
FROM HOMEGAMES AS H
JOIN PARKS AS P ON H.PARK=P.PARK
JOIN TEAMS AS T ON H.TEAM=T.TEAMID AND H.YEAR=T.YEARID
WHERE H.YEAR=2016
AND H.GAMES>=10
ORDER BY AVG_ATTENDANCE ASC
LIMIT 5;
--LOWEST 5 AVERAGE ATTENDANCE

--9.Which managers have won the TSN Manager of the Year award in both the National League (NL) and the American League (AL)? 
--Give their full name and the teams that they were managing when they won the award.
SELECT 
    p.namefirst || ' ' || p.namelast AS full_name,
    al.yearid AS al_year,
    al_m.teamid AS al_team,
    nl.yearid AS nl_year,
    nl_m.teamid AS nl_team
FROM awardsmanagers al
JOIN awardsmanagers nl ON al.playerid = nl.playerid
JOIN people p ON al.playerid = p.playerid
-- Join to get the AL team name
JOIN managers al_m ON al.playerid = al_m.playerid AND al.yearid = al_m.yearid
-- Join to get the NL team name
JOIN managers nl_m ON nl.playerid = nl_m.playerid AND nl.yearid = nl_m.yearid
WHERE al.awardid = 'TSN Manager of the Year' AND al.lgid = 'AL'
  AND nl.awardid = 'TSN Manager of the Year' AND nl.lgid = 'NL'
ORDER BY full_name;

--10.Find all players who hit their career highest number of home runs in 2016. 
--Consider only players who have played in the league for at least 10 years, and who hit at least one home run in 2016. 
--Report the players' first and last names and the number of home runs they hit in 2016.
WITH career_stats AS (
    SELECT playerid, 
        MAX(hr) AS max_hr,
        COUNT(DISTINCT yearid) AS seasons_played
    FROM batting
    GROUP BY playerid
    HAVING COUNT(DISTINCT yearid) >= 10
)
SELECT 
    p.namefirst, 
    p.namelast, 
    b.hr AS hr_2016
FROM batting b
JOIN people p ON b.playerid = p.playerid
JOIN career_stats cs ON b.playerid = cs.playerid
WHERE b.yearid = 2016 
  AND b.hr = cs.max_hr
  AND b.hr > 0
ORDER BY b.hr DESC;

--OPEN-ENDED QUESTIONS
--11.Is there any correlation between number of wins and team salary? 
--Use data from 2000 and later to answer this question. 
--As you do this analysis, keep in mind that salaries across the whole league tend to increase together, so you may want to look on a year-by-year basis.
WITH TEAM_PAYROLL AS (
--CALCULATE THE TOTAL AMOUNT FOR PAYROLL FOR EACH TEAM
	SELECT
		TEAMID,
		YEARID,
		SUM(SALARY) AS TOTAL_SALARY_USD
	FROM SALARIES
	WHERE YEARID>= 2000
	GROUP BY TEAMID, YEARID
)
--COMBINE WITH THE TEAMS TABLE TO DETERMINE THE WINS
	SELECT
		T.YEARID,
		T.NAME AS TEAM_NAME,
		T.W AS WINS,
		TP.TOTAL_SALARY_USD
	FROM TEAMS T
	JOIN TEAM_PAYROLL TP
	ON T.TEAMID=TP.TEAMID
	AND T.YEARID=TP.YEARID
	WHERE T.YEARID>=2000
	ORDER BY T.YEARID DESC, T.W DESC;
--12.In this question, you will explore the connection between number of wins and attendance.
--I.Does there appear to be any correlation between attendance at home games and number of wins?
SELECT
	YEARID,
	CORR(W, ATTENDANCE) AS WIN_ATTENDANCE_CORRELATION
FROM TEAMS
WHERE YEARID>=2000
GROUP BY YEARID
ORDER BY YEARID DESC;
--II.Do teams that win the world series see a boost in attendance the following year? 
--What about teams that made the playoffs? 
--Making the playoffs means either being a division winner or a wild card winner.
SELECT
	T1.YEARID AS WINNING_YEAR,
	T1.TEAMID,
	T1.ATTENDANCE AS WINNING_YEAR_ATTENDANCE,
	T2.ATTENDANCE AS FOLLOWING_YEAR_ATTENDANCE,
	(T2.ATTENDANCE-T1.ATTENDANCE) AS ATTENDANCE_BOOST
FROM TEAMS AS T1
JOIN TEAMS AS T2 ON T1.TEAMID=T2.TEAMID AND T1.YEARID=T2.YEARID-1
WHERE T1.WSWIN='Y'
AND T1.YEARID>=2000
ORDER BY ATTENDANCE_BOOST DESC;
--ATTENDANCE BOOST FOR WS WINNERS
SELECT
	T1.YEARID AS PLAYOFF_YEAR,
	T1.TEAMID,
	T1.ATTENDANCE AS PLAYOFF_YEAR_ATTENDANCE,
	T2.ATTENDANCE AS FOLLOWING_YEAR_ATTENDANCE,
	(T2.ATTENDANCE-T1.ATTENDANCE) AS ATTENDANCE_BOOST
FROM TEAMS AS T1
JOIN TEAMS AS T2 ON T1.TEAMID=T2.TEAMID AND T1.YEARID=T2.YEARID-1
WHERE (T1.DIVWIN='Y' OR T1.WCWIN='Y')
AND T1.YEARID>=2000
ORDER BY ATTENDANCE_BOOST DESC;
--ATTENDANCE BOOST FOR PLAYOFF TEAMS
SELECT
	YEARID,
	TEAMID,
	ATTENDANCE,
	LAG(ATTENDANCE) OVER (PARTITION BY TEAMID ORDER BY YEARID) AS PREV_YEAR_ATTENDANCE,
	LAG(WSWIN) OVER (PARTITION BY TEAMID ORDER BY YEARID) AS WAS_PREV_WS_WINNER
	FROM TEAMS;
--AN ADDITIONAL WAY TO PERFORM WITHOUT A JOIN

--13.It is thought that since left-handed pitchers are more rare, causing batters to face them less often, that they are more effective. 
--Investigate this claim and present evidence to either support or dispute this claim. 
--First, determine just how rare left-handed pitchers are compared with right-handed pitchers. 
SELECT
	THROWS,
	COUNT(*) AS TOTAL_PITCHERS,
	ROUND(COUNT(*)*100.0/SUM(COUNT(*))OVER(),2) AS PERCENTAGE
	FROM PEOPLE
	WHERE PLAYERID IN (SELECT DISTINCT PLAYERID FROM PITCHING)
	AND THROWS IS NOT NULL
	GROUP BY THROWS;
--Are left-handed pitchers more likely to win the Cy Young Award?
SELECT
	P.THROWS,
	COUNT(A.AWARDID) AS TOTAL_CY_YOUNGS,
	ROUND(COUNT(A.AWARDID) * 100.0/SUM(COUNT(A.AWARDID)) OVER(),2) AS PERCENTAGE_OF_AWARDS
	FROM AWARDSPLAYERS AS A
	JOIN PEOPLE AS P ON A .PLAYERID=P.PLAYERID
	WHERE A.AWARDID='Cy Young Award'
	GROUP BY P.THROWS;
--Are they more likely to make it into the hall of fame?
SELECT 
    p.throws, 
    COUNT(DISTINCT h.playerid) AS hof_pitchers,
    ROUND(COUNT(DISTINCT h.playerid) * 100.0 / SUM(COUNT(DISTINCT h.playerid)) OVER(), 2) AS percentage_of_hof
FROM halloffame h
JOIN people p ON h.playerid = p.playerid
WHERE h.inducted = 'Y' 
  AND h.playerid IN (SELECT DISTINCT playerid FROM pitching) -- Only Pitchers
GROUP BY p.throws;
--
SELECT 
    p.throws,
    ROUND(SUM(pi.er)::numeric * 9 / SUM(pi.ipouts / 3.0), 2) AS career_era
FROM pitching pi
JOIN people p ON pi.playerid = p.playerid
WHERE pi.yearid >= 1920
  AND p.throws IN ('L', 'R')
GROUP BY p.throws;


