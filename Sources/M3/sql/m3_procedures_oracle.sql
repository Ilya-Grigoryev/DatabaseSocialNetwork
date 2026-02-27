-------------------------------------------------------------------------------
--  m3_procedures_oracle.sql
--  Übungsprojekt DBS – Meilenstein 3
-------------------------------------------------------------------------------

--#PLSQL-BEGIN
CREATE OR REPLACE PROCEDURE sp_update_participation(
    p_user   IN "Participate".user_id%TYPE,
    p_event  IN "Participate".event_id%TYPE,
    p_status IN "Participate".status%TYPE
)
AS
BEGIN
    UPDATE "Participate"
       SET status = p_status
     WHERE user_id  = p_user
       AND event_id = p_event;
--#PLSQL-END


--#PLSQL-BEGIN
CREATE OR REPLACE PROCEDURE sp_delete_posts_by_user(
    p_user IN "Post".author_id%TYPE,
    p_vis  IN "Post".visibility%TYPE
)
AS
BEGIN
    -- Erst alle Likes zu den betroffenen Posts löschen, damit der Trigger TRG_LIKE_AIUD auf einen existierenden Post zugreift
    DELETE FROM "Like"
     WHERE post_id IN (
       SELECT post_id
         FROM "Post"
        WHERE author_id = p_user
          AND visibility = p_vis
     );

    -- Dann die Posts selbst löschen
    DELETE FROM "Post"
     WHERE author_id  = p_user
       AND visibility = p_vis;
--#PLSQL-END
