--creates a league table for each available season that we have
CREATE VIEW table_2025 AS
WITH team_stats AS (SELECT team, SUM(points) AS points, SUM(goals_for) AS goals_for, SUM(goals_against) AS goals_against,
	(SUM(goals_for)- SUM(goals_against)) AS goal_diff
FROM (SELECT home_team AS team, (CASE WHEN winner = 'HOME_TEAM' THEN 3 WHEN winner = 'DRAW' THEN 1 ELSE 0 END) AS points,
	SUM(home_team_goals) AS goals_for, SUM(away_team_goals) AS goals_against FROM matches_2025 GROUP BY team
UNION ALL SELECT away_team AS team, (CASE WHEN winner = 'AWAY_TEAM' THEN 3 WHEN winner = 'DRAW' THEN 1 ELSE 0 END) AS points,
	SUM(away_team_goals) AS goals_for, SUM(home_team_goals) AS goals_against FROM matches_2025 GROUP BY team)
GROUP BY team)
SELECT RANK() OVER (ORDER BY points DESC, goal_diff DESC, goals_for DESC) AS position, team, points,
	goals_for, goals_against, goal_diff FROM team_stats ORDER BY position;

CREATE VIEW table_2024 AS
WITH team_stats AS (SELECT team, SUM(points) AS points, SUM(goals_for) AS goals_for, SUM(goals_against) AS goals_against,
	(SUM(goals_for)- SUM(goals_against)) AS goal_diff
FROM (SELECT home_team AS team, (CASE WHEN winner = 'HOME_TEAM' THEN 3 WHEN winner = 'DRAW' THEN 1 ELSE 0 END) AS points,
	SUM(home_team_goals) AS goals_for, SUM(away_team_goals) AS goals_against FROM matches_2024 GROUP BY team
UNION ALL SELECT away_team AS team, (CASE WHEN winner = 'AWAY_TEAM' THEN 3 WHEN winner = 'DRAW' THEN 1 ELSE 0 END) AS points,
	SUM(away_team_goals) AS goals_for, SUM(home_team_goals) AS goals_against FROM matches_2024 GROUP BY team)
GROUP BY team)
SELECT RANK() OVER (ORDER BY points DESC, goal_diff DESC, goals_for DESC) AS position, team, points,
	goals_for, goals_against, goal_diff FROM team_stats ORDER BY position;

CREATE VIEW table_2023 AS
WITH team_stats AS (SELECT team, SUM(points) AS points, SUM(goals_for) AS goals_for, SUM(goals_against) AS goals_against,
	(SUM(goals_for)- SUM(goals_against)) AS goal_diff
FROM (SELECT home_team AS team, (CASE WHEN winner = 'HOME_TEAM' THEN 3 WHEN winner = 'DRAW' THEN 1 ELSE 0 END) AS points,
	SUM(home_team_goals) AS goals_for, SUM(away_team_goals) AS goals_against FROM matches_2023 GROUP BY team
UNION ALL SELECT away_team AS team, (CASE WHEN winner = 'AWAY_TEAM' THEN 3 WHEN winner = 'DRAW' THEN 1 ELSE 0 END) AS points,
	SUM(away_team_goals) AS goals_for, SUM(home_team_goals) AS goals_against FROM matches_2023 GROUP BY team)
GROUP BY team)
SELECT RANK() OVER (ORDER BY points DESC, goal_diff DESC, goals_for DESC) AS position, team, points,
	goals_for, goals_against, goal_diff FROM team_stats ORDER BY position;

--querying over matches_20xx and all_games does the same thing (in most cases)
--query for times a team went goalless over a certain season
SELECT team, COUNT(*) AS times_goalless 
FROM (SELECT home_team AS team FROM matches_2025 WHERE home_team_goals = 0
UNION ALL SELECT away_team AS team FROM matches_2025 WHERE away_team_goals = 0)
GROUP BY team
ORDER BY times_goalless DESC;


--shows the amount of times each team scored each number of goals in a game
SELECT team, goals, COUNT(*) AS TPG
FROM (SELECT home_team AS team, home_team_goals AS goals FROM matches_2025
UNION ALL SELECT away_team AS team, away_team_goals AS goals FROM matches_2025)
GROUP BY team, goals;


--shows a count of goalless matches in a season
SELECT COUNT(*) FROM matches_2025
WHERE home_team_goals = 0 AND away_team_goals = 0;


--shows games where the goal differential was at least 5
SELECT * FROM all_games
WHERE abs(home_team_goals - away_team_goals) >= 5;

--shows games where the away team won by 3+ (UPSET)
SELECT * FROM matches_2025
WHERE away_team_goals - home_team_goals >= 3;

--shows referees goals/game
SELECT ref_name, SUM(goals) * 1.0 / COUNT(ref_name) AS gpg, COUNT(ref_name) AS matches_officiated
FROM ( SELECT ref_name, home_team_goals + away_team_goals AS goals FROM matches_2025)
GROUP BY ref_name
ORDER BY gpg DESC;


--shows goals per half by team
SELECT team, SUM(fhg) AS first_half_goals, SUM(shg) AS second_half_goals
FROM (SELECT home_team AS team, home_team_ht_score AS fhg, 
	(home_team_goals - home_team_ht_score) AS shg FROM matches_2025
UNION ALL SELECT away_team as team, away_team_ht_score AS fhg, 
	(away_team_goals - away_team_ht_score) AS shg FROM matches_2025)
GROUP BY team;


--shows relative table (last 5 games)
WITH team_stats AS (SELECT team, RANK() OVER(PARTITION BY team ORDER BY match_date DESC) AS prev_games, points
FROM (SELECT home_team AS team, match_date, 
	CASE WHEN winner = 'HOME_TEAM' THEN 3 WHEN winner = 'DRAW' THEN 1 ELSE 0 END AS points FROM matches_2025
UNION ALL SELECT away_team AS team, match_date, 
	CASE WHEN winner = 'AWAY_TEAM' THEN 3 WHEN winner = 'DRAW' THEN 1 ELSE 0 END AS points FROM matches_2025))
SELECT team, SUM(points) FROM team_stats WHERE prev_games <= 5 GROUP BY team ORDER BY SUM(points) DESC;





--creates a full_table from all of the data that we have (includes games played)
CREATE VIEW full_table AS
WITH team_stats AS (SELECT team, COUNT(*) AS matches_played, SUM(points) AS points,
SUM(goals_for) AS goals_for, SUM(goals_against) AS goals_against,
(SUM(goals_for) - SUM(goals_against)) AS goal_diff
FROM(SELECT home_team AS team, home_team_goals AS goals_for, away_team_goals AS goals_against,
CASE WHEN winner = 'HOME_TEAM' THEN 3 WHEN winner = 'DRAW' THEN 1 ELSE 0 END AS points FROM all_games
UNION ALL SELECT away_team AS team, away_team_goals AS goals_for, home_team_goals AS goals_against,
CASE WHEN winner = 'AWAY_TEAM' THEN 3 WHEN winner = 'DRAW' THEN 1 ELSE 0 END AS points FROM all_games)
GROUP BY team)
SELECT RANK() OVER(ORDER BY points DESC, goal_diff DESC, goals_for DESC) AS position, team, matches_played,
points, goals_for , goals_against, goal_diff
FROM team_stats ORDER BY position ASC;
