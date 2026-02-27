
BEGIN;

-- Reihenfolge: erst abhängige Tabellen, dann Basistabellen, zuletzt Domains
DROP TABLE IF EXISTS Vote          CASCADE;
DROP TABLE IF EXISTS Participate   CASCADE;
DROP TABLE IF EXISTS GroupMembership CASCADE;
DROP TABLE IF EXISTS "Like"        CASCADE;
DROP TABLE IF EXISTS Comment       CASCADE;
DROP TABLE IF EXISTS PollOption    CASCADE;
DROP TABLE IF EXISTS PollPost      CASCADE;
DROP TABLE IF EXISTS MediaPost     CASCADE;
DROP TABLE IF EXISTS TextPost      CASCADE;
DROP TABLE IF EXISTS Post          CASCADE;
DROP TABLE IF EXISTS CreateAction  CASCADE;
DROP TABLE IF EXISTS Friendship    CASCADE;
DROP TABLE IF EXISTS Event         CASCADE;
DROP TABLE IF EXISTS "Group"       CASCADE;
DROP TABLE IF EXISTS "User"        CASCADE;

/* Domains erst ganz am Schluss löschen */
DROP DOMAIN IF EXISTS participation_status_enum;
DROP DOMAIN IF EXISTS friendship_status_enum;
DROP DOMAIN IF EXISTS visibility_enum;

COMMIT;
