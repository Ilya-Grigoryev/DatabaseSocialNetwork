/* ============================================================
   m2_drop_oracle.sql  –  Meilenstein 2 (reine DDL-Variante)
   ------------------------------------------------------------
   Reihenfolge: zuerst abhängige Tabellen, dann Basistabellen
   ============================================================ */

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
DROP TABLE "Post"            CASCADE CONSTRAINTS PURGE;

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
