import express from 'express';
import { pool } from './db.js';

const app = express();

// Serve everything in the public/ folder (HTML, CSS, JS) as web pages
app.use(express.static('public'));

// List of all characters, with race, campaign, player and total level
app.get('/api/characters', async (req, res) => {
  const [rows] = await pool.query(`
    SELECT C.CHAR_ID AS id,
           CONCAT(C.CHAR_FNAME, ' ', IFNULL(C.CHAR_LNAME, '')) AS name,
           R.RACE_NAME AS race,
           CA.CAMPAIGN_NAME AS campaign,
           CONCAT(P.PLAYER_FNAME, ' ', P.PLAYER_LNAME) AS player,
           (SELECT COUNT(*) FROM CHARACTER_LEVEL L WHERE L.CHAR_ID = C.CHAR_ID) AS level
    FROM CHARACTERS C
    JOIN RACE R      ON R.RACE_ID = C.RACE_ID
    JOIN PLAYER P    ON P.PLAYER_ID = C.PLAYER_ID
    JOIN CAMPAIGN CA ON CA.CAMPAIGN_ID = C.CAMPAIGN_ID
    ORDER BY CA.CAMPAIGN_NAME, C.CHAR_FNAME`);
  res.json(rows);
});

// Everything about one character: sheet, classes, equipment, spells
app.get('/api/characters/:id', async (req, res) => {
  const id = req.params.id;

  const [[character]] = await pool.query(`
    SELECT C.*, R.RACE_NAME, B.BACKGROUND_NAME, A.ALIGNMENT_NAME, CA.CAMPAIGN_NAME,
           CONCAT(P.PLAYER_FNAME, ' ', P.PLAYER_LNAME) AS PLAYER_NAME
    FROM CHARACTERS C
    JOIN RACE R       ON R.RACE_ID = C.RACE_ID
    JOIN BACKGROUND B ON B.BACKGROUND_ID = C.BACKGROUND_ID
    JOIN ALIGNMENT A  ON A.ALIGNMENT_ID = C.ALIGNMENT_ID
    JOIN CAMPAIGN CA  ON CA.CAMPAIGN_ID = C.CAMPAIGN_ID
    JOIN PLAYER P     ON P.PLAYER_ID = C.PLAYER_ID
    WHERE C.CHAR_ID = ?`, [id]);

  if (!character) return res.status(404).json({ error: 'Character not found' });

  const [classes] = await pool.query(`
    SELECT CL.CLASS_NAME AS name, COUNT(*) AS levels
    FROM CHARACTER_LEVEL L
    JOIN CLASS CL ON CL.CLASS_ID = L.CLASS_ID
    WHERE L.CHAR_ID = ?
    GROUP BY CL.CLASS_ID, CL.CLASS_NAME
    ORDER BY levels DESC`, [id]);

  const [equipment] = await pool.query(`
    SELECT E.EQUIP_NAME AS name, CE.CH_EQUIP_NICKNAME AS nickname,
           T.EQUIP_TYPE_NAME AS type, E.EQUIP_LBS AS lbs, E.EQUIP_COST_GOLD AS gold
    FROM CHARACTER_EQUIPMENT CE
    JOIN EQUIPMENT E      ON E.EQUIP_ID = CE.EQUIP_ID
    JOIN EQUIPMENT_TYPE T ON T.EQUIP_TYPE_ID = E.EQUIP_TYPE_ID
    WHERE CE.CHAR_ID = ?
    ORDER BY T.EQUIP_TYPE_NAME, E.EQUIP_NAME`, [id]);

  const [spells] = await pool.query(`
    SELECT S.SPELL_NAME AS name, S.SPELL_LEVEL AS level, SS.SCHOOL_NAME AS school
    FROM CHARACTER_SPELLS CS
    JOIN SPELLS S        ON S.SPELL_ID = CS.SPELL_ID
    JOIN SPELL_SCHOOL SS ON SS.SCHOOL_ID = S.SCHOOL_ID
    WHERE CS.CHAR_ID = ?
    ORDER BY S.SPELL_LEVEL, S.SPELL_NAME`, [id]);

  res.json({ character, classes, equipment, spells });
});

// ---------- Spells ----------

// Options for the spell browser's filters
app.get('/api/spell-filters', async (req, res) => {
  const [classes] = await pool.query(`
    SELECT DISTINCT C.CLASS_NAME AS name
    FROM CLASS C
    JOIN CLASS_SPELLS CS ON CS.CLASS_ID = C.CLASS_ID
    ORDER BY name`);
  const [schools] = await pool.query(`
    SELECT SCHOOL_NAME AS name FROM SPELL_SCHOOL ORDER BY name`);
  res.json({
    classes: classes.map(c => c.name),
    schools: schools.map(s => s.name),
  });
});

// Turn ?class=Wizard&class=Warlock (or ?class=Wizard,Warlock) into ['Wizard', 'Warlock']
const toList = value =>
  [].concat(value ?? [])
    .flatMap(v => String(v).split(','))
    .map(v => v.trim())
    .filter(Boolean);

// Spell list with optional filters:
//   ?class=Wizard&class=Warlock   spells on these class lists
//   &match=all                    ...on ALL of them (like Query 3), default is ANY
//   &level=0&level=1              cantrips and 1st-level only
//   &school=Evocation
//   &q=fire                       name contains "fire"
app.get('/api/spells', async (req, res) => {
  const classes = toList(req.query.class);
  const levels = toList(req.query.level)
    .map(Number)
    .filter(n => Number.isInteger(n) && n >= 0 && n <= 9);
  const schools = toList(req.query.school);
  const matchAll = req.query.match === 'all';
  const q = String(req.query.q ?? '').trim();

  const where = [];
  const params = [];

  if (classes.length) {
    // Spells whose class list includes the chosen classes (any one, or all of them)
    where.push(`S.SPELL_ID IN (
      SELECT CS2.SPELL_ID
      FROM CLASS_SPELLS CS2
      JOIN CLASS C2 ON C2.CLASS_ID = CS2.CLASS_ID
      WHERE C2.CLASS_NAME IN (?)
      GROUP BY CS2.SPELL_ID
      HAVING COUNT(DISTINCT C2.CLASS_ID) >= ?)`);
    params.push(classes, matchAll ? classes.length : 1);
  }
  if (levels.length) {
    where.push('S.SPELL_LEVEL IN (?)');
    params.push(levels);
  }
  if (schools.length) {
    where.push('SS.SCHOOL_NAME IN (?)');
    params.push(schools);
  }
  if (q) {
    where.push('S.SPELL_NAME LIKE ?');
    params.push(`%${q}%`);
  }

  const [rows] = await pool.query(`
    SELECT S.SPELL_ID AS id, S.SPELL_NAME AS name, S.SPELL_LEVEL AS level,
           SS.SCHOOL_NAME AS school,
           GROUP_CONCAT(DISTINCT C.CLASS_NAME ORDER BY C.CLASS_NAME SEPARATOR ', ') AS classes
    FROM SPELLS S
    JOIN SPELL_SCHOOL SS      ON SS.SCHOOL_ID = S.SCHOOL_ID
    LEFT JOIN CLASS_SPELLS CS ON CS.SPELL_ID = S.SPELL_ID
    LEFT JOIN CLASS C         ON C.CLASS_ID = CS.CLASS_ID
    ${where.length ? 'WHERE ' + where.join(' AND ') : ''}
    GROUP BY S.SPELL_ID, S.SPELL_NAME, S.SPELL_LEVEL, SS.SCHOOL_NAME
    ORDER BY S.SPELL_LEVEL, S.SPELL_NAME`, params);

  res.json(rows);
});

// One spell, including its full description
app.get('/api/spells/:id', async (req, res) => {
  const [[spell]] = await pool.query(`
    SELECT S.SPELL_ID AS id, S.SPELL_NAME AS name, S.SPELL_LEVEL AS level,
           SS.SCHOOL_NAME AS school, S.SPELL_DESC AS description
    FROM SPELLS S
    JOIN SPELL_SCHOOL SS ON SS.SCHOOL_ID = S.SCHOOL_ID
    WHERE S.SPELL_ID = ?`, [req.params.id]);

  if (!spell) return res.status(404).json({ error: 'Spell not found' });
  res.json(spell);
});

// One character's inventory weight and value (Query 1 from dml.sql)
app.get('/api/characters/:id/inventory-summary', async (req, res) => {
  const [rows] = await pool.query(`
    SELECT SUM(E.EQUIP_LBS) AS totalLbs, SUM(E.EQUIP_COST_GOLD) AS totalGold
    FROM CHARACTER_EQUIPMENT CE
    JOIN EQUIPMENT E ON E.EQUIP_ID = CE.EQUIP_ID
    WHERE CE.CHAR_ID = ?`, [req.params.id]);
  res.json(rows[0]);
});

app.listen(process.env.PORT, () =>
  console.log(`Listening on http://localhost:${process.env.PORT}`));