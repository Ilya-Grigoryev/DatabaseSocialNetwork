/* -----------------------------------------------------------
   Triggers für Meilenstein 3  (PostgreSQL-Version)
   Auto‑Increment & Business Logic
   ----------------------------------------------------------- */

BEGIN;

/* ---------- 1. Auto‑Increment für Comment.comment_id ---------- */
/* Sequence */
CREATE SEQUENCE IF NOT EXISTS seq_comment_id
    START WITH 1
    INCREMENT BY 1
    MINVALUE 1
    OWNED BY NONE;

/* Trigger‑Funktion */
CREATE OR REPLACE FUNCTION trg_comment_bi()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.comment_id IS NULL THEN
        NEW.comment_id := nextval('seq_comment_id');
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

/* Trigger */
DROP TRIGGER IF EXISTS trg_comment_bi ON Comment;
CREATE TRIGGER trg_comment_bi
BEFORE INSERT ON Comment
FOR EACH ROW
EXECUTE FUNCTION trg_comment_bi();


/* ---------- 2. Like‑Zähler in Post (Business Logic) ---------- */
/* Spalte falls noch nicht vorhanden */
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
          FROM information_schema.columns
         WHERE table_name = 'post'
           AND column_name = 'like_count'
    ) THEN
        ALTER TABLE Post
            ADD COLUMN like_count INTEGER NOT NULL DEFAULT 0;
    END IF;
END$$;

/* Trigger‑Funktion */
CREATE OR REPLACE FUNCTION trg_like_aiud()
RETURNS TRIGGER AS $$
DECLARE
    v_delta INTEGER;
BEGIN
    IF TG_OP = 'INSERT' THEN
        v_delta := 1;
    ELSIF TG_OP = 'DELETE' THEN
        v_delta := -1;
    ELSE
        RETURN NULL; 
    END IF;

    UPDATE Post
       SET like_count = like_count + v_delta
     WHERE post_id    = COALESCE(NEW.post_id, OLD.post_id);

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

/* Trigger */
DROP TRIGGER IF EXISTS trg_like_aiud ON "Like";
CREATE TRIGGER trg_like_aiud
AFTER INSERT OR DELETE ON "Like"
FOR EACH ROW
EXECUTE FUNCTION trg_like_aiud();

COMMIT;

/* ---------- 3. Test‑Beispiele ---------------------------------
   Diese Statements demonstrieren die Trigger‑Funktionalität.
----------------------------------------------------------------- */

-- (A) Auto‑Increment für Comment
/* Fügt Comment ein → comment_id wird automatisch vergeben */
-- INSERT INTO Comment (post_id, author_id, content)
-- VALUES (1, 42, 'Hallo Welt!');

-- (B) Like‑Zähler
/* Like setzen → +1 */
-- INSERT INTO "Like"(user_id, post_id, liked_at)
-- VALUES (42, 1, CURRENT_TIMESTAMP);

/* Like entfernen → -1 */
-- DELETE FROM "Like"
--  WHERE user_id = 42 AND post_id = 1;

/* Kontrolle */
-- SELECT post_id, like_count FROM Post WHERE post_id = 1;
