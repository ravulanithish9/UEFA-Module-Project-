CREATE TABLE Goals (
    GOAL_ID   VARCHAR(50) PRIMARY KEY,
    MATCH_ID  VARCHAR(50) ,
    PLAYER_ID VARCHAR(50) ,
    DURATION  INTEGER CHECK (DURATION >= 0),
    ASSIST    VARCHAR(50),
    GOAL_DESC TEXT
);

CREATE TABLE Matches (
    MATCH_ID            VARCHAR(50) PRIMARY KEY,
    SEASON              VARCHAR(20) ,
    DATE                VARCHAR(10) ,
    HOME_TEAM           VARCHAR(100) ,
    AWAY_TEAM           VARCHAR(100) ,
    STADIUM             VARCHAR(100),
    HOME_TEAM_SCORE     INTEGER CHECK (HOME_TEAM_SCORE >= 0),
    AWAY_TEAM_SCORE     INTEGER CHECK (AWAY_TEAM_SCORE >= 0),
    PENALTY_SHOOT_OUT   INTEGER CHECK (PENALTY_SHOOT_OUT IN (0,1)),
    ATTENDANCE          INTEGER CHECK (ATTENDANCE >= 0)
);

CREATE TABLE Players (
    PLAYER_ID      VARCHAR(50) PRIMARY KEY,
    FIRST_NAME     VARCHAR(50) ,
    LAST_NAME      VARCHAR(50) ,
    NATIONALITY    VARCHAR(50) ,
    DOB           DATE ,
    TEAM          VARCHAR(100) ,
    JERSEY_NUMBER FLOAT CHECK (JERSEY_NUMBER >= 0),
    POSITION      VARCHAR(50) ,
    HEIGHT        FLOAT CHECK (HEIGHT > 0),
    WEIGHT        FLOAT CHECK (WEIGHT > 0),
    FOOT          CHAR(1) CHECK (FOOT IN ('R', 'L'))
);

CREATE TABLE Teams (
    TEAM_NAME     VARCHAR(100) PRIMARY KEY,
    COUNTRY       VARCHAR(50) ,
    HOME_STADIUM  VARCHAR(100)
);

CREATE TABLE Stadium (
    NAME      VARCHAR(100) PRIMARY KEY,
    CITY      VARCHAR(50) ,
    COUNTRY   VARCHAR(50) ,
    CAPACITY  INTEGER CHECK (CAPACITY > 0)
);

COPY Goals FROM 'D:\Data Analyst\Courses\Cuvette\Postgrey SQL\Project\Module Project\Data\UEFA\goals.csv' DELIMITER ',' CSV HEADER;
COPY Matches FROM 'D:\Data Analyst\Courses\Cuvette\Postgrey SQL\Project\Module Project\Data\UEFA\Matches.csv' DELIMITER ',' CSV HEADER;
COPY Players FROM 'D:\Data Analyst\Courses\Cuvette\Postgrey SQL\Project\Module Project\Data\UEFA\Players.csv' DELIMITER ',' CSV HEADER;
COPY Teams FROM 'D:\Data Analyst\Courses\Cuvette\Postgrey SQL\Project\Module Project\Data\UEFA\Teams.csv' DELIMITER ',' CSV HEADER;
COPY Stadium FROM 'D:\Data Analyst\Courses\Cuvette\Postgrey SQL\Project\Module Project\Data\UEFA\Stadiums.csv' DELIMITER ',' CSV HEADER;




------------------------------------------------------------------------------------------------Goal Analysis (From the Goals table)

-- 1. Which player scored the most goals in each season?
SELECT m.SEASON, g.PLAYER_ID, COUNT(g.GOAL_ID) AS goal_count
FROM Goals g
JOIN Matches m ON g.MATCH_ID = m.MATCH_ID
GROUP BY m.SEASON, g.PLAYER_ID
ORDER BY m.SEASON, goal_count DESC;

-- 2. How many goals did each player score in a given season?
SELECT g.PLAYER_ID, COUNT(g.GOAL_ID) AS total_goals
FROM Goals g
JOIN Matches m ON g.MATCH_ID = m.MATCH_ID
WHERE m.SEASON = '2021-2022'  -- Change season as needed
GROUP BY g.PLAYER_ID
ORDER BY total_goals DESC;

-- 3. What is the total number of goals scored in ‘mt403’ match?
SELECT COUNT(GOAL_ID) AS total_goals
FROM Goals
WHERE MATCH_ID = 'mt403';

-- 4. Which player assisted the most goals in each season?
SELECT m.SEASON, g.ASSIST, COUNT(g.GOAL_ID) AS assist_count
FROM Goals g
JOIN Matches m ON g.MATCH_ID = m.MATCH_ID
WHERE g.ASSIST IS NOT NULL
GROUP BY m.SEASON, g.ASSIST
ORDER BY m.SEASON, assist_count DESC;

-- 5. Which players have scored goals in more than 10 matches?
SELECT g.PLAYER_ID, COUNT(DISTINCT g.MATCH_ID) AS match_count
FROM Goals g
GROUP BY g.PLAYER_ID
HAVING COUNT(DISTINCT g.MATCH_ID) > 10
ORDER BY match_count DESC;

-- 6. What is the average number of goals scored per match in a given season?
SELECT m.SEASON, AVG(goal_count) AS avg_goals_per_match
FROM (
    SELECT MATCH_ID, COUNT(GOAL_ID) AS goal_count
    FROM Goals
    GROUP BY MATCH_ID
) match_goals
JOIN Matches m ON match_goals.MATCH_ID = m.MATCH_ID
WHERE m.SEASON = '2021-2022'  -- Change season as needed
GROUP BY m.SEASON;

-- 7. Which player has the most goals in a single match?
SELECT g.PLAYER_ID, g.MATCH_ID, COUNT(g.GOAL_ID) AS goal_count
FROM Goals g
GROUP BY g.PLAYER_ID, g.MATCH_ID
ORDER BY goal_count DESC
LIMIT 1;

-- 8. Which team scored the most goals in all seasons?
SELECT p.TEAM, COUNT(g.GOAL_ID) AS total_goals
FROM Goals g
JOIN Players p ON g.PLAYER_ID = p.PLAYER_ID
GROUP BY p.TEAM
ORDER BY total_goals DESC
LIMIT 1;

-- 9. Which stadium hosted the most goals scored in a single season?
SELECT m.SEASON, m.STADIUM, COUNT(g.GOAL_ID) AS total_goals
FROM Goals g
JOIN Matches m ON g.MATCH_ID = m.MATCH_ID
GROUP BY m.SEASON, m.STADIUM
ORDER BY total_goals DESC
LIMIT 1;




-------------------------------------------------------------------------------------------------------Match Analysis (From the Matches table)


-- 10. What was the highest-scoring match in a particular season?
SELECT MATCH_ID, HOME_TEAM, AWAY_TEAM, HOME_TEAM_SCORE, AWAY_TEAM_SCORE,
       (HOME_TEAM_SCORE + AWAY_TEAM_SCORE) AS total_goals
FROM Matches
WHERE SEASON = '2021-2022'  -- Change season as needed
ORDER BY total_goals DESC
LIMIT 1;

-- 11. How many matches ended in a draw in a given season?
SELECT COUNT(*) AS draw_matches
FROM Matches
WHERE SEASON = '2021-2022'  -- Change season as needed
AND HOME_TEAM_SCORE = AWAY_TEAM_SCORE;

-- 12. Which team had the highest average score (home and away) in the season 2021-2022?
SELECT TEAM, AVG(score) AS avg_score
FROM (
    SELECT HOME_TEAM AS TEAM, HOME_TEAM_SCORE AS score FROM Matches WHERE SEASON = '2021-2022'
    UNION ALL
    SELECT AWAY_TEAM AS TEAM, AWAY_TEAM_SCORE AS score FROM Matches WHERE SEASON = '2021-2022'
) team_scores
GROUP BY TEAM
ORDER BY avg_score DESC
LIMIT 1;

-- 13. How many penalty shootouts occurred in each season?
SELECT SEASON, COUNT(*) AS penalty_shootouts
FROM Matches
WHERE PENALTY_SHOOT_OUT = 1
GROUP BY SEASON
ORDER BY SEASON;

-- 14. What is the average attendance for home teams in the 2021-2022 season?
SELECT HOME_TEAM, AVG(ATTENDANCE) AS avg_attendance
FROM Matches
WHERE SEASON = '2021-2022'  -- Change season as needed
GROUP BY HOME_TEAM
ORDER BY avg_attendance DESC;

-- 15. Which stadium hosted the most matches in each season?
SELECT SEASON, STADIUM, COUNT(*) AS match_count
FROM Matches
GROUP BY SEASON, STADIUM
ORDER BY SEASON, match_count DESC;

-- 16. What is the distribution of matches played in different countries in a season?
SELECT s.COUNTRY, COUNT(m.MATCH_ID) AS match_count
FROM Matches m
JOIN Stadium s ON m.STADIUM = s.NAME
WHERE m.SEASON = '2021-2022'  -- Change season as needed
GROUP BY s.COUNTRY
ORDER BY match_count DESC;

-- 17. What was the most common result in matches (home win, away win, draw)?
SELECT result, COUNT(*) AS count
FROM (
    SELECT CASE 
        WHEN HOME_TEAM_SCORE > AWAY_TEAM_SCORE THEN 'Home Win'
        WHEN HOME_TEAM_SCORE < AWAY_TEAM_SCORE THEN 'Away Win'
        ELSE 'Draw'
    END AS result
    FROM Matches
) results
GROUP BY result
ORDER BY count DESC;






----------------------------------------------------------------------------------------------------Player Analysis (From the Players table)


-- 18. Which players have the highest total goals scored (including assists)?
SELECT g.PLAYER_ID, p.FIRST_NAME, p.LAST_NAME, 
       COUNT(g.GOAL_ID) + COUNT(g.ASSIST) AS total_goal_contributions
FROM Goals g
JOIN Players p ON g.PLAYER_ID = p.PLAYER_ID
GROUP BY g.PLAYER_ID, p.FIRST_NAME, p.LAST_NAME
ORDER BY total_goal_contributions DESC
LIMIT 1;

-- 19. What is the average height and weight of players per position?
SELECT POSITION, AVG(HEIGHT) AS avg_height, AVG(WEIGHT) AS avg_weight
FROM Players
GROUP BY POSITION
ORDER BY POSITION;

-- 20. Which player has the most goals scored with their left foot?
SELECT g.PLAYER_ID, p.FIRST_NAME, p.LAST_NAME, COUNT(g.GOAL_ID) AS left_foot_goals
FROM Goals g
JOIN Players p ON g.PLAYER_ID = p.PLAYER_ID
WHERE g.GOAL_DESC ILIKE '%left-footed%'  -- Filtering only left-footed goals
GROUP BY g.PLAYER_ID, p.FIRST_NAME, p.LAST_NAME
ORDER BY left_foot_goals DESC
LIMIT 1;

-- 21. What is the average age of players per team?
SELECT TEAM, AVG(EXTRACT(YEAR FROM AGE(DOB))) AS avg_age
FROM Players
GROUP BY TEAM
ORDER BY avg_age DESC;

-- 22. How many players are listed as playing for each team in a season?
SELECT p.TEAM, COUNT(DISTINCT p.PLAYER_ID) AS total_players
FROM Players p
JOIN Matches m ON p.TEAM = m.HOME_TEAM OR p.TEAM = m.AWAY_TEAM
WHERE m.SEASON = '2021-2022'  -- Change season as needed
GROUP BY p.TEAM
ORDER BY total_players DESC;

-- 23. Which player has played in the most matches in each season?
SELECT m.SEASON, g.PLAYER_ID, p.FIRST_NAME, p.LAST_NAME, COUNT(DISTINCT g.MATCH_ID) AS match_count
FROM Goals g
JOIN Matches m ON g.MATCH_ID = m.MATCH_ID
JOIN Players p ON g.PLAYER_ID = p.PLAYER_ID
GROUP BY m.SEASON, g.PLAYER_ID, p.FIRST_NAME, p.LAST_NAME
ORDER BY m.SEASON, match_count DESC;

-- 24. What is the most common position for players across all teams?
SELECT POSITION, COUNT(*) AS player_count
FROM Players
GROUP BY POSITION
ORDER BY player_count DESC
LIMIT 1;

-- 25. Which players have never scored a goal?
SELECT p.PLAYER_ID, p.FIRST_NAME, p.LAST_NAME
FROM Players p
LEFT JOIN Goals g ON p.PLAYER_ID = g.PLAYER_ID
WHERE g.GOAL_ID IS NULL;




---------------------------------------------------------------------------------------------------Team Analysis (From the Teams table)


-- 26. Which team has the largest home stadium in terms of capacity?
SELECT t.TEAM_NAME, s.NAME AS STADIUM_NAME, s.CAPACITY
FROM Teams t
JOIN Stadium s ON t.HOME_STADIUM = s.NAME
ORDER BY s.CAPACITY DESC
LIMIT 1;

-- 27. Which teams from each country participated in the UEFA competition in a season?
SELECT DISTINCT t.COUNTRY, t.TEAM_NAME
FROM Teams t
JOIN Matches m ON t.TEAM_NAME = m.HOME_TEAM OR t.TEAM_NAME = m.AWAY_TEAM
WHERE m.SEASON = '2021-2022'  -- Change season as needed
AND m.STADIUM LIKE '%UEFA%';  -- Assuming UEFA matches are played in special stadiums

-- 28. Which team scored the most goals across home and away matches in a given season?
SELECT TEAM, SUM(TOTAL_GOALS) AS total_goals
FROM (
    SELECT HOME_TEAM AS TEAM, SUM(HOME_TEAM_SCORE) AS TOTAL_GOALS
    FROM Matches
    WHERE SEASON = '2021-2022'  -- Change season as needed
    GROUP BY HOME_TEAM
    UNION ALL
    SELECT AWAY_TEAM AS TEAM, SUM(AWAY_TEAM_SCORE) AS TOTAL_GOALS
    FROM Matches
    WHERE SEASON = '2021-2022'
    GROUP BY AWAY_TEAM
) team_goals
GROUP BY TEAM
ORDER BY total_goals DESC
LIMIT 1;

-- 29. How many teams have home stadiums in each city or country?
SELECT s.CITY, s.COUNTRY, COUNT(t.TEAM_NAME) AS total_teams
FROM Teams t
JOIN Stadium s ON t.HOME_STADIUM = s.NAME
GROUP BY s.CITY, s.COUNTRY
ORDER BY total_teams DESC;

-- 30. Which teams had the most home wins in the 2021-2022 season?
SELECT HOME_TEAM, COUNT(*) AS home_wins
FROM Matches
WHERE SEASON = '2021-2022'  -- Change season as needed
AND HOME_TEAM_SCORE > AWAY_TEAM_SCORE
GROUP BY HOME_TEAM
ORDER BY home_wins DESC
LIMIT 1;




---------------------------------------------------------------------------------------------------------Stadium Analysis (From the Stadiums table)


-- 31. Which stadium has the highest capacity?
SELECT NAME AS STADIUM_NAME, CITY, COUNTRY, CAPACITY
FROM Stadium
ORDER BY CAPACITY DESC
LIMIT 1;

-- 32. How many stadiums are located in ‘Russia’ country or ‘London’ city?
SELECT COUNT(*) AS total_stadiums
FROM Stadium
WHERE COUNTRY = 'Russia' OR CITY = 'London';

-- 33. Which stadium hosted the most matches during a season?
SELECT m.SEASON, m.STADIUM, COUNT(m.MATCH_ID) AS match_count
FROM Matches m
GROUP BY m.SEASON, m.STADIUM
ORDER BY match_count DESC
LIMIT 1;

-- 34. What is the average stadium capacity for teams participating in each season?
SELECT m.SEASON, AVG(s.CAPACITY) AS avg_stadium_capacity
FROM Matches m
JOIN Teams t ON m.HOME_TEAM = t.TEAM_NAME
JOIN Stadium s ON t.HOME_STADIUM = s.NAME
GROUP BY m.SEASON
ORDER BY m.SEASON;

-- 35. How many teams play in stadiums with a capacity of more than 50,000?
SELECT COUNT(DISTINCT t.TEAM_NAME) AS total_teams
FROM Teams t
JOIN Stadium s ON t.HOME_STADIUM = s.NAME
WHERE s.CAPACITY > 50000;

-- 36. Which stadium had the highest attendance on average during a season?
SELECT m.SEASON, m.STADIUM, AVG(m.ATTENDANCE) AS avg_attendance
FROM Matches m
WHERE m.ATTENDANCE IS NOT NULL
GROUP BY m.SEASON, m.STADIUM
ORDER BY avg_attendance DESC
LIMIT 1;

-- 37. What is the distribution of stadium capacities by country?
SELECT s.COUNTRY, COUNT(s.NAME) AS total_stadiums, AVG(s.CAPACITY) AS avg_capacity
FROM Stadium s
GROUP BY s.COUNTRY
ORDER BY total_stadiums DESC;




----------------------------------------------------------------------------------------------------Cross-Table Analysis (Combining multiple tables)

-- 38. Which players scored the most goals in matches held at a specific stadium?
SELECT g.PLAYER_ID, p.FIRST_NAME, p.LAST_NAME, g.MATCH_ID, m.STADIUM, COUNT(*) AS goals_scored
FROM Goals g
JOIN Matches m ON g.MATCH_ID = m.MATCH_ID
JOIN Players p ON g.PLAYER_ID = p.PLAYER_ID
WHERE m.STADIUM = 'Wembley Stadium'  -- Change to any specific stadium
GROUP BY g.PLAYER_ID, p.FIRST_NAME, p.LAST_NAME, g.MATCH_ID, m.STADIUM
ORDER BY goals_scored DESC
LIMIT 1;

-- 39. Which team won the most home matches in the season 2021-2022?
SELECT HOME_TEAM, COUNT(*) AS home_wins
FROM Matches
WHERE SEASON = '2021-2022' 
AND HOME_TEAM_SCORE > AWAY_TEAM_SCORE
GROUP BY HOME_TEAM
ORDER BY home_wins DESC
LIMIT 1;

-- 40. Which players played for a team that scored the most goals in the 2021-2022 season?
WITH TeamGoals AS (
    SELECT TEAM, SUM(TOTAL_GOALS) AS total_goals
    FROM (
        SELECT HOME_TEAM AS TEAM, SUM(HOME_TEAM_SCORE) AS TOTAL_GOALS
        FROM Matches
        WHERE SEASON = '2021-2022'
        GROUP BY HOME_TEAM
        UNION ALL
        SELECT AWAY_TEAM AS TEAM, SUM(AWAY_TEAM_SCORE) AS TOTAL_GOALS
        FROM Matches
        WHERE SEASON = '2021-2022'
        GROUP BY AWAY_TEAM
    ) AS team_goals
    GROUP BY TEAM
    ORDER BY total_goals DESC
    LIMIT 1
)
SELECT p.PLAYER_ID, p.FIRST_NAME, p.LAST_NAME, p.TEAM
FROM Players p
JOIN TeamGoals tg ON p.TEAM = tg.TEAM;

-- 41. How many goals were scored by home teams in matches where attendance was above 50,000?
SELECT SUM(HOME_TEAM_SCORE) AS total_goals
FROM Matches
WHERE ATTENDANCE > 50000;

-- 42. Which players played in matches where the score difference (home team score - away team score) was the highest?
WITH MaxScoreDifference AS (
    SELECT MATCH_ID, ABS(HOME_TEAM_SCORE - AWAY_TEAM_SCORE) AS score_diff
    FROM Matches
    ORDER BY score_diff DESC
    LIMIT 1
)
SELECT DISTINCT p.PLAYER_ID, p.FIRST_NAME, p.LAST_NAME, g.MATCH_ID
FROM Players p
JOIN Goals g ON p.PLAYER_ID = g.PLAYER_ID
JOIN MaxScoreDifference msd ON g.MATCH_ID = msd.MATCH_ID;

-- 43. How many goals did players score in matches that ended in penalty shootouts?
SELECT COUNT(*) AS total_goals
FROM Goals g
JOIN Matches m ON g.MATCH_ID = m.MATCH_ID
WHERE m.PENALTY_SHOOT_OUT = 1;

-- 44. What is the distribution of home team wins vs away team wins by country for all seasons?
SELECT t.COUNTRY, 
       SUM(CASE WHEN m.HOME_TEAM_SCORE > m.AWAY_TEAM_SCORE THEN 1 ELSE 0 END) AS home_wins,
       SUM(CASE WHEN m.AWAY_TEAM_SCORE > m.HOME_TEAM_SCORE THEN 1 ELSE 0 END) AS away_wins
FROM Matches m
JOIN Teams t ON m.HOME_TEAM = t.TEAM_NAME
GROUP BY t.COUNTRY
ORDER BY home_wins DESC, away_wins DESC;

-- 45. Which team scored the most goals in the highest-attended matches?
SELECT TEAM, SUM(TOTAL_GOALS) AS total_goals
FROM (
    SELECT HOME_TEAM AS TEAM, SUM(HOME_TEAM_SCORE) AS TOTAL_GOALS
    FROM Matches
    WHERE ATTENDANCE > 80000  -- Adjust for "highest-attended" threshold
    GROUP BY HOME_TEAM
    UNION ALL
    SELECT AWAY_TEAM AS TEAM, SUM(AWAY_TEAM_SCORE) AS TOTAL_GOALS
    FROM Matches
    WHERE ATTENDANCE > 80000
    GROUP BY AWAY_TEAM
) AS team_goals
GROUP BY TEAM
ORDER BY total_goals DESC
LIMIT 1;

-- 46. Which players assisted the most goals in matches where their team lost? (Top 3)
SELECT g.ASSIST AS player_id, p.FIRST_NAME, p.LAST_NAME, COUNT(*) AS total_assists
FROM Goals g
JOIN Players p ON g.ASSIST = p.PLAYER_ID
JOIN Matches m ON g.MATCH_ID = m.MATCH_ID
WHERE (m.HOME_TEAM = p.TEAM AND m.HOME_TEAM_SCORE < m.AWAY_TEAM_SCORE)
   OR (m.AWAY_TEAM = p.TEAM AND m.AWAY_TEAM_SCORE < m.HOME_TEAM_SCORE)
GROUP BY g.ASSIST, p.FIRST_NAME, p.LAST_NAME
ORDER BY total_assists DESC
LIMIT 3;

-- 47. What is the total number of goals scored by players who are positioned as defenders?
SELECT COUNT(*) AS total_goals
FROM Goals g
JOIN Players p ON g.PLAYER_ID = p.PLAYER_ID
WHERE p.POSITION = 'Defender';

-- 48. Which players scored goals in matches that were held in stadiums with a capacity over 60,000?
SELECT DISTINCT g.PLAYER_ID, p.FIRST_NAME, p.LAST_NAME, m.STADIUM, s.CAPACITY
FROM Goals g
JOIN Matches m ON g.MATCH_ID = m.MATCH_ID
JOIN Players p ON g.PLAYER_ID = p.PLAYER_ID
JOIN Stadium s ON m.STADIUM = s.NAME
WHERE s.CAPACITY > 60000;

-- 49. How many goals were scored in matches played in cities with specific stadiums in a season?
SELECT m.SEASON, s.CITY, COUNT(*) AS total_goals
FROM Matches m
JOIN Stadium s ON m.STADIUM = s.NAME
JOIN Goals g ON m.MATCH_ID = g.MATCH_ID
WHERE m.SEASON = '2021-2022'  -- Change season as needed
GROUP BY m.SEASON, s.CITY
ORDER BY total_goals DESC;

-- 50. Which players scored goals in matches with the highest attendance (over 100,000)?
SELECT DISTINCT g.PLAYER_ID, p.FIRST_NAME, p.LAST_NAME, m.ATTENDANCE
FROM Goals g
JOIN Matches m ON g.MATCH_ID = m.MATCH_ID
JOIN Players p ON g.PLAYER_ID = p.PLAYER_ID
WHERE m.ATTENDANCE > 100000
ORDER BY m.ATTENDANCE DESC;




-----------------------------------------------------------------------------------------------------Additional Complex Queries (Combining multiple aspects)



-- 51. What is the average number of goals scored by each team in the first 30 minutes of a match?
SELECT TEAM,ROUND(AVG(goals_scored),0) AS avg_goals_first_30_min
FROM (
    SELECT g.PLAYER_ID, p.TEAM, COUNT(*) AS goals_scored
    FROM goals as g
    JOIN players p ON g.PLAYER_ID = p.PLAYER_ID
    WHERE g.DURATION <= 30
    GROUP BY g.PLAYER_ID, p.TEAM
	) AS first_30_min_goals
GROUP BY TEAM
ORDER BY avg_goals_first_30_min DESC;

-- 52. Which stadium had the highest average score difference between home and away teams?
SELECT m.STADIUM, ROUND(AVG(ABS(m.HOME_TEAM_SCORE - m.AWAY_TEAM_SCORE)), 2) AS avg_score_diff
FROM Matches m
GROUP BY m.STADIUM
ORDER BY avg_score_diff DESC
LIMIT 1;

-- 53. How many players scored in every match they played during a given season?
SELECT COUNT(*) AS total_players
FROM (
    SELECT g.PLAYER_ID, COUNT(DISTINCT g.MATCH_ID) AS matches_played, COUNT(*) AS goals_scored
    FROM Goals g
    JOIN Matches m ON g.MATCH_ID = m.MATCH_ID
    WHERE m.SEASON = '2021-2022'  -- Change season as needed
    GROUP BY g.PLAYER_ID
    HAVING COUNT(DISTINCT g.MATCH_ID) = COUNT(*)  -- Player scored in every match they played
) AS consistent_scorers;

-- 54. Which teams won the most matches with a goal difference of 3 or more in the 2021-2022 season?
SELECT winning_team, COUNT(*) AS match_wins
FROM (
    SELECT MATCH_ID,
           CASE 
               WHEN HOME_TEAM_SCORE - AWAY_TEAM_SCORE >= 3 THEN HOME_TEAM
               WHEN AWAY_TEAM_SCORE - HOME_TEAM_SCORE >= 3 THEN AWAY_TEAM
               ELSE NULL
           END AS winning_team
    FROM Matches
    WHERE SEASON = '2021-2022'
) AS dominant_wins
WHERE winning_team IS NOT NULL
GROUP BY winning_team
ORDER BY match_wins DESC
LIMIT 1;

-- 55. Which player from a specific country has the highest goals per match ratio?
SELECT p.PLAYER_ID, p.FIRST_NAME, p.LAST_NAME, p.NATIONALITY, 
       ROUND(CAST(COUNT(g.PLAYER_ID) AS NUMERIC) / COUNT(DISTINCT g.MATCH_ID), 2) AS goals_per_match
FROM Goals g
JOIN Players p ON g.PLAYER_ID = p.PLAYER_ID
WHERE p.NATIONALITY = 'Brazil'  -- Change to any specific country
GROUP BY p.PLAYER_ID, p.FIRST_NAME, p.LAST_NAME, p.NATIONALITY
ORDER BY goals_per_match DESC
LIMIT 1;



