--creates a table to perserve future matches
CREATE TABLE full_matches_2025 AS
SELECT * FROM matches2025;

--we only want games that have already taken place
DELETE FROM matches_2025 
WHERE winner IS NULL;



