/* -----------------------------------------------------------
   Soziales Netzwerk – DROP-Skript  (Meilenstein 3)
----------------------------------------------------------- */
BEGIN;

DROP PROCEDURE IF EXISTS sp_update_participation  CASCADE;
DROP PROCEDURE IF EXISTS sp_delete_posts_by_user  CASCADE;
DROP FUNCTION  IF EXISTS trg_comment_bi()       CASCADE;
DROP FUNCTION  IF EXISTS trg_like_aiud()        CASCADE;

/* 1  Tabellen (wie bisher) ------------------------------- */
DROP TABLE IF EXISTS Vote             CASCADE;
DROP TABLE IF EXISTS Participate      CASCADE;
DROP TABLE IF EXISTS GroupMembership  CASCADE;
DROP TABLE IF EXISTS "Like"           CASCADE;
DROP TABLE IF EXISTS Comment          CASCADE;
DROP TABLE IF EXISTS PollOption       CASCADE;
DROP TABLE IF EXISTS PollPost         CASCADE;
DROP TABLE IF EXISTS MediaPost        CASCADE;
DROP TABLE IF EXISTS TextPost         CASCADE;
DROP TABLE IF EXISTS UserInterest     CASCADE;
DROP TABLE IF EXISTS Post             CASCADE;
DROP TABLE IF EXISTS Interest         CASCADE;
DROP TABLE IF EXISTS CreateAction     CASCADE;
DROP TABLE IF EXISTS Friendship       CASCADE;
DROP TABLE IF EXISTS Event            CASCADE;
DROP TABLE IF EXISTS "Group"          CASCADE;
DROP TABLE IF EXISTS "User"           CASCADE;

/* 2  Sequenzen ------------------------------------------- */
DROP SEQUENCE IF EXISTS seq_post_id;

/* 3  Domains (jetzt ohne Abhängigkeiten) ------------------ */
DROP DOMAIN IF EXISTS participation_status_enum CASCADE;
DROP DOMAIN IF EXISTS friendship_status_enum    CASCADE;
DROP DOMAIN IF EXISTS visibility_enum           CASCADE;

COMMIT;
