/* ---------- Teilnahme-Status aktualisieren ------------------------- */
CREATE OR REPLACE PROCEDURE sp_update_participation(
    p_user   INTEGER,
    p_event  INTEGER,
    p_status participation_status_enum
)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE Participate
       SET status = p_status
     WHERE user_id = p_user
       AND event_id = p_event;
END;
$$;

/* ---------- Posts eines Users nach Sichtbarkeit löschen ------------ */
CREATE OR REPLACE PROCEDURE sp_delete_posts_by_user(
    p_user INTEGER,
    p_vis  visibility_enum
)
LANGUAGE plpgsql
AS $$
BEGIN
    DELETE FROM Post
     WHERE author_id  = p_user
       AND visibility = p_vis;
END;
$$;
