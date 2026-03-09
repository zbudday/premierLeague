import os
import requests
import json
import sqlite3


"""
def write_api_key(API_KEY):
    with open("football_api.txt", "w") as file:
        file.write(API_KEY)

write_api_key("put api code here")
"""
#or just create a .txt with your API key within the same folder

with open("football_api.txt", "r") as file:
    API_KEY = file.read()

#Headers to call
headers = {"X-Auth-Token":API_KEY}

#folder path of file location 
folder_path = os.path.dirname(os.path.abspath(__file__))




#creates a sqlite db in the same folder as the script
conn = sqlite3.connect(f"{folder_path}/PL_2023_2025.db")
cursor = conn.cursor()

#function to create table
def create_table(year):
    cursor.execute(f"""
        CREATE TABLE IF NOT EXISTS matches_{year} ( 
                match_id INTEGER PRIMARY KEY AUTOINCREMENT,
                match_date DATE,
                matchday INTEGER,
                competition TEXT,
                home_team TEXT,
                away_team TEXT,
                home_team_goals INTEGER,
                away_team_goals INTEGER,
                winner TEXT,
                home_team_ht_score INTEGER,
                away_team_ht_score INTEGER,
                ref_name TEXT)
    """)

#function to gather data from API and add to table
def add_matches(year):

    response = requests.get(
        "https://api.football-data.org/v4/competitions/PL/matches",
        headers=headers,
        params= {"season": year} 
    )
    data = response.json()


    for i in range(len(data["matches"])):
        utc_date = (data["matches"][i]['utcDate'])
        matchday =(data["matches"][i]['matchday'])
        competition = (data["matches"][i]['competition']['code'])
        home_team = (data["matches"][i]['homeTeam']['name'])
        away_team = (data["matches"][i]['awayTeam']['name'])
        home_ft = (data["matches"][i]['score']['fullTime']['home'])
        away_ft = (data["matches"][i]['score']['fullTime']['away'])
        winner = (data["matches"][i]['score']['winner'])
        home_ht = (data["matches"][i]['score']['halfTime']['home'])
        away_ht = (data["matches"][i]['score']['halfTime']['away'])
        ref = (data["matches"][i]['referees'][0]['name']) if (data["matches"][i]['referees']) else None 

        cursor.execute(f"""
            INSERT INTO matches_{year}(match_date, matchday, competition, home_team, away_team, home_team_goals, away_team_goals, 
                                    winner, home_team_ht_score, away_team_ht_score, ref_name)
            VALUES (?,?,?,?,?,?,?,?,?,?,?)
            """, (utc_date, matchday, competition, home_team, away_team, 
                    home_ft, away_ft, winner, home_ht, away_ht, ref)) 


#uncomment these following calls during first runtime
"""
create_table(2023)
add_matches(2023)

create_table(2024)
add_matches(2024)

create_table(2025)
add_matches(2025)

conn.commit()
"""


"""
cursor.execute("SELECT * FROM matches_2023 LIMIT 5")
rows = cursor.fetchall()
for row in rows:
    print(row)


cursor.execute("SELECT name FROM sqlite_master WHERE type='table';")
print(cursor.fetchall())
"""


def head_to_head(team1, team2):
    cursor.execute("""
        SELECT * FROM all_games 
        WHERE (away_team = ? OR home_team = ?)
        AND (away_team = ? OR home_team = ?)
        """, (team1, team1, team2, team2))
    print(cursor.fetchall())


#head_to_head("Manchester City FC", "Tottenham Hotspur FC")

