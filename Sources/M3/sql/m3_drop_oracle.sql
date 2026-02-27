/* ============================================================
   m3_drop_oracle.sql  –  Meilenstein 3  (reine DDL-Variante)
   ============================================================ */

----------------------------------------------------------------
-- 0.  Trigger, Stored Procedures, Sequenzen
----------------------------------------------------------------
--#DDL
DROP TRIGGER trg_comment_bi;

--#DDL
DROP TRIGGER trg_like_aiud;

--#DDL
DROP PROCEDURE sp_update_participation;

--#DDL
DROP PROCEDURE sp_delete_posts_by_user;

--#DDL
DROP SEQUENCE seq_comment_id;

----------------------------------------------------------------
-- 1.  Abhängige Tabellen zuerst
----------------------------------------------------------------
--#DDL
DROP TABLE "Vote"            CASCADE CONSTRAINTS PURGE;

--#DDL
DROP TABLE "Participate"     CASCADE CONSTRAINTS PURGE;

--#DDL
DROP TABLE "GroupMembership" CASCADE CONSTRAINTS PURGE;

--#DDL
DROP TABLE "Like"            CASCADE CONSTRAINTS PURGE;

--#DDL
DROP TABLE "Comment"         CASCADE CONSTRAINTS PURGE;

--#DDL
DROP TABLE "PollOption"      CASCADE CONSTRAINTS PURGE;

--#DDL
DROP TABLE "PollPost"        CASCADE CONSTRAINTS PURGE;

--#DDL
DROP TABLE "MediaPost"       CASCADE CONSTRAINTS PURGE;

--#DDL
DROP TABLE "TextPost"        CASCADE CONSTRAINTS PURGE;

--#DDL
DROP TABLE "UserInterest"    CASCADE CONSTRAINTS PURGE;

--#DDL
DROP TABLE "Post"            CASCADE CONSTRAINTS PURGE;

--#DDL
DROP TABLE "Interest"        CASCADE CONSTRAINTS PURGE;

--#DDL
DROP TABLE "CreateAction"    CASCADE CONSTRAINTS PURGE;

--#DDL
DROP TABLE "Friendship"      CASCADE CONSTRAINTS PURGE;

--#DDL
DROP TABLE "Event"           CASCADE CONSTRAINTS PURGE;

--#DDL
DROP TABLE "Group"           CASCADE CONSTRAINTS PURGE;

--#DDL
DROP TABLE "User"            CASCADE CONSTRAINTS PURGE;
