# D&D Manager

A browser-based front end for a Dungeons & Dragons 5th Edition database. It tracks players, Dungeon Masters, campaigns and characters, along with their classes, spells, equipment, proficiencies and features.

The MySQL database was originally designed as a database course project (CS-3743). This repository rebuilds its web front end with Node.js and Express.

## Features

- **Character list:** every character with race, total level, campaign and player, plus a search box that filters as you type.
- **Character sheet:** classes and levels, background, alignment, the six ability scores with modifiers, an equipment list with total weight and value, and known spells.
- **Spell browser:** filter 319 spells by class, level, school and name, and expand any spell to read its full description.
  - With **Any selected**, you see spells on *any* chosen class's spell list. With **All selected**, you see only spells shared by *every* chosen class (for example, spells on both the Wizard and Warlock lists).
  - Filters are saved in the URL, so you can bookmark or share a filtered view.
- **JSON API:** a small read-only REST API behind the pages, which you can also call directly.

## Tech stack

| Layer | Technology |
|---|---|
| Database | MySQL 8.4 LTS |
| Server | Node.js, Express 5, [mysql2](https://github.com/sidorares/node-mysql2), dotenv |
| Front end | Plain HTML and JavaScript (no build step), styled with [Pico CSS](https://picocss.com) |

## Project structure

```
.
├── public/               # Web pages served by Express
│   ├── index.html        # Character list
│   ├── character.html    # Character sheet (character.html?id=2)
│   ├── spells.html       # Spell browser
│   └── style.css
├── sql/
│   ├── ddl.sql           # Creates all tables and loads the data
│   └── dml.sql           # Example queries from the original project
├── db.js                 # MySQL connection pool
├── server.js             # Express server and API routes
├── .env.example          # Template for your local settings
└── package.json
```

## Getting started

These steps were written for Ubuntu 24.04. Any OS that runs Node.js and MySQL 8.4 should work the same way.

### 1. Prerequisites

- **Node.js 20 or newer:** check with `node --version`.
- **MySQL Server 8.4 LTS:** Ubuntu 24.04's own `mysql-server` package installs 8.0, which has reached end of life. Install 8.4 from [Oracle's MySQL APT repository](https://dev.mysql.com/downloads/repo/apt/) instead:
  ```bash
  sudo apt install ./mysql-apt-config_*_all.deb   # choose "mysql-8.4-lts" in the menu
  sudo apt update
  sudo apt install mysql-server
  ```
- **MySQL Workbench** (optional): useful for browsing the data and running the queries in `sql/dml.sql`.

### 2. Create the database

```bash
mysql -u root -p -e "CREATE DATABASE dnd;"
mysql -u root -p dnd < sql/ddl.sql
```

Check that the data loaded:

```bash
mysql -u root -p dnd -e "SELECT COUNT(*) FROM SPELLS;"   # should print 319
```

Create a user for the app so it doesn't connect as `root`:

```sql
CREATE USER 'dnd_app'@'localhost' IDENTIFIED BY 'choose-a-password';
GRANT ALL PRIVILEGES ON dnd.* TO 'dnd_app'@'localhost';
```

### 3. Configure the app

```bash
git clone https://github.com/jcbslv/SQL_DnD.git
cd SQL_DND
npm install
cp .env.example .env
```

Edit `.env` and fill in your database password:

```
DB_HOST=127.0.0.1
DB_USER=dnd_app
DB_PASSWORD=choose-a-password
DB_NAME=dnd
PORT=3000
```

`.env` is listed in `.gitignore`, so your password is never committed.

### 4. Run it

```bash
node --watch server.js
```

Open **http://localhost:3000**. The `--watch` flag restarts the server whenever you save a file.

## API

All routes are read-only `GET` requests that return JSON.

| Route | Returns |
|---|---|
| `/api/characters` | All characters with race, campaign, player and total level |
| `/api/characters/:id` | One character: sheet, classes, equipment and spells |
| `/api/characters/:id/inventory-summary` | Total equipment weight (lbs) and value (gold) |
| `/api/spell-filters` | Class and school names for the spell browser's filters |
| `/api/spells` | Spells matching the optional filters below |
| `/api/spells/:id` | One spell, including its full description |

Filters for `/api/spells` (each one can be repeated or given as a comma-separated list):

| Parameter | Example | Meaning |
|---|---|---|
| `class` | `class=Wizard&class=Warlock` | Spells on these classes' spell lists |
| `match` | `match=all` | Require **all** chosen classes (the default is `any`) |
| `level` | `level=0&level=1` | Spell levels, where `0` means cantrips |
| `school` | `school=Evocation` | School of magic |
| `q` | `q=fire` | The spell name contains this text |

Example: http://localhost:3000/api/spells?class=Wizard&class=Warlock&match=all

## Database overview

The schema contains 22 tables. The main ones:

- **People and games:** `PLAYER`, `DM`, `CAMPAIGN`
- **Characters:** `CHARACTERS`, `RACE`, `BACKGROUND`, `ALIGNMENT`
- **Progression:** `CLASS`, `CHARACTER_LEVEL` (one row per level gained, so a character's level is the number of rows they have), `FEATURES`, `CLASS_FEATURES`
- **Magic:** `SPELLS`, `SPELL_SCHOOL`, `CLASS_SPELLS` (which classes can learn each spell), `CHARACTER_SPELLS`
- **Gear and skills:** `EQUIPMENT`, `EQUIPMENT_TYPE`, `CHARACTER_EQUIPMENT`, `SKILLS`, `PROFICIENCIES`, `FEATS`, `CHARACTER_FEATS`

`sql/dml.sql` contains the original project's queries. They include inventory totals, party makeup for each campaign, spells shared between classes, and a CTE that works out which spells a character can prepare based on their class levels.

## Notes

- **Table names are case-sensitive on Linux.** The schema creates uppercase table names (`CHARACTERS`, `SPELLS`). On Linux, MySQL treats `characters` and `CHARACTERS` as different tables, so always write table names in uppercase. On Windows and macOS this usually doesn't matter, which is why some of the original queries in `dml.sql` use lowercase.
- **Paladin has no spell list in the data,** so it doesn't appear as a filter in the spell browser. Rows added to `CLASS_SPELLS` will show up automatically.
- **Pico CSS is loaded from a CDN,** so the pages need an internet connection to look styled.

## Credits

The database design and original queries are by William Robertson and Jacob Silva, for CS-3743.

Dungeons & Dragons and its game content are the property of Wizards of the Coast. This is a non-commercial fan and student project, and it is not affiliated with or endorsed by Wizards of the Coast.
