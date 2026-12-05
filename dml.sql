/* 
William Robertson
Jacob Silva
CS-3743-001
Dr. Kirsten Webbe Richards
05/04/2025
*/

-- William Robertson
-- Query 1: A select statement that includes at least two aggregate functions
-- Shows the total weight carried and value of a CHARACTERS inventory (in this case the character with an id of 2)
SELECT CONCAT(CHAR_FNAME, ' ', CHAR_LNAME) AS 'Character Name', CONCAT(SUM(EQUIP_LBS), ' lbs') AS 'Total Weight', CONCAT(SUM(EQUIP_COST_GOLD), ' G') AS 'Total Inventory Value'
FROM CHARACTERS C
JOIN CHARACTER_EQUIPMENT CE
ON C.CHAR_ID = CE.CHAR_ID
JOIN EQUIPMENT E
ON CE.EQUIP_ID = E.EQUIP_ID
WHERE C.CHAR_ID = 2
;

-- William Robertson
-- Query 2: A select statements that uses at least one join, concatenation, and distinct clause
-- Selects all spells (concated with their school) known by CHARACTERS in a campaign (in this case campaign 4), along with their spell level
SELECT DISTINCT CONCAT(SCHOOL_NAME, ' - ', SPELL_NAME) AS 'Display Name', SPELL_LEVEL AS 'Spell Level'
FROM
CAMPAIGN C
JOIN CHARACTERS CH
ON C.CAMPAIGN_ID = CH.CAMPAIGN_ID
JOIN CHARACTER_SPELLS CS
ON CH.CHAR_ID = CS.CHAR_ID
JOIN SPELLS S
ON CS.SPELL_ID = S.SPELL_ID
JOIN SPELL_SCHOOL SS
ON S.SCHOOL_ID = SS.SCHOOL_ID
WHERE C.CAMPAIGN_ID = 4
ORDER BY SPELL_LEVEL, CONCAT(SCHOOL_NAME, ' - ', SPELL_NAME)
;

-- Jacob Silva
-- Query 3: A select statement that uses at least one subquery
-- Uses subqueries to return the intersection of spells known by two specified classes
SELECT SPELL_LEVEL, S.SPELL_ID, SPELL_NAME, SPELL_DESC
FROM CLASS C
JOIN CLASS_SPELLS CS
ON C.CLASS_ID = CS.CLASS_ID
JOIN SPELLS S 
ON CS.SPELL_ID = S.SPELL_ID
WHERE CLASS_NAME = 'wizard'
AND S.SPELL_ID IN(
    SELECT S.SPELL_ID
    FROM CLASS C
    JOIN CLASS_SPELLS CS
    ON C.CLASS_ID = CS.CLASS_ID
    JOIN SPELLS S 
    ON CS.SPELL_ID = S.SPELL_ID
    AND CLASS_NAME = 'warlock')
ORDER BY SPELL_LEVEL, SPELL_NAME
;

-- Jacob Silva
-- Query 4: A select statement that uses an order by clause

-- All warlock and wizard spells from level 0-9, separated by class
SELECT SPELL_LEVEL, S.SPELL_ID, SPELL_NAME, CLASS_NAME, SPELL_DESC
FROM CLASS C
JOIN CLASS_SPELLS CS
ON C.CLASS_ID = CS.CLASS_ID
JOIN SPELLS S 
ON CS.SPELL_ID = S.SPELL_ID
WHERE (CLASS_NAME = 'wizard'
OR CLASS_NAME = 'warlock')
-- AND SPELL_LEVEL > 6
ORDER BY SPELL_LEVEL, CLASS_NAME, SPELL_NAME
;

-- Trigger Queries exempted from this assignment due to trigger events not fitting into current database design

-- Extra Queries Written:

-- Jacob Silva
-- Number of campaigns run by each DM
SELECT PLAYER_FNAME AS DM, COUNT(C.DM_ID) AS "No. Campaigns"
FROM PLAYER P
JOIN DM D
ON P.PLAYER_ID = D.PLAYER_ID
JOIN CAMPAIGN C
ON D.DM_ID = C.DM_ID
GROUP BY DM
;

-- Jacob Silva
-- Name of campaign and DM
SELECT CAMPAIGN_NAME, PLAYER_FNAME DM
FROM CAMPAIGN C
JOIN DM D 
ON C.DM_ID = D.DM_ID
JOIN PLAYER P 
ON P.PLAYER_ID = D.PLAYER_ID
;

-- Jacob Silva
-- Character name and stats, only matching specified race. Includes player's name
SELECT CHAR_FNAME char_name, RACE_NAME race, CHAR_STR STR, CHAR_DEX DEX, CHAR_CON CON, CHAR_INT "INT", CHAR_WIS WIS, CHAR_CHA CHA, PLAYER_FNAME player
FROM RACE r 
JOIN CHARACTERS c
ON r.RACE_ID = c.RACE_ID
JOIN PLAYER p 
ON c.PLAYER_ID = p.PLAYER_ID
WHERE r.RACE_NAME = 'human'
;

-- Jacob Silva
-- Total character level for all CHARACTERS in table
SELECT CHAR_FNAME, COUNT(CLASS_ID) AS "Character Level"
FROM CHARACTERS C
JOIN CHARACTER_LEVEL CL
ON C.CHAR_ID = CL.CHAR_ID
GROUP BY CL.CHAR_ID
;

-- Jacob Silva
-- Total levels of each class a character has gained
SELECT CHAR_FNAME "Character", CLASS_NAME Class, COUNT(CL.CLASS_ID) AS "Class Level"
FROM CHARACTERS C
JOIN CHARACTER_LEVEL L
ON C.CHAR_ID = L.CHAR_ID
JOIN CLASS CL 
ON CL.CLASS_ID = L.CLASS_ID
GROUP BY CL.CLASS_ID, C.CHAR_ID
ORDER BY CHAR_FNAME
;

-- Jacob Silva
-- Uses subqueries to return the intersection of spells known by three specified classes
SELECT SPELL_LEVEL, S.SPELL_ID, SPELL_NAME, SPELL_DESC
FROM CLASS C
JOIN CLASS_SPELLS CS
ON C.CLASS_ID = CS.CLASS_ID
JOIN SPELLS S 
ON CS.SPELL_ID = S.SPELL_ID
WHERE CLASS_NAME = 'wizard'
AND S.SPELL_ID IN(
    SELECT S.SPELL_ID
    FROM CLASS C
    JOIN CLASS_SPELLS CS
    ON C.CLASS_ID = CS.CLASS_ID
    JOIN SPELLS S 
    ON CS.SPELL_ID = S.SPELL_ID
    AND CLASS_NAME = 'warlock'
    AND S.SPELL_ID IN(
	SELECT S.SPELL_ID
	FROM CLASS C
	JOIN CLASS_SPELLS CS
	ON C.CLASS_ID = CS.CLASS_ID
	JOIN SPELLS S 
	ON CS.SPELL_ID = S.SPELL_ID
	AND CLASS_NAME = 'sorcerer'
	))
ORDER BY SPELL_LEVEL, SPELL_NAME
;

-- Jacob Silva
-- Returns a list of a logical OR of the Spells known by the two specified classes.  
SELECT DISTINCT SPELL_LEVEL, S.SPELL_ID, SPELL_NAME, SPELL_DESC
FROM CLASS C
JOIN CLASS_SPELLS CS
ON C.CLASS_ID = CS.CLASS_ID
JOIN SPELLS S 
ON CS.SPELL_ID = S.SPELL_ID
WHERE (CLASS_NAME = 'wizard'
OR CLASS_NAME = 'warlock')
ORDER BY SPELL_LEVEL, SPELL_NAME
;

-- Jacob Silva
-- Orders spells by ascending level and includes spell school for each spell
SELECT 
    SPELL_LEVEL Lvl, 
    SPELL_NAME Spell, 
    SCHOOL_NAME AS "Spell School",
    CHAR_FNAME AS Spellcaster 
FROM 
SPELL_SCHOOL SS
JOIN SPELLS S
ON SS.SCHOOL_ID = S.SCHOOL_ID
JOIN CHARACTER_SPELLS CS
ON S.SPELL_ID = CS.SPELL_ID
JOIN CHARACTERS C
ON C.CHAR_ID = CS.CHAR_ID
-- WHERE
-- C.CHAR_FNAME = 'CALEB'
;

-- Jacob Silva
-- Returns all character equipment
SELECT CH_EQUIP_ID, CHAR_FNAME, EQUIP_NAME, EQUIP_TYPE_NAME
FROM EQUIPMENT_TYPE T
JOIN EQUIPMENT E 
ON T.EQUIP_TYPE_ID = E.EQUIP_TYPE_ID
JOIN CHARACTER_EQUIPMENT CE
ON CE.EQUIP_ID = E.EQUIP_ID
JOIN CHARACTERS C
ON C.CHAR_ID = CE.CHAR_ID
ORDER BY EQUIP_TYPE_NAME
;

-- Jacob Silva
-- Returns character class features for wizard class up to level 5
SELECT DISTINCT CLASS_NAME CLASS, FEATURE_NAME, FEATURE_DESC "DESCRIPTION"
FROM FEATURES F 
JOIN CLASS_FEATURES CF
ON F.FEATURE_ID =CF.FEATURE_ID
JOIN CLASS C 
ON CF.CLASS_ID = C.CLASS_ID
WHERE C.CLASS_NAME = 'wizard'
AND FEATURE_LEVEL <= 5
-- ORDER BY FEATURE_LEVEL
;

-- Jacob Silva
-- Counts how many different character classes have access to each spell and returns in descending order
SELECT SPELL_NAME, COUNT(SPELL_NAME) NUM_CLASSES
FROM SPELLS S 
JOIN CLASS_SPELLS CS
ON S.SPELL_ID = CS.SPELL_ID
JOIN CLASS C 
ON CS.CLASS_ID = C.CLASS_ID
GROUP BY SPELL_NAME
ORDER BY NUM_CLASSES DESC
;

-- Jacob Silva
-- Returns all CHARACTERS in all campaigns. Includes character stats and Player name
SELECT CHAR_ID, CHAR_FNAME char_name, RACE_NAME race, CHAR_STR STR, CHAR_DEX DEX, CHAR_CON CON, CHAR_INT "INT", CHAR_WIS WIS, CHAR_CHA CHA, PLAYER_FNAME player
FROM RACE r 
JOIN CHARACTERS c
ON r.RACE_ID = c.RACE_ID
JOIN PLAYER p 
ON c.PLAYER_ID = p.PLAYER_ID
ORDER BY CHAR_ID
;

-- Jacob Silva
-- Returns all character's feats and which ability it applies to
SELECT CHAR_FNAME, SKILL_NAME, SKILL_ABILITY
FROM CHARACTERS C 
JOIN PROFICIENCIES P 
ON C.CHAR_ID = P.CHAR_ID
JOIN SKILLS S 
ON S.SKILL_ID = P.SKILL_ID
;

-- Jacob Silva
-- Returns a list of all CHARACTERS and their Background archetype
SELECT CONCAT(CHAR_FNAME, " ", CHAR_LNAME) AS "Character", BACKGROUND_NAME Background
FROM CHARACTERS C 
JOIN BACKGROUND B
ON C.BACKGROUND_ID = B.BACKGROUND_ID
ORDER BY BACKGROUND_NAME
;

-- Jacob Silva
-- Returns a list in descending order of the total number of CHARACTERS with each Background
SELECT B.BACKGROUND_NAME Background, COUNT(C.BACKGROUND_ID) AS "No. CHARACTERS"
FROM CHARACTERS C 
JOIN BACKGROUND B
ON C.BACKGROUND_ID = B.BACKGROUND_ID
GROUP BY B.BACKGROUND_NAME
ORDER BY COUNT(C.BACKGROUND_ID) DESC
;

-- Jacob Silva
-- Return a list of CHARACTERS that belong to Campaigns of a specific DM
-- Includes Character Level, name of Campaign and Player 
SELECT 
    CONCAT(CHAR_FNAME, " ", CHAR_LNAME) AS "Character", 
    COUNT("Character") AS "Character Lvl",
    CAMPAIGN_NAME Campaign, 
    CONCAT(PL.PLAYER_FNAME, " ", PL.PLAYER_LNAME) Player,
    CONCAT(P.PLAYER_FNAME, " ", P.PLAYER_LNAME) DM
FROM PLAYER PL 
JOIN CHARACTERS CH 
ON PL.PLAYER_ID = CH.PLAYER_ID
JOIN CHARACTER_LEVEL CL
ON CH.CHAR_ID = CL.CHAR_ID
JOIN CAMPAIGN C
ON CH.CAMPAIGN_ID = C.CAMPAIGN_ID
JOIN DM D 
ON C.DM_ID = D.DM_ID
JOIN PLAYER P 
ON D.PLAYER_ID = P.PLAYER_ID
WHERE C.DM_ID = 1
GROUP BY 
    CONCAT(CHAR_FNAME, " ", CHAR_LNAME), 
    Campaign, 
    PLAYER, 
    DM
; 

-- Jacob Silva
-- Return a list of CHARACTERS that belong to all Campaigns 
-- Includes Character Level, name of Campaign, Player and DM 
SELECT 
    CONCAT(CHAR_FNAME, " ", CHAR_LNAME) AS "Character", 
    COUNT("Character") AS "Character Lvl",
    CAMPAIGN_NAME Campaign, 
    CONCAT(PL.PLAYER_FNAME, " ", PL.PLAYER_LNAME) Player,
    CONCAT(P.PLAYER_FNAME, " ", P.PLAYER_LNAME) DM
FROM PLAYER PL 
JOIN CHARACTERS CH 
ON PL.PLAYER_ID = CH.PLAYER_ID
JOIN CHARACTER_LEVEL CL
ON CH.CHAR_ID = CL.CHAR_ID
JOIN CAMPAIGN C
ON CH.CAMPAIGN_ID = C.CAMPAIGN_ID
JOIN DM D 
ON C.DM_ID = D.DM_ID
JOIN PLAYER P 
ON D.PLAYER_ID = P.PLAYER_ID
GROUP BY 
    CONCAT(CHAR_FNAME, " ", CHAR_LNAME), 
    Campaign, 
    Player, 
    DM
; 

-- William Robertson
-- Tracks party composition for each campaign: Party size, average level, number of spellcaster levels distributed, half-caster levels, and martial class levels
SELECT C.CAMPAIGN_NAME as 'Campaign', COUNT(DISTINCT CH.CHAR_ID) AS 'Party Size', COUNT(CHL.CHAR_ID)/COUNT(DISTINCT CH.CHAR_ID) AS 'Average Level', SUM(CASE WHEN CL.CLASS_NAME IN ('Bard', 'Cleric', 'Druid', 'Sorcerer', 'Warlock', 'Wizard') THEN 1 ELSE 0 END) AS 'Spellcaster Levels', SUM(CASE WHEN CL.CLASS_NAME IN ('Paladin', 'Ranger') THEN 1 ELSE 0 END) AS 'Half-Caster Levels', SUM(CASE WHEN CL.CLASS_NAME IN ('Barbarian', 'Fighter', 'Monk', 'Rogue') THEN 1 ELSE 0 END) AS 'Martial Class Levels'
FROM CAMPAIGN C
JOIN CHARACTERS CH
ON C.CAMPAIGN_ID = CH.CAMPAIGN_ID
JOIN CHARACTER_LEVEL CHL
ON CH.CHAR_ID = CHL.CHAR_ID
JOIN CLASS CL
ON CHL.CLASS_ID = CL.CLASS_ID
GROUP BY C.CAMPAIGN_NAME
ORDER BY C.CAMPAIGN_NAME
;

-- William Robertson
-- Show all spells able to be prepared or learned by a character based on their class levels
-- First CTE counts the number of levels in each class for a specific character (in this case, character with ID 2)
WITH character_class_levels AS (
    SELECT CL.CLASS_ID, C.CLASS_NAME, COUNT(*) AS class_levels
    FROM CHARACTER_LEVEL CL
    JOIN CLASS C ON CL.CLASS_ID = C.CLASS_ID
    WHERE CL.CHAR_ID = 2
    GROUP BY CL.CLASS_ID
),
-- Second CTE determines the highest spell slot level available for each class
class_max_spell_level AS (
    SELECT C.CLASS_ID, C.CLASS_NAME,
        CASE
            -- Full casters
            WHEN C.CLASS_NAME IN ('Bard', 'Cleric', 'Druid', 'Sorcerer', 'Wizard') THEN
                CASE
                    WHEN CCL.class_levels >= 17 THEN 9
                    WHEN CCL.class_levels >= 15 THEN 8
                    WHEN CCL.class_levels >= 13 THEN 7
                    WHEN CCL.class_levels >= 11 THEN 6
                    WHEN CCL.class_levels >= 9 THEN 5
                    WHEN CCL.class_levels >= 7 THEN 4
                    WHEN CCL.class_levels >= 5 THEN 3
                    WHEN CCL.class_levels >= 3 THEN 2
                    WHEN CCL.class_levels >= 1 THEN 1
                    ELSE 0
                END
            -- Half casters
            WHEN C.CLASS_NAME IN ('Paladin', 'Ranger') THEN
                CASE
                    WHEN CCL.class_levels >= 17 THEN 5
                    WHEN CCL.class_levels >= 13 THEN 4
                    WHEN CCL.class_levels >= 9 THEN 3
                    WHEN CCL.class_levels >= 5 THEN 2
                    WHEN CCL.class_levels >= 2 THEN 1
                    ELSE 0
                END
            -- Third casters not being tracked due to being sub-classes
            -- Warlock (special case)
            WHEN C.CLASS_NAME = 'Warlock' THEN
                CASE
                    WHEN CCL.class_levels >= 9 THEN 5
                    WHEN CCL.class_levels >= 7 THEN 4
                    WHEN CCL.class_levels >= 5 THEN 3
                    WHEN CCL.class_levels >= 3 THEN 2
                    WHEN CCL.class_levels >= 1 THEN 1
                    ELSE 0
                END
            ELSE 0
        END AS max_spell_level
    FROM character_class_levels CCL
    JOIN CLASS C ON CCL.CLASS_ID = C.CLASS_ID
),
-- Third CTE determines the spells available to each class based on their max spell level
-- and the spells they can learn (since not all classes can learn all spells, even if they have the spell slot available)
available_spells AS (
    SELECT DISTINCT S.SPELL_NAME, S.SPELL_LEVEL, C.CLASS_NAME, SS.SCHOOL_NAME
    FROM class_max_spell_level CMSL
    JOIN CLASS_SPELLS CS ON CMSL.CLASS_ID = CS.CLASS_ID
    JOIN SPELLS S ON CS.SPELL_ID = S.SPELL_ID
    JOIN SPELL_SCHOOL SS ON S.SCHOOL_ID = SS.SCHOOL_ID
    JOIN CLASS C ON CMSL.CLASS_ID = C.CLASS_ID
    WHERE S.SPELL_LEVEL <= CMSL.max_spell_level AND S.SPELL_LEVEL > 0 -- Cantrips follow special rules for learning and thus aren't included
)
-- Final query to display the spells available to the character based on their class levels
SELECT SPELL_NAME AS "Spell Name", SPELL_LEVEL AS "Spell Level", GROUP_CONCAT(CLASS_NAME, ', ') AS "Available from Classes"
FROM available_spells
GROUP BY SPELL_NAME, SPELL_LEVEL
ORDER BY SPELL_LEVEL, SPELL_NAME
;
